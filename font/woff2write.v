module font

import harfara.brotli

// WOFF2 writing: plain sfnt in, valid WOFF2 out.
//
// The container is a 48-byte header, a table directory of UIntBase128 lengths,
// and one brotli stream holding every table back to back. glyf and loca are
// transformed when the font is a non-variable TrueType whose outlines this
// writer can describe exactly; otherwise they are passed through with the null
// transform (version 3), which the spec allows and the reader already handles.
// hmtx is always passed through: its transform cannot round-trip arbitrary
// side bearings, and the null version keeps metrics byte-identical.
//
// The checksum fields are the ones the spec actually stores: head's
// checkSumAdjustment is set for the reconstructed sfnt and written into the
// head table in the stream, and totalSfntSize is the size of that sfnt. There
// are no per-table checksums in a WOFF2 directory.

// Woff2WriteTable is one table on its way into the container. orig_data is the
// plain sfnt table (used for checksums), data is the bytes put in the stream.
struct Woff2WriteTable {
	tag       string
	raw       []u8
	orig_len  int
	orig_off  int
	orig_data []u8
mut:
	trans      int
	stream_len int
	data       []u8
}

// woff2_write turns a plain sfnt into a WOFF2 container. Unsupported input is
// refused with a reason instead of producing a file that only looks valid.
pub fn woff2_write(data []u8) ![]u8 {
	if is_woff(data) || is_woff2(data) {
		return error('woff2 write: input is already a WOFF container')
	}
	if data.len < 12 {
		return error('woff2 write: input is too short for an sfnt header (${data.len} bytes)')
	}
	if tag_from_bytes(data, 0) == 'ttcf' {
		return error('woff2 write: TrueType collections are unsupported; extract one font first')
	}
	flavor := u32_be(data, 0)
	flavor_tag := tag_from_bytes(data, 0)
	if flavor != sfnt_version_truetype && flavor_tag != 'OTTO' && flavor_tag != 'true' {
		return error('woff2 write: unrecognised sfnt flavor 0x${flavor:08x}')
	}
	num_tables := int(u16_be(data, 4))
	if num_tables <= 0 || num_tables > 4095 {
		return error('woff2 write: implausible table count ${num_tables}')
	}
	dir_end := 12 + 16 * num_tables
	if dir_end > data.len {
		return error('woff2 write: truncated sfnt directory (need ${dir_end} bytes, have ${data.len})')
	}
	mut tables := []Woff2WriteTable{cap: num_tables}
	for i in 0 .. num_tables {
		at := 12 + i * 16
		tag := tag_from_bytes(data, at)
		raw := data[at..at + 4].clone()
		for prev in tables {
			if prev.tag == tag {
				return error('woff2 write: duplicate table ${tag}')
			}
		}
		off := int(u32_be(data, at + 8))
		length := int(u32_be(data, at + 12))
		if off < dir_end || off % 4 != 0 {
			return error('woff2 write: table ${tag} has an invalid 4-byte-aligned offset ${off}')
		}
		if off > data.len || length > data.len - off {
			return error('woff2 write: table ${tag} overruns the file')
		}
		if u64(length) > u64(woff_max_table_bytes) {
			return error('woff2 write: table ${tag} is over the size limit')
		}
		tables << Woff2WriteTable{
			tag:        tag
			raw:        raw
			orig_len:   length
			orig_off:   off
			orig_data:  data[off..off + length].clone()
			// glyf/loca use version 3 for the null transform; all other
			// tables (including hmtx) use version 0.
			trans:      if tag == 'glyf' || tag == 'loca' { 3 } else { 0 }
			stream_len: length
			data:       data[off..off + length].clone()
		}
	}
	// The reference implementation sorts by tag (browsers' sanitisers rely on
	// it), and the stream order must match the directory order.
	for i in 1 .. tables.len {
		mut j := i
		for j > 0 && tables[j].tag < tables[j - 1].tag {
			tables[j], tables[j - 1] = tables[j - 1], tables[j]
			j--
		}
	}
	glyf_idx := woff2w_index(tables, 'glyf')
	loca_idx := woff2w_index(tables, 'loca')
	head_idx := woff2w_index(tables, 'head')
	maxp_idx := woff2w_index(tables, 'maxp')
	// Variable fonts share points between gvar and glyf; the WOFF2 glyf
	// transform cannot represent that, so both stay untransformed.
	variable := woff2w_index(tables, 'gvar') >= 0 || woff2w_index(tables, 'fvar') >= 0
	mut transformed_glyf := false
	if !variable && glyf_idx >= 0 && loca_idx >= 0 && head_idx >= 0 && maxp_idx >= 0 {
		transformed_glyf = woff2w_transform_pair(mut tables, glyf_idx, loca_idx, head_idx, maxp_idx)
	}
	// Checksum adjustment and the spec's lossless-transform flag live in head.
	if head_idx >= 0 {
		if tables[head_idx].data.len < 20 {
			return error('woff2 write: head table is too short for its checksum fields')
		}
		if transformed_glyf {
			flags := int(u16_be(tables[head_idx].data, 16)) | 0x0800
			tables[head_idx].data[16] = u8(flags >> 8)
			tables[head_idx].data[17] = u8(flags & 0xff)
		}
		adj := woff2w_master_adjustment(flavor, tables)
		tables[head_idx].data[8] = u8(adj >> 24)
		tables[head_idx].data[9] = u8((adj >> 16) & 0xff)
		tables[head_idx].data[10] = u8((adj >> 8) & 0xff)
		tables[head_idx].data[11] = u8(adj & 0xff)
	}
	// One directory, one stream.
	mut stream := []u8{}
	mut directory := []u8{}
	for t in tables {
		woff2w_base128(mut directory, t.orig_len)
		if (t.tag == 'glyf' || t.tag == 'loca') && t.trans == 0 {
			woff2w_base128(mut directory, t.stream_len)
		}
		stream << t.data
	}
	// The flags byte and its optional literal tag go before each length, so
	// prepend them to the just-built length sequence in a second pass.
	mut dir_bytes := []u8{}
	mut at := 0
	for t in tables {
		mut flags := t.trans << 6
		known := woff2w_known_index(t.tag)
		if known >= 0 {
			flags |= u8(known)
		} else {
			flags |= 0x3f
		}
		dir_bytes << flags
		if known < 0 {
			for b in t.raw {
				dir_bytes << b
			}
		}
		// Lengths were written in table order; copy this entry's pair.
		mut n := woff2w_base128_len(t.orig_len)
		if (t.tag == 'glyf' || t.tag == 'loca') && t.trans == 0 {
			n += woff2w_base128_len(t.stream_len)
		}
		dir_bytes << directory[at..at + n]
		at += n
	}
	compressed := brotli.compress(stream, brotli.CompressParams{ quality: 5, window_size: 22 }) or {
		return error('woff2 write: brotli compression failed: ${err}')
	}
	mut total_sfnt_size := u64(12 + 16 * num_tables)
	for t in tables {
		total_sfnt_size += u64((t.orig_len + 3) & ~3)
	}
	mut major := u16(0)
	mut minor := u16(0)
	if head_idx >= 0 && tables[head_idx].data.len >= 8 {
		major = u16_be(tables[head_idx].data, 4)
		minor = u16_be(tables[head_idx].data, 6)
	}
	mut file_len := u64(48) + u64(dir_bytes.len) + u64(compressed.len)
	file_len = (file_len + 3) & ~3
	if file_len > 0xffffffff || total_sfnt_size > 0xffffffff || compressed.len > 0xffffffff {
		return error('woff2 write: output exceeds the 32-bit WOFF2 size fields')
	}
	mut out := []u8{cap: int(file_len)}
	woff_append_u32(mut out, woff2_signature)
	woff_append_u32(mut out, flavor)
	woff_append_u32(mut out, u32(file_len))
	woff_append_u16(mut out, u16(num_tables))
	woff_append_u16(mut out, u16(0))
	woff_append_u32(mut out, u32(total_sfnt_size))
	woff_append_u32(mut out, u32(compressed.len))
	woff_append_u16(mut out, major)
	woff_append_u16(mut out, minor)
	woff_append_u32(mut out, u32(0))
	woff_append_u32(mut out, u32(0))
	woff_append_u32(mut out, u32(0))
	woff_append_u32(mut out, u32(0))
	woff_append_u32(mut out, u32(0))
	out << dir_bytes
	out << compressed
	for out.len < int(file_len) {
		out << u8(0)
	}
	return out
}

fn woff2w_index(tables []Woff2WriteTable, tag string) int {
	for i, t in tables {
		if t.tag == tag {
			return i
		}
	}
	return -1
}

fn woff2w_known_index(tag string) int {
	for i, t in woff2_known_tags {
		if t == tag {
			return i
		}
	}
	return -1
}

fn woff2w_base128_len(value int) int {
	mut v := u32(value)
	mut n := 1
	for v >= 0x80 {
		v >>= 7
		n++
	}
	return n
}

fn woff2w_base128(mut out []u8, value int) {
	mut v := u32(value)
	mut bytes := []u8{}
	for {
		bytes << u8(v & 0x7f)
		v >>= 7
		if v == 0 {
			break
		}
	}
	for i := bytes.len - 1; i >= 0; i-- {
		out << u8(bytes[i] | if i > 0 { 0x80 } else { 0 })
	}
}

// woff2w_transform_pair fills the glyf/loca streams when every glyph can be
// described by the WOFF2 triplet format. Any doubt leaves both tables null.
fn woff2w_transform_pair(mut tables []Woff2WriteTable, glyf_idx int, loca_idx int, head_idx int, maxp_idx int) bool {
	head := tables[head_idx].orig_data
	maxp := tables[maxp_idx].orig_data
	if head.len < 52 || maxp.len < 6 {
		return false
	}
	index_format := int(u16_be(head, 50))
	if index_format != 0 && index_format != 1 {
		return false
	}
	num_glyphs := int(u16_be(maxp, 4))
	if num_glyphs <= 0 {
		return false
	}
	loca := tables[loca_idx].orig_data
	want := (num_glyphs + 1) * if index_format == 0 { 2 } else { 4 }
	if loca.len != want {
		return false
	}
	glyf := tables[glyf_idx].orig_data
	glyphs := woff2w_parse_glyphs(glyf, loca, index_format, num_glyphs) or { return false }
	tstream := woff2w_encode_glyphs(glyphs, num_glyphs, index_format) or { return false }
	if tstream.len > woff_max_table_bytes {
		return false
	}
	tables[glyf_idx].trans = 0
	tables[glyf_idx].stream_len = tstream.len
	tables[glyf_idx].data = tstream
	tables[loca_idx].trans = 0
	tables[loca_idx].stream_len = 0
	tables[loca_idx].data = []u8{}
	return true
}

fn woff2w_loca_offset(loca []u8, index_format int, gid int) !int {
	if index_format == 0 {
		at := gid * 2
		if at < 0 || at + 2 > loca.len {
			return error('woff2 write: loca short offset out of range')
		}
		return int(u16_be(loca, at)) * 2
	}
	at := gid * 4
	if at < 0 || at + 4 > loca.len {
		return error('woff2 write: loca long offset out of range')
	}
	v := u32_be(loca, at)
	if v > 0x7fffffff {
		return error('woff2 write: loca offset too large')
	}
	return int(v)
}

// woff2w_parse_glyphs reads plain glyf records into the same shape the WOFF2
// reader rebuilds: absolute points, verbatim components, instructions and
// explicit boxes. Boxes are always written on the wire, so no composite is
// ever guessed from its components.
fn woff2w_parse_glyphs(glyf []u8, loca []u8, index_format int, num_glyphs int) ![]Woff2Glyph {
	mut glyphs := []Woff2Glyph{cap: num_glyphs}
	for gid in 0 .. num_glyphs {
		off := woff2w_loca_offset(loca, index_format, gid)!
		next := woff2w_loca_offset(loca, index_format, gid + 1)!
		if next < off || next > glyf.len {
			return error('woff2 write: glyph ${gid} loca range is out of bounds')
		}
		if next == off {
			glyphs << Woff2Glyph{}
			continue
		}
		if next - off < 10 {
			return error('woff2 write: glyph ${gid} record is shorter than its header')
		}
		box := [int(i16_be(glyf, off + 2)), int(i16_be(glyf, off + 4)), int(i16_be(glyf, off + 6)),
			int(i16_be(glyf, off + 8))]
		ncontours := i16_be(glyf, off)
		if ncontours == 0 {
			glyphs << Woff2Glyph{}
			continue
		}
		if ncontours == -1 {
			mut at := off + 10
			mut comp := []u8{}
			mut has_instr := false
			for {
				if at + 4 > next {
					return error('woff2 write: composite glyph ${gid} truncated')
				}
				flags := int(u16_be(glyf, at))
				mut size := 4
				if flags & 1 != 0 {
					size += 4
				} else {
					size += 2
				}
				if flags & 8 != 0 {
					size += 2
				} else if flags & 0x40 != 0 {
					size += 4
				} else if flags & 0x80 != 0 {
					size += 8
				}
				if at + size > next {
					return error('woff2 write: composite glyph ${gid} component overruns')
				}
				comp << glyf[at..at + size]
				at += size
				if flags & 0x20 != 0 {
					continue
				}
				if flags & 0x100 != 0 {
					has_instr = true
				}
				break
			}
			mut instr := []u8{}
			if has_instr {
				if at + 2 > next {
					return error('woff2 write: composite glyph ${gid} instruction length truncated')
				}
				ilen := int(u16_be(glyf, at))
				at += 2
				if at + ilen > next {
					return error('woff2 write: composite glyph ${gid} instructions overrun')
				}
				instr = glyf[at..at + ilen].clone()
			}
			glyphs << Woff2Glyph{
				ncontours:  -1
				comp:       comp
				has_instr:  has_instr
				comp_instr: instr
				xmin:       box[0]
				ymin:       box[1]
				xmax:       box[2]
				ymax:       box[3]
				has_bbox:   true
			}
			continue
		}
		if ncontours < 0 {
			return error('woff2 write: glyph ${gid} has contour count ${ncontours}')
		}
		mut endpts := []int{cap: ncontours}
		mut end := -1
		for c in 0 .. ncontours {
			at := off + 10 + c * 2
			if at + 2 > next {
				return error('woff2 write: simple glyph ${gid} end points overrun')
			}
			e := int(u16_be(glyf, at))
			if e <= end {
				return error('woff2 write: simple glyph ${gid} contour end points are not increasing')
			}
			end = e
			endpts << e
		}
		npoints := end + 1
		mut at := off + 10 + ncontours * 2
		if at + 2 > next {
			return error('woff2 write: simple glyph ${gid} instruction length truncated')
		}
		ilen := int(u16_be(glyf, at))
		at += 2
		if at + ilen > next {
			return error('woff2 write: simple glyph ${gid} instructions overrun')
		}
		instr := glyf[at..at + ilen].clone()
		at += ilen
		mut flags := []int{cap: npoints}
		for flags.len < npoints {
			if at >= next {
				return error('woff2 write: simple glyph ${gid} flag array overrun')
			}
			f := int(glyf[at])
			at++
			flags << f
			if f & 0x08 != 0 {
				if at >= next {
					return error('woff2 write: simple glyph ${gid} repeat count truncated')
				}
				repeat := int(glyf[at])
				at++
				for _ in 0 .. repeat {
					if flags.len >= npoints {
						return error('woff2 write: simple glyph ${gid} flag repeat overrun')
					}
					flags << f
				}
			}
		}
		mut xs := []int{cap: npoints}
		mut ys := []int{cap: npoints}
		mut oncurve := []bool{cap: npoints}
		mut x := 0
		for f in flags {
			mut dx := 0
			if f & 0x02 != 0 {
				if at >= next {
					return error('woff2 write: simple glyph ${gid} x delta overrun')
				}
				dx = int(glyf[at])
				at++
				if f & 0x10 == 0 {
					dx = -dx
				}
			} else if f & 0x10 == 0 {
				if at + 2 > next {
					return error('woff2 write: simple glyph ${gid} x delta overrun')
				}
				dx = i16_be(glyf, at)
				at += 2
			}
			x += dx
			xs << x
		}
		mut y := 0
		for f in flags {
			mut dy := 0
			if f & 0x04 != 0 {
				if at >= next {
					return error('woff2 write: simple glyph ${gid} y delta overrun')
				}
				dy = int(glyf[at])
				at++
				if f & 0x20 == 0 {
					dy = -dy
				}
			} else if f & 0x20 == 0 {
				if at + 2 > next {
					return error('woff2 write: simple glyph ${gid} y delta overrun')
				}
				dy = i16_be(glyf, at)
				at += 2
			}
			y += dy
			ys << y
		}
		if at > next {
			return error('woff2 write: simple glyph ${gid} runs past its record')
		}
		mut on := []bool{cap: npoints}
		for f in flags {
			on << (f & 1 != 0)
		}
		glyphs << Woff2Glyph{
			ncontours: int(ncontours)
			endpts:    endpts
			xs:        xs
			ys:        ys
			oncurve:   on
			instr:     instr
			overlap:   flags[0] & 0x40 != 0
			xmin:      box[0]
			ymin:      box[1]
			xmax:      box[2]
			ymax:      box[3]
			has_bbox:  true
		}
	}
	return glyphs
}

// woff2w_triplet writes one WOFF2 triplet: a flag byte in the flag stream and
// zero to four magnitude bytes in the glyph stream. It picks the shortest
// form that fits (dy/dx only, one, two or three bytes, then the four-byte
// fallback), which keeps the transformed glyf stream close to the size of
// the original records instead of inflating every point to four bytes.
fn woff2w_triplet(mut flags []u8, mut glyph []u8, dx int, dy int, oncurve bool) ! {
	if dx < -0xffff || dx > 0xffff || dy < -0xffff || dy > 0xffff {
		return error('woff2 write: delta is out of triplet range')
	}
	adx := if dx < 0 { -dx } else { dx }
	ady := if dy < 0 { -dy } else { dy }
	signs := (if dx > 0 { 1 } else { 0 }) + (if dy > 0 { 2 } else { 0 })
	mut flag := 0
	mut b0 := 0
	mut b1 := 0
	mut b2 := 0
	mut b3 := 0
	mut nbytes := 0
	if adx == 0 && ady == 0 {
		flag = 0 // dy-only with a zero byte; the sign bit does not matter
	} else if adx == 0 {
		if ady > 1279 {
			// Four-byte form carries x in bytes 0-1 and y in bytes 2-3.
			// Here x is zero and the magnitude belongs to y.
			flag = 124 + signs
			nbytes = 4
			b2 = ady >> 8
			b3 = ady & 0xff
		} else {
			flag = (if dy > 0 { 1 } else { 0 }) + 2 * (ady >> 8)
			b0 = ady & 0xff
		}
	} else if ady == 0 {
		if adx > 1279 {
			flag = 124 + signs
			nbytes = 4
			b0 = adx >> 8
			b1 = adx & 0xff
		} else {
			flag = 10 + (if dx > 0 { 1 } else { 0 }) + 2 * (adx >> 8)
			b0 = adx & 0xff
		}
	} else if adx <= 64 && ady <= 64 {
		xh := (adx - 1) >> 4
		yh := (ady - 1) >> 4
		flag = 20 + signs + (yh << 2) + (xh << 4)
		b0 = (((adx - 1) & 0x0f) << 4) | ((ady - 1) & 0x0f)
	} else {
		xh := (adx - 1) >> 8
		yh := (ady - 1) >> 8
		// Two-byte form: the x high bits are base-12 (12 * xh), not a
		// bit field — the decoder divides b0 by 12 to recover them.
		two_flag := 84 + signs + (yh << 2) + 12 * xh
		if adx <= 768 && ady <= 768 && two_flag <= 119 {
			flag = two_flag
			nbytes = 2
			b0 = (adx - 1) & 0xff
			b1 = (ady - 1) & 0xff
		} else if adx <= 4095 && ady <= 4095 {
			flag = 120 + signs
			nbytes = 3
			b0 = adx >> 4
			b1 = ((adx & 0x0f) << 4) | (ady >> 8)
			b2 = ady & 0xff
		} else {
			flag = 124 + signs
			nbytes = 4
			b0 = adx >> 8
			b1 = adx & 0xff
			b2 = ady >> 8
			b3 = ady & 0xff
		}
	}
	flags << u8(flag | if oncurve { 0 } else { 0x80 })
	glyph << u8(b0)
	if nbytes >= 2 {
		glyph << u8(b1)
	}
	if nbytes >= 3 {
		glyph << u8(b2)
	}
	if nbytes == 4 {
		glyph << u8(b3)
	}
}

// woff2w_encode_glyphs writes the seven sub-streams and their 36-byte header.
// Coordinates use the shortest legal triplet form for each point.
fn woff2w_encode_glyphs(glyphs []Woff2Glyph, num_glyphs int, index_format int) ![]u8 {
	mut ncontour_s := []u8{}
	mut npoints_s := []u8{}
	mut flags_s := []u8{}
	mut glyph_s := []u8{}
	mut comp_s := []u8{}
	mut bbox_s := []u8{}
	mut instr_s := []u8{}
	mut overlap := []u8{len: (num_glyphs + 7) / 8}
	mut bbox_bitmap := []u8{len: (num_glyphs + 31) / 32 * 4}
	for gid, g in glyphs {
		if g.ncontours == 0 {
			woff2_put_i16(mut ncontour_s, 0)
			continue
		}
		if g.ncontours == -1 {
			woff2_put_i16(mut ncontour_s, -1)
			comp_s << g.comp
			if g.has_instr {
				woff2w_255ushort(mut glyph_s, g.comp_instr.len)!
				instr_s << g.comp_instr
			}
		} else {
			woff2_put_i16(mut ncontour_s, g.ncontours)
			mut previous := -1
			for e in g.endpts {
				woff2w_255ushort(mut npoints_s, e - previous)!
				previous = e
			}
			if g.xs.len != g.ys.len || g.xs.len != g.oncurve.len || g.xs.len == 0 {
				return error('woff2 write: glyph ${gid} has inconsistent point arrays')
			}
			mut lastx := 0
			mut lasty := 0
			for i, x in g.xs {
				dx := x - lastx
				dy := g.ys[i] - lasty
				lastx = x
				lasty = g.ys[i]
				if dx < -0xffff || dx > 0xffff || dy < -0xffff || dy > 0xffff {
					return error('woff2 write: glyph ${gid} delta is out of triplet range')
				}
				woff2w_triplet(mut flags_s, mut glyph_s, dx, dy, g.oncurve[i])!
			}
			woff2w_255ushort(mut glyph_s, g.instr.len)!
			instr_s << g.instr
			if g.overlap {
				overlap[gid / 8] |= u8(0x80) >> u8(gid % 8)
			}
		}
		bbox_bitmap[gid / 8] |= u8(0x80) >> u8(gid % 8)
		woff2_put_i16(mut bbox_s, g.xmin)
		woff2_put_i16(mut bbox_s, g.ymin)
		woff2_put_i16(mut bbox_s, g.xmax)
		woff2_put_i16(mut bbox_s, g.ymax)
	}
	mut has_overlap := false
	for b in overlap {
		if b != 0 {
			has_overlap = true
		}
	}
	mut out := []u8{cap: 36 + ncontour_s.len + npoints_s.len + flags_s.len + glyph_s.len +
		comp_s.len + bbox_bitmap.len + bbox_s.len + instr_s.len + overlap.len}
	woff2_put_u16(mut out, 0)
	woff2_put_u16(mut out, if has_overlap { 1 } else { 0 })
	woff2_put_u16(mut out, num_glyphs)
	woff2_put_u16(mut out, index_format)
	// The bbox sub-stream carries its bitmap as a prefix, so its declared size
	// covers both — the reader splits the bitmap off the same slice.
	sizes := [ncontour_s.len, npoints_s.len, flags_s.len, glyph_s.len, comp_s.len,
		bbox_bitmap.len + bbox_s.len, instr_s.len]
	for size in sizes {
		if size > 0xffffffff {
			return error('woff2 write: transformed sub-stream is too large')
		}
		woff2_put_u32(mut out, u32(size))
	}
	out << ncontour_s
	out << npoints_s
	out << flags_s
	out << glyph_s
	out << comp_s
	out << bbox_bitmap
	out << bbox_s
	out << instr_s
	if has_overlap {
		out << overlap
	}
	return out
}

fn woff2w_255ushort(mut out []u8, v int) ! {
	if v < 0 || v > 0xffff {
		return error('woff2 write: value does not fit 255UInt16')
	}
	if v <= 252 {
		out << u8(v)
	} else if v <= 505 {
		out << u8(255)
		out << u8(v - 253)
	} else if v <= 761 {
		out << u8(254)
		out << u8(v - 506)
	} else {
		out << u8(253)
		out << u8(v >> 8)
		out << u8(v & 0xff)
	}
}

// woff2w_master_adjustment reproduces fontTools' checkSumAdjustment: the sum
// of all original table checksums plus the reconstructed sfnt directory,
// subtracted from the spec's 0xB1B0AFBA magic.
fn woff2w_master_adjustment(flavor u32, tables []Woff2WriteTable) u32 {
	num := tables.len
	mut max_pow := 1
	for max_pow * 2 <= num {
		max_pow *= 2
	}
	mut entry_selector := 0
	mut p := max_pow
	for p > 1 {
		p /= 2
		entry_selector++
	}
	mut dir := []u8{}
	woff_append_u32(mut dir, flavor)
	woff_append_u16(mut dir, u16(num))
	woff_append_u16(mut dir, u16(max_pow * 16))
	woff_append_u16(mut dir, u16(entry_selector))
	woff_append_u16(mut dir, u16(num * 16 - max_pow * 16))
	mut off := 12 + 16 * num
	mut sum := u64(0)
	for t in tables {
		chk := if t.tag == 'head' {
			woff_head_dir_checksum(t.data)
		} else {
			woff_checksum(t.orig_data)
		}
		sum += u64(chk)
		for k in 0 .. 4 {
			dir << t.raw[k]
		}
		woff_append_u32(mut dir, chk)
		woff_append_u32(mut dir, u32(off))
		woff_append_u32(mut dir, u32(t.orig_len))
		off += (t.orig_len + 3) & ~3
	}
	sum += u64(woff_checksum(dir))
	return woff_head_adjustment_magic - u32(sum & 0xffffffff)
}
