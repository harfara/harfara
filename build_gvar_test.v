module harfara

import harfara.font
import harfara.shape

// Writer + product tests for the 14.4a gvar half: `font/build_tables.v`
// emits a minimal gvar, `font/instancer.v` bakes one coordinate into a static
// font, and `font/var.v` reads both back.
//
// Self-contained like `build_fvar_test.v`: every helper below has a bgvar_
// prefix, so `v test build_gvar_test.v` compiles this file alone. The
// big-endian readers here deliberately duplicate the engine's arithmetic; the
// pins prove the bytes, not a helper shared with the writer.
//
// The scratch font is two glyphs: .notdef is empty and gid 1 is one contour
// with points (100,0) and (200,300), advance 500. Its gvar has one embedded
// tuple at wght 700 (F2DOT14 peak 0x4000) carrying dx [10,-20,4,5,30,0] and
// dy [7,-3,0,0,0,0] across the two points plus four phantoms. The static pins
// are recorded from fontTools 4.66.1
// `instantiateVariableFont(font, {'wght': 700}, static=True)`: gid 1 becomes
// (110,7),(180,297) with advance 501, and fvar/gvar are absent. No Python runs
// at V test time.

// bgvar_be16 reads a big-endian u16 at off.
fn bgvar_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

// bgvar_be32 reads a big-endian u32 at off.
fn bgvar_be32(data []u8, off int) u32 {
	return (u32(data[off]) << 24) | (u32(data[off + 1]) << 16) | (u32(data[off + 2]) << 8) | u32(data[off + 3])
}

// bgvar_axis is the scratch wght axis in fvar spec form.
fn bgvar_axis() font.VariableAxisSpec {
	return font.VariableAxisSpec{
		tag:     'wght'
		minimum: 300
		deflt:   500
		maximum: 700
		flags:   0
		name_id: 256
	}
}

// bgvar_fvar builds an axis-only fvar: wght 300..700 default 500, so both
// normalized peaks (+1 at 700 and -1 at 300) are reachable for the break-fix.
fn bgvar_fvar() []u8 {
	return font.build_fvar([bgvar_axis()], []font.InstanceSpec{}) or {
		panic('fvar: ${err.msg()}')
	}
}

// bgvar_deltas is the per-glyph all-point delta table. The second array holds
// two outline points and four phantom points; phantom x indexes 2 and 3 differ
// by one, which is the advance shift the static product must bake in.
fn bgvar_deltas() []font.GvarGlyphDelta {
	return [
		font.GvarGlyphDelta{ dx: []i16{}, dy: []i16{} },
		font.GvarGlyphDelta{ dx: [i16(10), -20, 4, 5, 30, 0], dy: [i16(7), -3, 0, 0, 0, 0] },
	]
}

// bgvar_gvar builds the scratch gvar at the wght-700 peak.
fn bgvar_gvar() []u8 {
	return font.build_gvar([i16(0x4000)], bgvar_deltas()) or {
		panic('gvar: ${err.msg()}')
	}
}

// bgvar_glyph is gid 1's simple outline: one contour, points (100,0) and
// (200,300), both on-curve, packed the way glyf stores short/long deltas.
fn bgvar_glyph() []u8 {
	return [
		u8(0),
		1, // numberOfContours
		0,
		100, // xMin
		0,
		0, // yMin
		0,
		200, // xMax
		1,
		44, // yMax 300
		0,
		1, // endPtsOfContours
		0,
		0, // instructionLength
		0x37,
		0x13, // flags: short+short, short+long
		100,
		100, // x deltas
		0,
		1,
		44, // y deltas: 0, 300
		0, // even pad for short loca
	]
}

// bgvar_font assembles a scratch variable font carrying the supplied gvar.
fn bgvar_font(gvar []u8) []u8 {
	head := font.build_head(1000, [0, 0, 1000, 1000]!, false) or { panic('head: ${err.msg()}') }
	maxp := font.build_maxp(2) or { panic('maxp: ${err.msg()}') }
	hhea := font.build_hhea(800, -200, 0, 2) or { panic('hhea: ${err.msg()}') }
	hmtx := font.build_hmtx([u16(500), 500], [i16(0), 0], 2) or { panic('hmtx: ${err.msg()}') }
	mut glyf := []u8{len: 10}
	glyf << bgvar_glyph()
	loca := [u8(0), 0, 0, 5, 0, 16] // 0, 10, 32 bytes / 2
	name := font.build_name_minimal('Scratch', 'Regular') or { panic('name: ${err.msg()}') }
	cmap := font.build_cmap4([font.CmapMapping{ cp: 0x41, gid: 1 }]) or { panic('cmap: ${err.msg()}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('set head: ${err.msg()}') }
	b.set('maxp', maxp) or { panic('set maxp: ${err.msg()}') }
	b.set('hhea', hhea) or { panic('set hhea: ${err.msg()}') }
	b.set('hmtx', hmtx) or { panic('set hmtx: ${err.msg()}') }
	b.set('glyf', glyf) or { panic('set glyf: ${err.msg()}') }
	b.set('loca', loca) or { panic('set loca: ${err.msg()}') }
	b.set('name', name) or { panic('set name: ${err.msg()}') }
	b.set('cmap', cmap) or { panic('set cmap: ${err.msg()}') }
	b.set('fvar', bgvar_fvar()) or { panic('set fvar: ${err.msg()}') }
	b.set('gvar', gvar) or { panic('set gvar: ${err.msg()}') }
	return b.build() or { panic('build: ${err.msg()}') }
}

// bgvar_points reads a static font's gid-1 points through the engine's own
// glyf reader, so the pin is about the product bytes rather than a writer copy.
fn bgvar_points(data []u8) ([]int, []int, []int) {
	sfnt := font.parse_sfnt(data) or { panic('parse: ${err.msg()}') }
	glyf := sfnt.table_data(font.tag_glyf)
	loca := sfnt.table_data(font.tag_loca)
	start, stop := font.var_loca_range(loca, glyf.len, 1, false) or { panic('loca: ${err.msg()}') }
	xs, ys, ends := font.var_read_glyph_points(glyf, start, stop) or { panic('points: ${err.msg()}') }
	return xs, ys, ends
}

fn test_bgvar_byte_pins() {
	gvar := bgvar_gvar()
	assert gvar.len == 52, 'gvar is ${gvar.len} bytes, want 20 header + 6 offsets + 26 glyph data'

	assert bgvar_be16(gvar, 0) == 1, 'gvar majorVersion moved from +0'
	assert bgvar_be16(gvar, 2) == 0, 'gvar minorVersion moved from +2'
	assert bgvar_be16(gvar, 4) == 1, 'gvar axisCount moved from +4'
	assert bgvar_be16(gvar, 6) == 0, 'gvar sharedTupleCount is not 0'
	assert bgvar_be32(gvar, 8) == 26, 'gvar sharedTuplesOffset moved from +8'
	assert bgvar_be16(gvar, 12) == 2, 'gvar glyphCount moved from +12'
	assert bgvar_be16(gvar, 14) == 0, 'gvar flags must select short offsets'
	assert bgvar_be32(gvar, 16) == 26, 'gvar glyphVariationDataArrayOffset moved from +16'
	assert gvar[..20] == [u8(0), 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 26, 0, 2, 0, 0, 0, 0, 0, 26], 'gvar header bytes moved'

	// Offsets are in two-byte units: .notdef is empty (start == stop), and
	// gid 1's data runs from byte 26 to the end of the table.
	assert bgvar_be16(gvar, 20) == 0 && bgvar_be16(gvar, 22) == 0, 'empty .notdef is not a zero-length range'
	assert bgvar_be16(gvar, 24) == 13, 'gid 1 data end offset is not 26 bytes'

	// The gid-1 block: shared-points flag plus one tuple, aux at +10,
	// variationDataSize 14 (two seven-byte delta runs), embedded peak 1.0,
	// all-points run, byte-packed x and y runs, and one even-alignment pad.
	assert gvar[26..52] == [
		u8(0x80),
		1, // tupleVariationCount
		0,
		10, // dataOffsetToAux
		0,
		14, // variationDataSize
		0x80,
		0, // tupleIndex: embedded, shared points
		0x40,
		0, // F2DOT14 peak 1.0
		0, // shared point count 0 = all points
		5,
		10,
		0xec,
		4,
		5,
		30,
		0, // x run: 10, -20, 4, 5, 30, 0
		5,
		7,
		0xfd,
		0,
		0,
		0,
		0, // y run: 7, -3, 0, 0, 0, 0
		0, // pad
	], 'gid 1 tuple bytes moved'
	assert gvar.hex() == '00010000000100000000001a000200000000001a00000000000d8001000a000e8000400000050aec04051e000507fd0000000000', 'written gvar is not the pinned byte string'

	// F2DOT14 conversion is exact at the peak and at the extremes callers use.
	assert font.gvar_f2dot14(1.0) or { panic('f2dot14: ${err.msg()}') } == i16(0x4000), '1.0 is not F2DOT14 0x4000'
	assert font.gvar_f2dot14(-1.0) or { panic('f2dot14: ${err.msg()}') } == i16(0xc000), '-1.0 is not F2DOT14 0xC000'
}

fn test_bgvar_engine_roundtrip() {
	built := bgvar_font(bgvar_gvar())
	mut loaded := shape.load_font_bytes(built) or { panic('load: ${err.msg()}') }
	assert loaded.is_variable(), 'a font with fvar and gvar is not variable'

	// The default coordinate is scalar zero: the outline reads back untouched.
	def := loaded.instanced_glyph_points(1) or { panic('default: ${err.msg()}') }
	assert def.xs == [100, 200], 'default instance moved x, got ${def.xs}'
	assert def.ys == [0, 300], 'default instance moved y, got ${def.ys}'
	assert def.advance_dx == 0, 'default advance shift is not zero, got ${def.advance_dx}'

	// At the emitted peak the scalar is exactly one, so every written delta
	// lands on its point and the phantom pair adds one to the advance.
	loaded.set_var_coords([700.0]) or { panic('set coords: ${err.msg()}') }
	peak := loaded.instanced_glyph_points(1) or { panic('peak: ${err.msg()}') }
	assert peak.xs == [110, 180], 'peak instance x is not the written delta, got ${peak.xs}'
	assert peak.ys == [7, 297], 'peak instance y is not the written delta, got ${peak.ys}'
	assert peak.end_pts == [1], 'instancing changed the contour ends, got ${peak.end_pts}'
	assert peak.advance_dx == 1, 'phantom right-left is not 1, got ${peak.advance_dx}'

	// The same answer through the raw delta reader, independent of Face state.
	gvar := bgvar_gvar()
	dx, dy := font.var_gvar_deltas(gvar, ['wght'], 1, [1.0], [100, 200], [0, 300], [1]) or {
		panic('deltas: ${err.msg()}')
	}
	// The reader answers 16.16 fixed-point totals, so each written unit is
	// scaled by 0x10000 before the engine rounds it back once.
	assert dx == [i64(10) << 16, i64(-20) << 16, i64(4) << 16, i64(5) << 16, i64(30) << 16, 0], 'raw peak x deltas moved, got ${dx}'
	assert dy == [i64(7) << 16, i64(-3) << 16, 0, 0, 0, 0], 'raw peak y deltas moved, got ${dy}'
	zdx, zdy := font.var_gvar_deltas(gvar, ['wght'], 1, [0.0], [100, 200], [0, 300], [1]) or {
		panic('deltas: ${err.msg()}')
	}
	assert zdx == [i64(0), 0, 0, 0, 0, 0] && zdy == [i64(0), 0, 0, 0, 0, 0], 'default coordinate produced deltas'
}

fn test_bgvar_static_instance() {
	built := bgvar_font(bgvar_gvar())

	// Recorded varLib static=True output at wght 700.
	at_peak := font.instantiate_static(built, [f64(700)]) or { panic('instance: ${err.msg()}') }
	sfnt := font.parse_sfnt(at_peak) or { panic('parse static: ${err.msg()}') }
	assert !sfnt.has(font.tag_fvar) && !sfnt.has(font.tag_gvar) && !sfnt.has(font.tag_avar) && !sfnt.has(font.tag_hvar), 'a static font kept a variation table'
	xs, ys, ends := bgvar_points(at_peak)
	assert xs == [110, 180], 'static x is not varLib peak output, got ${xs}'
	assert ys == [7, 297], 'static y is not varLib peak output, got ${ys}'
	assert ends == [1], 'static contour ends moved, got ${ends}'
	face := font.new_face(at_peak) or { panic('new_face: ${err.msg()}') }
	assert face.advances[1] == 501, 'static advance is not 500 + phantom shift 1, got ${face.advances[1]}'
	loaded := shape.load_font_bytes(at_peak) or { panic('load static: ${err.msg()}') }
	assert !loaded.is_variable(), 'the static product still reports as variable'

	// At the default coordinate varLib produces the uninterpolated outline and
	// the base advance, so the same builder must bake no delta at all.
	at_default := font.instantiate_static(built, [f64(500)]) or { panic('instance: ${err.msg()}') }
	dxs, dys, _ := bgvar_points(at_default)
	assert dxs == [100, 200] && dys == [0, 300], 'default static instance is not the base outline, got ${dxs}/${dys}'
	dface := font.new_face(at_default) or { panic('new_face: ${err.msg()}') }
	assert dface.advances[1] == 500, 'default static advance moved, got ${dface.advances[1]}'
}

fn test_bgvar_refusals() {
	// Writer-side validation.
	if _ := font.build_gvar([]i16{}, bgvar_deltas()) {
		assert false, 'a peak with no axes built without error'
	}
	if _ := font.build_gvar([i16(0x4000)], [font.GvarGlyphDelta{ dx: [i16(1)], dy: []i16{} }]) {
		assert false, 'mismatched x and y delta lengths built without error'
	}

	gvar := bgvar_gvar()
	base_x := [100, 200]
	base_y := [0, 300]
	// An axisCount that disagrees with fvar is refused rather than zipped.
	mut wrong_axes := gvar.clone()
	wrong_axes[5] = 2
	if d1, d2 := font.var_gvar_deltas(wrong_axes, ['wght'], 1, [1.0], base_x, base_y, [1]) {
		_ = d1
		_ = d2
		assert false, 'a gvar with two axes answered a one-axis face'
	}

	// An aux offset outside the glyph's variation data is refused, and so is a
	// table cut before the tuple's delta runs finish.
	mut bad_aux := gvar.clone()
	bad_aux[29] = 0xff
	if d1, d2 := font.var_gvar_deltas(bad_aux, ['wght'], 1, [1.0], base_x, base_y, [1]) {
		_ = d1
		_ = d2
		assert false, 'an aux offset past the glyph data was read'
	}
	if d1, d2 := font.var_gvar_deltas(gvar[..44], ['wght'], 1, [1.0], base_x, base_y, [1]) {
		_ = d1
		_ = d2
		assert false, 'a truncated y delta run was read as deltas'
	}

	// A gid past glyphCount is outside the writer's table: the raw reader
	// answers zeros for it, and the face refuses to instance it at all.
	zdx, zdy := font.var_gvar_deltas(gvar, ['wght'], 9, [1.0], base_x, base_y, [1]) or {
		panic('deltas: ${err.msg()}')
	}
	assert zdx == [i64(0), 0, 0, 0, 0, 0] && zdy == [i64(0), 0, 0, 0, 0, 0], 'a gid past glyphCount got deltas'
	mut loaded := shape.load_font_bytes(bgvar_font(gvar)) or { panic('load: ${err.msg()}') }
	loaded.set_var_coords([700.0]) or { panic('coords: ${err.msg()}') }
	if _ := loaded.instanced_glyph_points(9) {
		assert false, 'a gid past glyphCount was instanced'
	}
}

// bgvar_many_points_glyph is a simple glyph with one contour of 2000 on-curve
// points, x = 10,20,...,20000 and y = 0, stored as repeated flag runs plus one
// byte per x delta.
fn bgvar_many_points_glyph() []u8 {
	mut g := []u8{}
	g << [u8(0), 1] // numberOfContours 1
	g << [u8(0), 10, 0, 0] // xMin 10, yMin
	g << [u8(0x4e), 0x20, 0, 0] // xMax 20000, yMax 0
	g << [u8(0x07), 0xcf] // endPtsOfContours: the single contour ends at 1999
	g << [u8(0), 0] // instructionLength
	for _ in 0 .. 7 {
		g << [u8(0x3b), 0xff] // on-curve, x short+positive, y same; 255 repeats
	}
	g << [u8(0x3b), 0xcf] // the last 208 flags
	for _ in 0 .. 2000 {
		g << u8(10) // x deltas, all +10
	}
	return g
}

// bgvar_composite_glyph repeats gid 1 `times` times at no offset: a few
// hundred bytes of component records that flatten to times*2000 points when
// instanced.
fn bgvar_composite_glyph(times int) []u8 {
	mut g := []u8{}
	g << [u8(0xff), 0xff] // numberOfContours -1
	g << [u8(0), 0, 0, 0, 0, 0, 0, 0] // bbox
	for i in 0 .. times {
		flags := if i == times - 1 { u16(0x0002) } else { u16(0x0022) }
		g << [u8(flags >> 8), u8(flags & 0xff), 0, 1] // args are xy, component gid 1
		g << [u8(0), 0] // dx, dy
	}
	return g
}

// bgvar_composite_font assembles the short-loca face for the loca promotion:
// gid 1 is the 2000-point contour and gids 2..4 each repeat it 30 times, so
// the stored glyf is a few KiB while the instanced one is three 60000-point
// outlines, well past a short loca's 131070 bytes.
fn bgvar_composite_font() []u8 {
	head := font.build_head(1000, [0, 0, 1000, 1000]!, false) or { panic('head: ${err.msg()}') }
	maxp := font.build_maxp(5) or { panic('maxp: ${err.msg()}') }
	hhea := font.build_hhea(800, -200, 0, 5) or { panic('hhea: ${err.msg()}') }
	hmtx := font.build_hmtx([u16(500), 500, 500, 500, 500], [i16(0), 0, 0, 0, 0], 5) or {
		panic('hmtx: ${err.msg()}')
	}
	mut glyf := []u8{len: 10} // empty .notdef
	mut offs := [0, 10]
	glyf << bgvar_many_points_glyph()
	offs << glyf.len
	for _ in 0 .. 3 {
		glyf << bgvar_composite_glyph(30)
		offs << glyf.len
	}
	mut loca := []u8{}
	for off in offs {
		assert off % 2 == 0, 'short loca needs even offsets, got ${off}'
		half := off / 2
		loca << u8(half >> 8)
		loca << u8(half)
	}
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('set head: ${err.msg()}') }
	b.set('maxp', maxp) or { panic('set maxp: ${err.msg()}') }
	b.set('hhea', hhea) or { panic('set hhea: ${err.msg()}') }
	b.set('hmtx', hmtx) or { panic('set hmtx: ${err.msg()}') }
	b.set('glyf', glyf) or { panic('set glyf: ${err.msg()}') }
	b.set('loca', loca) or { panic('set loca: ${err.msg()}') }
	b.set('fvar', bgvar_fvar()) or { panic('set fvar: ${err.msg()}') }
	return b.build() or { panic('build: ${err.msg()}') }
}

// The instanced glyf overflows a short loca, so the writer must promote the
// output to 32-bit offsets and say so in head: a u16 entry would wrap and
// send the reader to an unrelated outline. Every composite is read back at
// its full flattened point count.
fn test_bgvar_static_instance_short_loca_promotes() {
	built := bgvar_composite_font()
	inst := font.instantiate_static(built, [f64(700)]) or { panic('instance: ${err.msg()}') }
	sfnt := font.parse_sfnt(inst) or { panic('parse static: ${err.msg()}') }
	glyf := sfnt.table_data(font.tag_glyf)
	loca := sfnt.table_data(font.tag_loca)
	long := bgvar_be16(sfnt.table_data(font.tag_head), 50) == 1
	assert long, 'the promoted loca is not flagged long in head'
	for gid in [2, 3, 4] {
		start, stop := font.var_loca_range(loca, glyf.len, gid, true) or {
			panic('gid ${gid} loca: ${err.msg()}')
		}
		xs, _, ends := font.var_read_glyph_points(glyf, start, stop) or {
			panic('gid ${gid} points: ${err.msg()}')
		}
		assert xs.len == 60000, 'gid ${gid} flattens to 60000 points, got ${xs.len}'
		assert ends.len == 30 && ends[29] == 59999, 'gid ${gid} ends at 59999 in 30 contours, got ${ends.len} ends'
	}
	last := bgvar_be32(loca, 5 * 4) // the last of the six entries
	assert int(last) == glyf.len, 'the last loca entry names the end of glyf, got ${last} of ${glyf.len}'
}

fn test_bgvar_break_fix() {
	gvar := bgvar_gvar()

	// Zero the first x delta byte: point 0's x stays at its base value while
	// every other point still moves. The break is in the table, not in a knob.
	mut zeroed := gvar.clone()
	zeroed[38] = 0
	assert zeroed != gvar, 'zeroing a delta byte did not change the table'
	mut zf := shape.load_font_bytes(bgvar_font(zeroed)) or { panic('load: ${err.msg()}') }
	zf.set_var_coords([700.0]) or { panic('coords: ${err.msg()}') }
	zpeak := zf.instanced_glyph_points(1) or { panic('peak: ${err.msg()}') }
	assert zpeak.xs == [100, 180], 'the zeroed point did not stay at its base x, got ${zpeak.xs}'
	assert zpeak.ys == [7, 297], 'zeroing an x delta changed y'

	// Flip the peak to -1 (wght 300): the deltas now respond at the wrong end
	// of the axis and the emitted peak coordinate is inert.
	flipped := font.build_gvar([i16(0xc000)], bgvar_deltas()) or { panic('gvar: ${err.msg()}') }
	mut ff := shape.load_font_bytes(bgvar_font(flipped)) or { panic('load: ${err.msg()}') }
	ff.set_var_coords([700.0]) or { panic('coords: ${err.msg()}') }
	wrong := ff.instanced_glyph_points(1) or { panic('peak: ${err.msg()}') }
	assert wrong.xs == [100, 200] && wrong.ys == [0, 300], 'the flipped peak still responded at wght 700, got ${wrong.xs}/${wrong.ys}'
	ff.set_var_coords([300.0]) or { panic('coords: ${err.msg()}') }
	respond := ff.instanced_glyph_points(1) or { panic('peak: ${err.msg()}') }
	assert respond.xs == [110, 180] && respond.ys == [7, 297], 'the flipped peak did not respond at wght 300, got ${respond.xs}/${respond.ys}'
}
