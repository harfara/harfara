module harfara

import harfara.font
import harfara.raster
import harfara.shape

// Slice 14.7a: COLR v1 building and v1 paint rendering on a scratch font.
//
// The corpus carries no color table (raster_color_test.v sweeps all 30 faces),
// so this file assembles a loadable TrueType face from the writers in
// font/build_tables.v, font/outline_conv.v and the two new color writers. It
// is self-contained: every helper has a cb_ prefix, so
// `v test color_build_test.v` compiles this file alone.
//
// Every pin is recorded in tools/colorref.py, the house-pattern reference leg:
// fontTools 4.66.1 decompiles the emitted COLR bytes to the paint tree below
// and compiles the same spec to its own (differently interleaved) bytes; the
// RGBA bytes are a Python source-over twin's output from the stb-derived
// coverages also recorded there. Nanoemoji 0.16.0 equivalence is pinned in
// tools/nanoemoji_ref.py (byte-identical single-layer COLR/CPAL, tree parity
// for two layers); clip boxes and var paints have their own pins.

const cb_colr_hex = '0001000000000000000000000000000000220000003e000000000000000000000000' +
	'000000020005000000100007000000160102000000000a00001e000c000000020000' +
	'000c000000120a00000c000a0a00000b000b02000040000200014000'

const cb_cpal_hex = '000000020002000400000010000000020000ffff00ff00ffff0000ffffffffff'

const cb_colr_glyph_hex = '0001000000000000000000000000000000220000003b000000000000000000000000' +
	'000000020005000000100007000000160102000000000b0005000000020000000c00' +
	'0000120a00000c000a0a00000b000b02000040000200014000'

const cb_pixels5_hex = 'ff000033ff000033ff0000332cd5003100ff003300ff003300ff0014ff0000ffff0000ffff0000ff0cf300d600ff00ff' +
	'00ff00ff00ff0066ff0000ffff0000ffff0000ff0cf300d600ff00ff00ff00ff00ff0066ff0000ffff0000ffff0000ff' +
	'0cf300d600ff00ff00ff00ff00ff0066'

const cb_pixels7_hex = 'ff000066ff000066ff000066ff000066ff000066ff000066ff000029ff0000ffff0000ffff0000ffff0000ffff0000ff' +
	'ff0000ffff000066ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff0000ffff0000ffff0000ff' +
	'ff0000ffff0000ffff0000ffff000066ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff0000ff' +
	'ff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ff' +
	'ff000066'

struct CbCase {
	gid u16
	hex string
	w   int
	h   int
	top int
}

const cb_glyphs = 16
const cb_base_a = u16(5)
const cb_base_b = u16(7)
const cb_layer_c = u16(10)
const cb_layer_d = u16(11)
const cb_layer_e = u16(12)

fn cb_hex_of(data []u8) string {
	digits := '0123456789abcdef'
	mut out := []u8{cap: data.len * 2}
	for b in data {
		out << digits[int(b >> 4)]
		out << digits[int(b & 0xf)]
	}
	return out.bytestr()
}

fn cb_square(x0 int, y0 int, x1 int, y1 int) font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [x0, x1, x1, x0]
		ys:       [y0, y0, y1, y1]
		on_curve: [true, true, true, true]
		end_pts:  [3]
	}
}

fn cb_spec() []font.ColrV1Base {
	return [
		font.ColrV1Base{
			base_gid: cb_base_a
			paint:    font.colr_v1_layers([
				font.colr_v1_glyph(cb_layer_c, font.colr_v1_solid(0, 0x4000))
				font.colr_v1_glyph(cb_layer_d, font.colr_v1_solid(1, 0x4000)),
			])
		}
		font.ColrV1Base{
			base_gid: cb_base_b
			paint:    font.colr_v1_layers([
				font.colr_v1_glyph(cb_layer_e, font.colr_v1_solid(0, 0x4000)),
			])
		},
	]
}

fn cb_cpal_spec() [][]font.CpalColor {
	return [
		[font.CpalColor{255, 0, 0, 255}, font.CpalColor{0, 255, 0, 255}],
		[font.CpalColor{0, 0, 255, 255}, font.CpalColor{255, 255, 255, 255}],
	]
}

// cb_colr returns the writer output or fails the calling test.
fn cb_colr() []u8 {
	return font.build_colr_v1(cb_spec()) or { panic('COLR v1 writer refused: ${err}') }
}

fn cb_cpal() []u8 {
	return font.build_cpal_v0(cb_cpal_spec(), 2) or { panic('CPAL writer refused: ${err}') }
}

// cb_font assembles a complete scratch face around the supplied color tables.
// The base glyphs are empty: a COLR base paints its layers, not its outline.
// The three layer outlines are squares of different placement, so a changed
// palette index or paint offset is visible in the rendered pixels.
fn cb_font(colr []u8, cpal []u8) []u8 {
	mut outlines := []font.GlyfOutline{len: cb_glyphs, init: font.GlyfOutline{}}
	outlines[cb_layer_c] = cb_square(0, 0, 400, 400)
	outlines[cb_layer_d] = cb_square(400, 0, 800, 400)
	outlines[cb_layer_e] = cb_square(0, 0, 800, 800)
	mut bodies := [][]u8{cap: cb_glyphs}
	for o in outlines {
		bodies << font.write_simple_glyph(&o) or { panic('simple glyph writer refused: ${err}') }
	}
	glyf, loca, long := font.build_glyf_loca(bodies) or {
		panic('glyf/loca writer refused: ${err}')
	}
	advances := []u16{len: cb_glyphs, init: 700}
	lsbs := []i16{len: cb_glyphs, init: 0}
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', font.build_head(1000, [0, 0, 800, 800]!, long) or { panic(err) }) or { panic(err) }
	b.set('maxp', font.build_maxp(cb_glyphs) or { panic(err) }) or { panic(err) }
	b.set('hhea', font.build_hhea(800, -200, 0, cb_glyphs) or { panic(err) }) or { panic(err) }
	b.set('hmtx', font.build_hmtx(advances, lsbs, cb_glyphs) or { panic(err) }) or { panic(err) }
	b.set('glyf', glyf) or { panic(err) }
	b.set('loca', loca) or { panic(err) }
	b.set('cmap', font.build_cmap4([
		font.CmapMapping{ cp: 0x41, gid: int(cb_base_a) }
		font.CmapMapping{ cp: 0x42, gid: int(cb_base_b) },
	]) or { panic(err) }) or { panic(err) }
	b.set('name', font.build_name_minimal('Color Build V1', 'Regular') or { panic(err) }) or { panic(err) }
	b.set('COLR', colr) or { panic(err) }
	b.set('CPAL', cpal) or { panic(err) }
	return b.build() or { panic('scratch color font would not build: ${err}') }
}

fn cb_load(colr []u8, cpal []u8) &shape.Font {
	raw := cb_font(colr, cpal)
	return shape.load_font_bytes(raw) or { panic('scratch color font would not load: ${err}') }
}

fn cb_table(data []u8, tag string) []u8 {
	sfnt := font.parse_sfnt(data) or { panic('sfnt would not parse: ${err}') }
	return sfnt.table_data(tag)
}

fn cb_fg() raster.Rgba {
	return raster.Rgba{255, 255, 255, 255}
}

// ---- byte pins ------------------------------------------------------------

fn test_cbc_writer_bytes_are_recorded() {
	colr := cb_colr()
	cpal := cb_cpal()
	assert cb_hex_of(colr) == cb_colr_hex, 'COLR bytes moved from the fontTools-recorded pin'
	assert cb_hex_of(cpal) == cb_cpal_hex, 'CPAL bytes moved from the fontTools-recorded pin'
	assert colr.len == 96 && cpal.len == 32, 'recorded lengths are 96 and 32 bytes'
	// Header: version 1, no v0 arrays, BaseGlyphList at 34, LayerList at 62,
	// and no clip/var tables. fontTools decompiles these exact bytes.
	r := font.new_reader(colr)
	assert r.u16_at(0) == 1, 'COLR version moved from 1'
	assert [r.u16_at(2), int(r.u32_at(4)), int(r.u32_at(8)), r.u16_at(12)] == [0, 0, 0, 0], 'v0 arrays must be omitted in a v1-only table'
	assert [int(r.u32_at(14)), int(r.u32_at(18))] == [34, 62], 'v1 list offsets moved'
	assert [int(r.u32_at(22)), int(r.u32_at(26)), int(r.u32_at(30))] == [0, 0, 0], 'clip, varIndexMap and varStore must stay zero'
	// CPAL v0: two palettes of two BGRA records, first record at 16.
	cr := font.new_reader(cpal)
	assert [cr.u16_at(0), cr.u16_at(2), cr.u16_at(4), cr.u16_at(6), int(cr.u32_at(8))] == [
		0,
		2,
		2,
		4,
		16,
	], 'CPAL header moved'
	assert [int(cr.u16_at(12)), int(cr.u16_at(14))] == [0, 2], 'palette windows moved'
}

fn test_cbc_fonttools_paint_tree() {
	// The V reader's node tree is the same tree fontTools decompiles in
	// tools/colorref.py: base 5 is PaintColrLayers(1) over two
	// PaintGlyph(10)->PaintSolid(2), base 7's single layer is collapsed to a
	// PaintGlyph(10)->PaintSolid(2) exactly as LayerListBuilder does.
	colr := font.parse_colr(cb_colr()) or { panic('built COLR must parse: ${err}') }
	assert colr.version == 1 && colr.has_v1, 'the built table is COLR v1'
	assert colr.v1_nodes.len == 6, 'six parsed paint nodes, got ${colr.v1_nodes.len}'
	assert colr.v1_layers.len == 2, 'two shared layer paints'
	a := colr.v1_paints[cb_base_a]
	b := colr.v1_paints[cb_base_b]
	assert colr.v1_nodes[a].format == 1, 'base 5 is PaintColrLayers format 1'
	assert colr.v1_nodes[a].num_layers == 2 && colr.v1_nodes[a].first_layer_index == 0, 'base 5 paints both layers from index 0'
	assert colr.v1_layers.len > 0, 'the layer list is not empty'
	for i, node_idx in colr.v1_layers {
		layer := colr.v1_nodes[node_idx]
		assert layer.format == 10, 'layer ${i} is PaintGlyph format 10'
		solid := colr.v1_nodes[layer.children[0]]
		assert solid.format == 2, 'layer ${i} child is PaintSolid format 2'
		assert solid.palette_index == u16(i), 'layer ${i} palette index moved'
		assert solid.alpha == i16(0x4000), 'layer ${i} alpha is 1.0'
	}
	assert [colr.v1_nodes[colr.v1_layers[0]].glyph_id, colr.v1_nodes[colr.v1_layers[1]].glyph_id] == [
		u16(10),
		u16(11),
	], 'layer outline glyphs moved'
	assert colr.v1_nodes[b].format == 10 && colr.v1_nodes[b].glyph_id == cb_layer_e, 'base 7 collapsed to PaintGlyph 12'
	assert colr.v1_nodes[colr.v1_nodes[b].children[0]].palette_index == 0, 'base 7 uses palette entry 0'
	cpal := font.parse_cpal(cb_cpal()) or { panic('built CPAL must parse: ${err}') }
	assert cpal.num_palettes() == 2 && cpal.num_entries() == 2, 'two palettes of two entries'
	red := cpal.color(0, 0) or { panic('palette 0 entry 0 must exist') }
	green := cpal.color(0, 1) or { panic('palette 0 entry 1 must exist') }
	blue := cpal.color(1, 0) or { panic('palette 1 entry 0 must exist') }
	assert [red.r, red.g, red.b, red.a] == [u8(255), 0, 0, 255], 'entry 0 is opaque red'
	assert [green.r, green.g, green.b, green.a] == [u8(0), 255, 0, 255], 'entry 1 is opaque green'
	assert [blue.r, blue.g, blue.b, blue.a] == [u8(0), 0, 255, 255], 'palette 1 entry 0 is blue, not red'
}

fn test_cbc_paint_colr_glyph_format_11() {
	ref := [
		font.ColrV1Base{
			base_gid: cb_base_a
			paint:    font.colr_v1_layers([
				font.colr_v1_glyph(cb_layer_c, font.colr_v1_solid(0, 0x4000))
				font.colr_v1_glyph(cb_layer_d, font.colr_v1_solid(1, 0x4000)),
			])
		}
		font.ColrV1Base{ base_gid: cb_base_b, paint: font.colr_v1_colr_glyph(cb_base_a) },
	]
	bytes := font.build_colr_v1(ref) or { panic('PaintColrGlyph writer refused: ${err}') }
	assert cb_hex_of(bytes) == cb_colr_glyph_hex, 'PaintColrGlyph bytes moved from the recorded pin'
	colr := font.parse_colr(bytes) or { panic('PaintColrGlyph table must parse: ${err}') }
	idx := colr.v1_paints[cb_base_b]
	assert colr.v1_nodes[idx].format == 11 && colr.v1_nodes[idx].glyph_id == cb_base_a, 'base 7 is PaintColrGlyph 5'
	f := cb_load(bytes, cb_cpal())
	via_ref := f.face.render_colr_v1(cb_base_b, 8.0, 0, 0, 0, cb_fg()) or {
		panic('PaintColrGlyph must render: ${err}')
	}
	direct := f.face.render_colr_v1(cb_base_a, 8.0, 0, 0, 0, cb_fg()) or {
		panic('the referenced base must render: ${err}')
	}
	assert via_ref.pixels == direct.pixels, 'PaintColrGlyph did not paint the referenced base'
	assert cb_hex_of(via_ref.pixels) == cb_pixels5_hex, 'PaintColrGlyph pixels moved from the twin pin'
}

// ---- rendering ------------------------------------------------------------

fn test_cbc_render_matches_python_source_over_twin() {
	f := cb_load(cb_colr(), cb_cpal())
	assert f.face.has_color(), 'the scratch face reports color'
	for case in [
		CbCase{ gid: 5, hex: cb_pixels5_hex, w: 7, h: 4, top: 4 }
		CbCase{ gid: 7, hex: cb_pixels7_hex, w: 7, h: 7, top: 7 },
	] {
		bm := f.face.render_color(case.gid, 8.0, 0, 0, 0, cb_fg())
		assert bm.width == case.w && bm.height == case.h, 'gid ${case.gid} box moved'
		assert bm.left == 0 && bm.top == case.top, 'gid ${case.gid} placement moved'
		assert cb_hex_of(bm.pixels) == case.hex, 'gid ${case.gid} RGBA differs from the recorded Python twin'
		direct := f.face.render_colr_v1(case.gid, 8.0, 0, 0, 0, cb_fg()) or {
			panic('the v1 path must render gid ${case.gid}: ${err}')
		}
		assert direct.pixels == bm.pixels, 'render_color did not take the v1 path'
		box := f.face.color_box(case.gid, 8.0)
		assert box.width == bm.width && box.height == bm.height && box.left == bm.left && box.top == bm.top, 'color_box disagrees with the v1 render'
	}
	// Palette selection is live: palette 1 makes the first layer blue.
	alt := f.face.render_color(cb_base_a, 8.0, 0, 0, 1, cb_fg())
	assert alt.pixel(0, 0) == raster.Rgba{0, 0, 255, 51}, 'palette 1 did not recolor the first layer'
}

fn test_cbc_textfont_symmetry() {
	raw := cb_font(cb_colr(), cb_cpal())
	text := font.textfont_dump(raw) or { panic('scratch color font would not dump: ${err}') }
	rebuilt := font.textfont_load(text) or { panic('scratch color font would not load: ${err}') }
	assert rebuilt == raw, 'COLR v1 scratch font is not textfont byte-symmetric'
	assert cb_table(rebuilt, 'COLR') == cb_colr(), 'COLR bytes changed over the text round-trip'
	assert cb_table(rebuilt, 'CPAL') == cb_cpal(), 'CPAL bytes changed over the text round-trip'
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= rebuilt.len {
		sum += (u64(rebuilt[i]) << 24) | (u64(rebuilt[i + 1]) << 16) | (u64(rebuilt[i + 2]) << 8) | u64(rebuilt[i + 3])
		i += 4
	}
	assert sum & 0xffffffff == u64(0xB1B0AFBA), 'rebuilt scratch font fails the checksum'
}

// ---- refusals -------------------------------------------------------------

fn test_cbc_refusals_name_their_reason() {
	// Unsupported paint format: the writer only builds 1/2/10/11 and the
	// reader refuses anything else with its number.
	mut bad_format := cb_colr()
	bad_format[50] = 99
	if _ := font.parse_colr(bad_format) {
		assert false, 'paint format 99 parsed without error'
	} else {
		assert err.msg().contains('format 99'), 'the refusal names the format: ${err}'
	}
	// Bad LayerList offset: a layer paint outside the table.
	mut bad_offset := cb_colr()
	for i in 66 .. 70 {
		bad_offset[i] = 0xff
	}
	if _ := font.parse_colr(bad_offset) {
		assert false, 'a layer paint past the table parsed'
	} else {
		assert err.msg().contains('COLR v1'), 'the refusal names COLR v1: ${err}'
	}
	// Out-of-range palette index: the table has only two entries.
	bad_spec := [
		font.ColrV1Base{
			base_gid: cb_base_a
			paint:    font.colr_v1_layers([
				font.colr_v1_glyph(cb_layer_c, font.colr_v1_solid(2, 0x4000))
				font.colr_v1_glyph(cb_layer_d, font.colr_v1_solid(1, 0x4000)),
			])
		},
	]
	bad_bytes := font.build_colr_v1(bad_spec) or { panic('the bad spec must still build: ${err}') }
	f := cb_load(bad_bytes, cb_cpal())
	if _ := f.face.render_colr_v1(cb_base_a, 8.0, 0, 0, 0, cb_fg()) {
		assert false, 'palette index 2 painted with a two-entry palette'
	} else {
		assert err.msg().contains('palette index 2'), 'the refusal names the index: ${err}'
	}
	// A foreground marker has no palette entry, but is a valid paint: it
	// takes the caller's foreground instead of refusing.
	fg_spec := [
		font.ColrV1Base{
			base_gid: cb_base_a
			paint:    font.colr_v1_layers([
				font.colr_v1_glyph(cb_layer_c, font.colr_v1_solid(0xffff, 0x4000))
				font.colr_v1_glyph(cb_layer_d, font.colr_v1_solid(1, 0x4000)),
			])
		},
	]
	fg_bytes := font.build_colr_v1(fg_spec) or { panic('foreground spec refused: ${err}') }
	fg_font := cb_load(fg_bytes, cb_cpal())
	fgbm := fg_font.face.render_colr_v1(cb_base_a, 8.0, 0, 0, 0, raster.Rgba{7, 11, 13, 255}) or {
		panic('foreground paint must render: ${err}')
	}
	assert fgbm.pixel(0, 0) == raster.Rgba{7, 11, 13, 51}, 'the foreground color did not reach the paint'
}

// ---- break-fix ------------------------------------------------------------

fn test_cbc_break_fix_each_piece_is_live() {
	baseline := cb_colr()
	base_pixels := cb_hex_of(cb_load(baseline, cb_cpal()).face.render_color(cb_base_a, 8.0, 0, 0, 0, cb_fg()).pixels)
	assert base_pixels == cb_pixels5_hex, 'the baseline itself moved'

	// Palette index +1: the first solid's index at byte 87 goes 0 -> 256.
	mut index_broken := baseline.clone()
	index_broken[87] += 1
	index_font := cb_load(index_broken, cb_cpal())
	if _ := index_font.face.render_colr_v1(cb_base_a, 8.0, 0, 0, 0, cb_fg()) {
		assert false, 'a changed palette index still painted'
	} else {
		assert err.msg().contains('palette index 256'), 'the changed index must be the reason: ${err}'
	}

	// Alpha 0x4000 -> 0x2000 halves every layer's coverage alpha.
	mut alpha_broken := baseline.clone()
	alpha_broken[89] = 0x20
	alpha_broken[90] = 0x00
	alpha_font := cb_load(alpha_broken, cb_cpal())
	alpha_bm := alpha_font.face.render_color(cb_base_a, 8.0, 0, 0, 0, cb_fg())
	assert cb_hex_of(alpha_bm.pixels) != base_pixels, 'halving alpha changed no pixels'
	assert alpha_bm.alpha_sum() < cb_load(baseline, cb_cpal()).face.render_color(cb_base_a, 8.0, 0, 0, 0, cb_fg()).alpha_sum(), 'halving alpha did not lower the alpha sum'

	// Wrong BaseGlyphList paint offset: base 5's offset 16 becomes 17, so
	// its paint starts at the second byte of PaintColrLayers and reads a
	// different format. Parsing must not silently answer the old tree.
	mut offset_broken := baseline.clone()
	offset_broken[43] += 1
	other := font.parse_colr(offset_broken) or { panic('the shifted offset must still parse: ${err}') }
	assert cb_hex_of(baseline) != cb_hex_of(offset_broken), 'the offset edit was a no-op'
	assert other.v1_nodes[other.v1_paints[cb_base_a]].format != 1, 'the shifted offset still read PaintColrLayers'
	other_font := cb_load(offset_broken, cb_cpal())
	assert cb_hex_of(other_font.face.render_color(cb_base_a, 8.0, 0, 0, 0, cb_fg()).pixels) != base_pixels, 'a wrong paint offset changed no pixels'

	// Omitting the v0 arrays is load-bearing: claiming two base records
	// with no array bytes makes the table unparseable.
	mut v0_broken := baseline.clone()
	v0_broken[2] = 2
	if _ := font.parse_colr(v0_broken) {
		assert false, 'a v1 table claiming absent v0 arrays parsed'
	} else {
		assert err.msg().contains('COLR'), 'the refusal names COLR: ${err}'
	}
}
