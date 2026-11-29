// glyph_edit is the headless half of the gallery's glyph editor. It holds no
// window and no ui2 state: it reads a glyph's points through the shape API,
// applies pure edits to a copied outline, and writes the result back into a
// fresh sfnt with font.Builder. Every table except glyf and loca is carried
// over byte-for-byte; the builder recomputes the directory checksums and
// head.checkSumAdjustment, so the rebuilt file loads with
// shape.load_font_bytes and sums to 0xB1B0AFBA.
//
// The editor page in the gallery calls these functions directly; the
// root-level glyph_editor_test.v calls the same functions with no window.
module glyph_edit

import harfara.font
import harfara.shape

// EditPoint is one outline point in design units. on_curve is the TrueType
// flag: a cleared flag marks an off-curve Bezier control point.
pub struct EditPoint {
pub mut:
	x        int
	y        int
	on_curve bool
}

// Outline is the editable state of one glyph: its points in contour order and
// the last point index of each contour. gid identifies the glyph in the font
// the outline was opened from.
pub struct Outline {
pub mut:
	gid     u16
	points  []EditPoint
	end_pts []int
}

// read_i16 reads a signed big-endian 16-bit value.
fn read_i16(data []u8, off int) int {
	v := int(data[off]) * 256 + int(data[off + 1])
	return if v >= 0x8000 { v - 0x10000 } else { v }
}

// read_u16 reads an unsigned big-endian 16-bit value.
fn read_u16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

// read_u32 reads an unsigned big-endian 32-bit value.
fn read_u32(data []u8, off int) u32 {
	return u32(data[off]) << 24 | u32(data[off + 1]) << 16 | u32(data[off + 2]) << 8 | u32(data[off + 3])
}

// put_i16 appends a signed big-endian 16-bit value.
fn put_i16(mut out []u8, v int) {
	out << u8((v >> 8) & 0xff)
	out << u8(v & 0xff)
}

// put_u16 appends an unsigned big-endian 16-bit value.
fn put_u16(mut out []u8, v int) {
	out << u8((v >> 8) & 0xff)
	out << u8(v & 0xff)
}

// put_u32 appends an unsigned big-endian 32-bit value.
fn put_u32(mut out []u8, v int) {
	out << u8((v >> 24) & 0xff)
	out << u8((v >> 16) & 0xff)
	out << u8((v >> 8) & 0xff)
	out << u8(v & 0xff)
}

// open reads one glyph's outline from a loaded font. Composite glyphs are
// flattened by the reader, so the editor always sees a simple point list.
pub fn open(f &shape.Font, gid u16) !Outline {
	if !f.face.sfnt.has_glyf_outlines() {
		return error('glyph_edit: this font has no TrueType glyf outlines')
	}
	o := f.face.glyph_outline(gid) or {
		return error('glyph_edit: cannot read glyph ${gid}: ${err}')
	}
	mut points := []EditPoint{cap: o.xs.len}
	for i in 0 .. o.xs.len {
		points << EditPoint{ x: o.xs[i], y: o.ys[i], on_curve: o.on_curve[i] }
	}
	return Outline{ gid: gid, points: points, end_pts: o.end_pts.clone() }
}

// moved returns a copy of out with point index displaced by (dx, dy). The
// input is never mutated, so the caller can keep the original for undo.
pub fn moved(out Outline, index int, dx int, dy int) !Outline {
	if index < 0 || index >= out.points.len {
		return error('glyph_edit: point ${index} out of range')
	}
	mut edited := clone(out)
	edited.points[index].x += dx
	edited.points[index].y += dy
	return edited
}

// toggled returns a copy of out with point index's on-curve flag flipped.
pub fn toggled(out Outline, index int) !Outline {
	if index < 0 || index >= out.points.len {
		return error('glyph_edit: point ${index} out of range')
	}
	mut edited := clone(out)
	edited.points[index].on_curve = !edited.points[index].on_curve
	return edited
}

// clone copies an outline, including its point and contour slices.
pub fn clone(out Outline) Outline {
	mut points := []EditPoint{cap: out.points.len}
	for p in out.points {
		points << p
	}
	return Outline{ gid: out.gid, points: points, end_pts: out.end_pts.clone() }
}

// encode_glyph writes a simple TrueType glyph: header, contour ends, no
// instructions, one flag byte per point and 16-bit deltas. No flag compression
// is used, so the encoding is deterministic and easy to inspect.
fn encode_glyph(out Outline) []u8 {
	mut x_min := 0
	mut y_min := 0
	mut x_max := 0
	mut y_max := 0
	if out.points.len > 0 {
		x_min = out.points[0].x
		y_min = out.points[0].y
		x_max = x_min
		y_max = y_min
		for p in out.points {
			if p.x < x_min {
				x_min = p.x
			}
			if p.y < y_min {
				y_min = p.y
			}
			if p.x > x_max {
				x_max = p.x
			}
			if p.y > y_max {
				y_max = p.y
			}
		}
	}
	mut g := []u8{}
	put_i16(mut g, out.end_pts.len)
	put_i16(mut g, x_min)
	put_i16(mut g, y_min)
	put_i16(mut g, x_max)
	put_i16(mut g, y_max)
	for end in out.end_pts {
		put_u16(mut g, end)
	}
	put_u16(mut g, 0) // instructionLength: the editor stores no hinting.
	for p in out.points {
		g << if p.on_curve { u8(1) } else { u8(0) }
	}
	mut prev_x := 0
	for p in out.points {
		put_i16(mut g, p.x - prev_x)
		prev_x = p.x
	}
	mut prev_y := 0
	for p in out.points {
		put_i16(mut g, p.y - prev_y)
		prev_y = p.y
	}
	// Glyph records begin on a two-byte boundary in the glyf table.
	if g.len % 2 != 0 {
		g << u8(0)
	}
	return g
}

// glyph_offsets decodes the loca table into absolute offsets into glyf. Short
// loca stores half-words, long loca the full offset.
fn glyph_offsets(loca []u8, long_loca bool) ![]int {
	stride := if long_loca { 4 } else { 2 }
	if loca.len < stride || loca.len % stride != 0 {
		return error('glyph_edit: malformed loca table (${loca.len} bytes)')
	}
	count := loca.len / stride
	mut offsets := []int{cap: count}
	for i in 0 .. count {
		off := if long_loca {
			int(read_u32(loca, i * stride))
		} else {
			read_u16(loca, i * stride) * 2
		}
		offsets << off
	}
	for i in 1 .. count {
		if offsets[i] < offsets[i - 1] {
			return error('glyph_edit: loca offsets run backwards at ${i}')
		}
	}
	return offsets
}

// rebuild writes out into a copy of source and returns a new sfnt. The target
// glyph's record is replaced in place in glyf and every later loca offset is
// shifted by the length change; all other tables are carried over untouched.
// A composite target is flattened into a simple glyph with the same point
// count as the editor shows; gvar deltas are not rewritten, so a variable
// face's deltas stay attached to their original point indices.
pub fn rebuild(source []u8, out Outline) ![]u8 {
	raw := font.maybe_woff_to_sfnt(source) or {
		return error('glyph_edit: cannot unwrap source font: ${err}')
	}
	sf := font.parse_sfnt(raw) or {
		return error('glyph_edit: cannot parse source font: ${err}')
	}
	if !sf.has_glyf_outlines() {
		return error('glyph_edit: this font has no TrueType glyf outlines')
	}
	glyf := sf.table_data(font.tag_glyf)
	loca := sf.table_data(font.tag_loca)
	head := sf.table_data(font.tag_head)
	if head.len < 52 {
		return error('glyph_edit: head is too short to hold indexToLocFormat')
	}
	long_loca := read_i16(head, 50) != 0
	offsets := glyph_offsets(loca, long_loca) or { return error('${err}') }
	if int(out.gid) + 1 >= offsets.len {
		return error('glyph_edit: gid ${out.gid} is outside loca (${offsets.len - 1} glyphs)')
	}
	start := offsets[out.gid]
	stop := offsets[int(out.gid) + 1]
	if start < 0 || stop < start || stop > glyf.len {
		return error('glyph_edit: glyph ${out.gid} has an invalid loca range')
	}
	if out.points.len != 0 && out.end_pts.len == 0 {
		return error('glyph_edit: outline has points but no contour ends')
	}
	if out.end_pts.len > 0 && out.end_pts[out.end_pts.len - 1] != out.points.len - 1 {
		return error('glyph_edit: last contour end does not match the point count')
	}
	record := encode_glyph(out)
	mut new_glyf := []u8{cap: glyf.len - (stop - start) + record.len}
	new_glyf << glyf[..start]
	new_glyf << record
	new_glyf << glyf[stop..]
	shift := record.len - (stop - start)
	mut new_loca := []u8{cap: loca.len}
	for i, off in offsets {
		value := off + if i > int(out.gid) { shift } else { 0 }
		if long_loca {
			put_u32(mut new_loca, value)
		} else {
			if value % 2 != 0 || value / 2 > 0xffff {
				return error('glyph_edit: edited glyph does not fit short loca')
			}
			put_u16(mut new_loca, value / 2)
		}
	}
	mut builder := font.new_builder(sf.sfnt_version)
	for tag in sf.tables.keys() {
		body := if tag == font.tag_glyf {
			new_glyf
		} else if tag == font.tag_loca {
			new_loca
		} else {
			sf.table_data(tag)
		}
		builder.set(tag, body) or {
			return error('glyph_edit: cannot set table ${tag}: ${err}')
		}
	}
	return builder.build()
}

// whole_file_sum sums a built file as big-endian words: a self-consistent sfnt
// sums to 0xB1B0AFBA. Kept here so callers need no second checksum helper.
pub fn whole_file_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += u64(read_u32(data, i))
		i += 4
	}
	return sum & 0xffffffff
}
