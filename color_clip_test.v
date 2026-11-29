module harfara

import harfara.font
import harfara.raster
import harfara.shape

// Slice 14.7c: COLR v1 clip boxes. Self-contained: every helper has a cc_
// prefix, so `v test color_clip_test.v` compiles this file alone.
//
// Reference legs (measured, not guessed):
//
//   * fontTools 4.66.1 decompiles both COLR byte strings below as
//     ClipList(format=1, clipCount=1, ClipRecord[5, 6] -> ClipBox) with
//     boxes (1, 0, 0, 250, 250) and (2, 0, 0, 250, 250, varIndexBase=1).
//     The static box is a u8 format plus four int16 FWORD edges in design
//     units; the variable box adds a uint32 varIndexBase. COLR header offset
//     22 names the ClipList; Paint formats 12/13 are transforms, not clip
//     boxes, and OpenType 1.9.1 has no corner-radius field in a ClipBox.
//   * The scratch face carries one CPAL palette (red, green) and a square
//     outline at glyph 10, covering the 8px pixels
//     3333330a / ffffff33 * 3 (see tools/colorref.py). Clip box (0,0,250,250)
//     keeps columns 0..1 and rows 2..3: four opaque red pixels, against the
//     sixteen mixed pixels of the unclipped paint. The variable box grows to
//     (0,0,8442,8442) at coordinate 1.0, so nothing is cropped there.

const cc_static_hex = '000100000000000000000000000000000022000000000000003700000000000000000000000100050000000a0a000006000a020000400001000000010005000600000c010000000000fa00fa'
const cc_var_hex = '0001000000000000000000000000000000220000000000000070000000670000003b0000000100050000000a0a000006000a03000040000000000000010000000c00010000001a000100010001000040004000000000050001000100000000000000002000200000020005000102030401000000010005000600000c020000000000fa00fa00000001'
const cc_pixels_unclipped = 'ff000033ff000033ff000033ff00000aff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff000033'
const cc_pixels_clipped = 'ff0000ffff0000ffff0000ffff0000ff'

const cc_glyph_count = 16
const cc_base = u16(5)
const cc_layer = u16(10)

fn cc_hex(data []u8) string {
	digits := '0123456789abcdef'
	mut out := []u8{cap: data.len * 2}
	for b in data {
		out << digits[int(b >> 4)]
		out << digits[int(b & 0xf)]
	}
	return out.bytestr()
}

fn cc_pixels_hex(bm raster.ColorBitmap) string {
	return cc_hex(bm.pixels)
}

fn cc_patch(data []u8, at int, value u8) []u8 {
	mut out := data.clone()
	out[at] = value
	return out
}

fn cc_static_fixture() []u8 {
	return font.build_colr_v1_clip([font.CpBase{
		base_gid: cc_base
		paint:    font.cp_glyph(cc_layer, font.cp_solid(0, 0x4000))
	}], [font.clip_static(cc_base, 6, 0, 0, 250, 250)], font.CpVariation{}) or {
		panic('static clip writer refused: ${err}')
	}
}

fn cc_var_fixture() []u8 {
	return font.build_colr_v1_clip([font.CpBase{
		base_gid: cc_base
		paint:    font.cp_glyph(cc_layer, font.cp_var_solid(0, 0x4000, 0))
	}], [font.clip_var(cc_base, 6, 0, 0, 250, 250, 1)], font.CpVariation{
		deltas: [0, 0, 0, 0x2000, 0x2000]
		peak:   0x4000
	}) or { panic('var clip writer refused: ${err}') }
}

fn cc_square(x0 int, y0 int, x1 int, y1 int) font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [x0, x1, x1, x0]
		ys:       [y0, y0, y1, y1]
		on_curve: [true, true, true, true]
		end_pts:  [3]
	}
}

// cc_font assembles a loadable scratch TrueType face around one COLR table.
fn cc_font(colr []u8) []u8 {
	mut outlines := []font.GlyfOutline{len: cc_glyph_count, init: font.GlyfOutline{}}
	outlines[cc_layer] = cc_square(0, 0, 400, 400)
	mut bodies := [][]u8{cap: cc_glyph_count}
	for o in outlines {
		bodies << font.write_simple_glyph(&o) or { panic('glyph writer refused: ${err}') }
	}
	glyf, loca, long := font.build_glyf_loca(bodies) or { panic('glyf writer refused: ${err}') }
	advances := []u16{len: cc_glyph_count, init: 700}
	lsbs := []i16{len: cc_glyph_count, init: 0}
	cpal := font.build_cpal_v0([
		[font.CpalColor{255, 0, 0, 255}, font.CpalColor{0, 255, 0, 255}],
	], 2) or { panic('CPAL writer refused: ${err}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', font.build_head(1000, [0, 0, 800, 800]!, long) or { panic(err) }) or { panic(err) }
	b.set('maxp', font.build_maxp(cc_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('hhea', font.build_hhea(800, -200, 0, cc_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('hmtx', font.build_hmtx(advances, lsbs, cc_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('glyf', glyf) or { panic(err) }
	b.set('loca', loca) or { panic(err) }
	b.set('cmap', font.build_cmap4([font.CmapMapping{ cp: 0x41, gid: int(cc_base) }]) or { panic(err) }) or { panic(err) }
	b.set('name', font.build_name_minimal('Color Clip V1', 'Regular') or { panic(err) }) or { panic(err) }
	b.set('COLR', colr) or { panic(err) }
	b.set('CPAL', cpal) or { panic(err) }
	return b.build() or { panic('scratch color font would not build: ${err}') }
}

fn cc_load(colr []u8) &shape.Font {
	return shape.load_font_bytes(cc_font(colr)) or { panic('scratch font would not load: ${err}') }
}

fn cc_render_unclipped(colr []u8, coord f64) raster.ColorBitmap {
	return cc_load(colr).face.render_colr_v1_paint(cc_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, coord) or { panic('v1 paint refused: ${err}') }
}

fn cc_render_clipped(colr []u8, coord f64) raster.ColorBitmap {
	return cc_load(colr).face.render_colr_v1_clipped(cc_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, coord) or { panic('clip render refused: ${err}') }
}

fn cc_expect_error(name string, err_msg string) {
	assert err_msg.len > 0, '${name} answered an empty reason'
}

// ---- byte pins ------------------------------------------------------------

fn test_cc_writer_bytes_are_recorded() {
	static_bytes := cc_static_fixture()
	assert cc_hex(static_bytes) == cc_static_hex, 'static clip bytes moved from the fontTools pin'
	assert static_bytes.len == 76, 'static clip length moved from 76'
	var_bytes := cc_var_fixture()
	assert cc_hex(var_bytes) == cc_var_hex, 'var clip bytes moved from the fontTools pin'
	assert var_bytes.len == 137, 'var clip length moved from 137'

	rs := font.new_reader(static_bytes)
	assert int(rs.u32_at(22)) == 55, 'clipListOffset moved from 55'
	assert rs.u8_at(55) == 1 && int(rs.u32_at(56)) == 1, 'ClipList header moved'
	assert [int(rs.u16_at(60)), int(rs.u16_at(62))] == [int(cc_base), 6], 'ClipRecord range moved'
	assert int(rs.u24_at(64)) == 12, 'ClipBox offset moved from 12'
	assert [rs.u8_at(67), rs.i16_at(68), rs.i16_at(70), rs.i16_at(72), rs.i16_at(74)] == [
		u8(1),
		i16(0),
		i16(0),
		i16(250),
		i16(250),
	], 'static ClipBox fields moved'

	rv := font.new_reader(var_bytes)
	assert [int(rv.u32_at(22)), int(rv.u32_at(26)), int(rv.u32_at(30))] == [112, 103, 59], 'var clip/list/map/store offsets moved'
	assert rv.u8_at(124) == 2 && int(rv.u32_at(133)) == 1, 'var ClipBox format/varIndexBase moved'

	clips := font.parse_colr_clip(static_bytes) or { panic('static parse refused: ${err}') }
	assert clips.num_boxes() == 1, 'static ClipList count moved'
	b := clips.box_for(cc_base) or { panic('glyph 5 has no box') }
	assert [b.format, b.x_min, b.y_min, b.x_max, b.y_max] == [u8(1), i16(0), i16(0), i16(250),
		i16(250)], 'static parsed box moved'
	assert clips.box_for(7) == none, 'glyph 7 should carry no box'
	vclips := font.parse_colr_clip(var_bytes) or { panic('var parse refused: ${err}') }
	vb := vclips.box_for(6) or { panic('glyph 6 has no var box') }
	assert [vb.format, vb.x_min, vb.y_min, vb.x_max, vb.y_max, vb.var_index] == [
		u8(2),
		i16(0),
		i16(0),
		i16(250),
		i16(250),
		u32(1),
	], 'var parsed box moved'
}

fn test_cc_optional_clip_list_is_empty() {
	plain := font.build_colr_v1_paint([font.CpBase{
		base_gid: cc_base
		paint:    font.cp_glyph(cc_layer, font.cp_solid(0, 0x4000))
	}], font.CpVariation{}) or { panic('plain writer refused: ${err}') }
	clips := font.parse_colr_clip(plain) or { panic('empty parse refused: ${err}') }
	assert clips.num_boxes() == 0, 'a zero clipListOffset must parse as no boxes'
	assert clips.box_for(cc_base) == none, 'a plain table must name no box'
	src := cc_render_unclipped(plain, 0.0)
	got := cc_render_clipped(plain, 0.0)
	assert cc_pixels_hex(got) == cc_pixels_hex(src), 'no clip box must leave the paint untouched'
}

// ---- rendering pins -------------------------------------------------------

fn test_cc_render_clipped_to_static_box() {
	static_bytes := cc_static_fixture()
	src := cc_render_unclipped(static_bytes, 0.0)
	assert [src.width, src.height, src.left, src.top] == [4, 4, 0, 4], 'unclipped box moved'
	assert cc_pixels_hex(src) == cc_pixels_unclipped, 'unclipped pixels moved from the recorded pin'
	got := cc_render_clipped(static_bytes, 0.0)
	assert [got.width, got.height, got.left, got.top] == [2, 2, 0, 2], 'clipped box moved'
	assert cc_pixels_hex(got) == cc_pixels_clipped, 'clipped pixels moved from the recorded pin'
	assert got.alpha_sum() == 1020 && got.alpha_sum() < src.alpha_sum(), 'clip must remove ink'
}

fn test_cc_var_clip_with_coordinate() {
	var_bytes := cc_var_fixture()
	c := font.parse_colr_paints(var_bytes) or { panic('var graph parse refused: ${err}') }
	clips := font.parse_colr_clip(var_bytes) or { panic('var clip parse refused: ${err}') }
	b := clips.box_for(cc_base) or { panic('glyph 5 has no var box') }
	at_zero := font.resolve_clip_box(&c, b, 0.0) or { panic('resolve at 0 refused: ${err}') }
	assert [at_zero.x_min, at_zero.y_min, at_zero.x_max, at_zero.y_max] == [
		i16(0),
		i16(0),
		i16(250),
		i16(250),
	], 'at coordinate 0 the box must be its default'
	at_one := font.resolve_clip_box(&c, b, 1.0) or { panic('resolve at 1 refused: ${err}') }
	assert [at_one.x_min, at_one.y_min, at_one.x_max, at_one.y_max] == [
		i16(0),
		i16(0),
		i16(8442),
		i16(8442),
	], 'at coordinate 1 the box must grow by the +0x2000 deltas'
	assert cc_pixels_hex(cc_render_clipped(var_bytes, 0.0)) == cc_pixels_clipped, 'var clip at 0 must crop like the static box'
	assert cc_pixels_hex(cc_render_clipped(var_bytes, 1.0)) == cc_pixels_unclipped, 'var clip at 1 must uncover the whole square'
}

fn test_cc_clip_color_bitmap_pixel_centers() {
	src := cc_render_unclipped(cc_static_fixture(), 0.0)
	// x 0..250 keeps columns 0/1; y 100..500 keeps rows 0/1/2. The mixed
	// top row proves the crop copies pixels rather than filling a rectangle.
	box := font.ClipBox{
		start_gid: cc_base
		end_gid:   cc_base
		format:    u8(1)
		x_min:     0
		y_min:     100
		x_max:     250
		y_max:     500
		var_index: font.clip_no_var
	}
	got := font.clip_color_bitmap(src, box, 8.0 / 1000.0)
	assert [got.width, got.height, got.left, got.top] == [2, 3, 0, 4], 'cropped box moved'
	assert cc_hex(got.pixels) == 'ff000033ff000033ff0000ffff0000ffff0000ffff0000ff', 'cropped pixel centers moved from the recorded pin'
	outside := font.ClipBox{
		start_gid: cc_base
		end_gid:   cc_base
		format:    u8(1)
		x_min:     500
		y_min:     500
		x_max:     600
		y_max:     600
		var_index: font.clip_no_var
	}
	assert font.clip_color_bitmap(src, outside, 8.0 / 1000.0).is_empty(), 'a box outside the ink must answer an empty bitmap'
}

// ---- refusals -------------------------------------------------------------

fn test_cc_malformed_boxes_are_refused() {
	base := cc_static_fixture()
	bad_list := cc_patch(base, 55, 2) // ClipList format 2 is not defined
	res_list := font.parse_colr_clip(bad_list) or {
		cc_expect_error('bad list format', err.msg())
		assert err.msg().contains('ClipList format'), 'wrong reason: ${err}'
		return
	}
	assert false, 'bad ClipList format was accepted: ${res_list.num_boxes()}'

	bad_box := cc_patch(base, 67, 3) // ClipBox format 3 is not defined
	res_box := font.parse_colr_clip(bad_box) or {
		cc_expect_error('bad box format', err.msg())
		assert err.msg().contains('box format'), 'wrong reason: ${err}'
		return
	}
	assert false, 'bad ClipBox format was accepted: ${res_box.num_boxes()}'

	mut degenerate := base.clone()
	degenerate[72] = 0 // xMin == xMax after patching xMax to zero
	res_degen := font.parse_colr_clip(degenerate) or {
		cc_expect_error('degenerate box', err.msg())
		assert err.msg().contains('degenerate'), 'wrong reason: ${err}'
		return
	}
	assert false, 'degenerate box was accepted: ${res_degen.num_boxes()}'

	mut inverted := base.clone()
	inverted[60] = 9 // start > end
	res_inverted := font.parse_colr_clip(inverted) or {
		cc_expect_error('inverted range', err.msg())
		assert err.msg().contains('range'), 'wrong reason: ${err}'
		return
	}
	assert false, 'inverted glyph range was accepted: ${res_inverted.num_boxes()}'

	truncated := base[..base.len - 1].clone()
	res_truncated := font.parse_colr_clip(truncated) or {
		cc_expect_error('truncated box', err.msg())
		assert err.msg().contains('runs past'), 'wrong reason: ${err}'
		return
	}
	assert false, 'truncated ClipBox was accepted: ${res_truncated.num_boxes()}'

	// Format 2 with no variation store: the box becomes variable but the
	// table has neither a DeltaSetIndexMap nor an ItemVariationStore.
	mut no_store := cc_patch(base, 67, 2)
	no_store << [u8(0), 0, 0, 0]
	res_store := font.parse_colr_clip(no_store) or {
		cc_expect_error('var box without store', err.msg())
		assert err.msg().contains('no DeltaSetIndexMap/store'), 'wrong reason: ${err}'
		return
	}
	assert false, 'variable box without a store was accepted: ${res_store.num_boxes()}'
}

fn test_cc_writer_refuses_bad_specs() {
	plain := font.build_colr_v1_paint([font.CpBase{
		base_gid: cc_base
		paint:    font.cp_solid(0, 0x4000)
	}], font.CpVariation{}) or { panic('plain writer refused: ${err}') }
	res_degen := font.attach_colr_clip(plain, [font.clip_static(5, 5, 10, 0, 10, 100)]) or {
		cc_expect_error('degenerate spec', err.msg())
		assert err.msg().contains('degenerate'), 'wrong reason: ${err}'
		return
	}
	assert false, 'writer accepted a degenerate box: ${res_degen.len}'

	res_range := font.attach_colr_clip(plain, [font.clip_static(9, 5, 0, 0, 100, 100)]) or {
		cc_expect_error('inverted spec', err.msg())
		assert err.msg().contains('range'), 'wrong reason: ${err}'
		return
	}
	assert false, 'writer accepted an inverted range: ${res_range.len}'

	res_var := font.attach_colr_clip(plain, [font.clip_var(5, 5, 0, 0, 100, 100, 0)]) or {
		cc_expect_error('var spec without store', err.msg())
		assert err.msg().contains('no variation store'), 'wrong reason: ${err}'
		return
	}
	assert false, 'writer accepted a var box with no store: ${res_var.len}'

	clipped := cc_static_fixture()
	res_again := font.attach_colr_clip(clipped, [font.clip_static(5, 5, 0, 0, 100, 100)]) or {
		cc_expect_error('second attach', err.msg())
		assert err.msg().contains('already has a ClipList'), 'wrong reason: ${err}'
		return
	}
	assert false, 'writer accepted a second ClipList: ${res_again.len}'
}
