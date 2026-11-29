module harfara

import harfara.font
import harfara.raster
import harfara.shape
import os

// Nanoemoji equivalence for the pinned COLR v1 subset.
//
// The fixtures in testdata/nanoemoji-fixtures were generated with nanoemoji
// 0.16.0 (fontTools 4.69.1, picosvg 0.23.0, resvg 0.44.0) from the two SVGs
// in that directory. tools/nanoemoji_ref.py regenerates them when nanoemoji is
// installed, decompiles their tables with fontTools when it is not, and
// records the resvg reference metrics below in pin.json. This file pins the
// HarfAra side with no Python at test time.
//
// Proven: byte parity for one.ttf (single PaintGlyph) and for both CPAL
// tables; decompiled-tree parity for overlap.ttf (two PaintGlyph layers);
// pixel metrics identical to nanoemoji's COLR-to-SVG + resvg render at 80px.
// Not proven: format 14 PaintTranslate from nanoemoji's default shape reuse
// (refused here with its number), Skia colr_test, gradients/variations, and
// bitmap/SVG color formats. The 8px renders are pinned to HarfAra's own
// bytes: resvg antialiases differently at that size.

const nm_dir = 'testdata/nanoemoji-fixtures'

const nm_one_colr_hex = '000100000000000000000000000000000022000000000000003700000000000000000000000100020000000a0a0000060003020000400001000000010002000200000c010064006403200258'

const nm_one_cpal_hex = '00000001000100010000000e00000000ffff'

const nm_overlap_colr_hex = '000100000000000000000000000000000022000000320000005400000000000000000000000100020000000a010200000000000000020000000c000000170a000006000302000140000a0000060004020000400001000000010002000200000c010000ff3803e80320'

const nm_overlap_cpal_hex = '00000002000100020000000e000000ff00ff0000ffff'

const nm_reuse_colr_hex = '000100000000000000000000000000000022000000320000005c00000000000000000000000100020000000a010200000000000000020000000c000000170a000006000302000140000e0000080190fe700a0000060003020000400001000000010002000200000c010000ff3803e80320'

const nm_reuse_cpal_hex = '00000002000100020000000e000000ff00ff0000ffff'

const nm_overlap_writer_colr_hex = '000100000000000000000000000000000022000000320000005400000000000000000000000100020000000a010200000000000000020000000c000000120a00000c00030a00000b00040200014000020000400001000000010002000200000c010000ff3803e80320'

const nm_one_pixels8_hex = 'ff000029ff0000ccff0000ccff0000ccff0000ccff0000ccff000052ff000033ff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff000033ff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff000033ff0000ffff0000ffff0000ffff0000ffff0000ffff000066ff00000aff000033ff000033ff000033ff000033ff000033ff000014'

const nm_translate_refusal = 'COLR v1: paint format 14 is not supported, want 1, 2, 10 or 11'

const nm_extended_translate_refusal = 'COLR paint: paint format 14 is not supported'

struct NmMetrics {
mut:
	w         int
	h         int
	left      int
	top       int
	alpha_sum int
	opaque    int
	checksum  int
}

fn nm_hex(data []u8) string {
	digits := '0123456789abcdef'
	mut out := []u8{cap: data.len * 2}
	for b in data {
		out << digits[int(b >> 4)]
		out << digits[int(b & 0xf)]
	}
	return out.bytestr()
}

fn nm_read(name string) []u8 {
	path := '${nm_dir}/${name}'
	raw := os.read_file(path) or { panic('nanoemoji fixture ${path} is missing: ${err}') }
	return raw.bytes()
}

fn nm_tables(name string) ([]u8, []u8) {
	sfnt := font.parse_sfnt(nm_read(name)) or { panic('${name}: ${err}') }
	return sfnt.table_data('COLR'), sfnt.table_data('CPAL')
}

fn nm_face(name string) &shape.Font {
	return shape.load_font_bytes(nm_read(name)) or { panic('${name}: ${err}') }
}

fn nm_metrics(bm raster.ColorBitmap) NmMetrics {
	mut m := NmMetrics{
		w:    bm.width
		h:    bm.height
		left: bm.left
		top:  bm.top
	}
	mut i := 3
	for i < bm.pixels.len {
		m.alpha_sum += int(bm.pixels[i])
		if bm.pixels[i] == 255 {
			m.opaque++
		}
		i += 4
	}
	for b in bm.pixels {
		m.checksum += int(b)
	}
	return m
}

// nm_two_layer_tree pins the decompiled paint tree that nanoemoji's two-layer
// font and HarfAra's compact writer share, even though their LayerList paints
// are interleaved differently.
fn nm_two_layer_tree(data []u8, label string) {
	colr := font.parse_colr(data) or { panic('${label}: ${err}') }
	assert colr.version == 1 && colr.has_v1, '${label}: not COLR v1'
	assert colr.v1_layers.len == 2, '${label}: expected two layers, got ${colr.v1_layers.len}'
	idx := colr.v1_paints[u16(2)] or { panic('${label}: base 2 has no paint') }
	base := colr.v1_nodes[idx]
	assert base.format == 1 && base.num_layers == 2 && base.first_layer_index == 0, '${label}: base 2 is not PaintColrLayers over both layers'
	mut gids := []u16{}
	mut palettes := []u16{}
	for layer_idx in colr.v1_layers {
		layer := colr.v1_nodes[layer_idx]
		assert layer.format == 10, '${label}: layer is not PaintGlyph'
		gids << layer.glyph_id
		solid := colr.v1_nodes[layer.children[0]]
		assert solid.format == 2 && solid.alpha == i16(0x4000), '${label}: layer child is not opaque PaintSolid'
		palettes << solid.palette_index
	}
	assert gids == [u16(3), u16(4)], '${label}: layer outline gids moved'
	assert palettes == [u16(1), u16(0)], '${label}: layer palette indices moved'
}

fn test_nm_one_byte_parity_with_nanoemoji() {
	colr, cpal := nm_tables('one.ttf')
	assert nm_hex(colr) == nm_one_colr_hex, 'nanoemoji one.ttf COLR bytes moved'
	assert nm_hex(cpal) == nm_one_cpal_hex, 'nanoemoji one.ttf CPAL bytes moved'
	assert colr.len == 76 && cpal.len == 18, 'recorded lengths are 76 and 18 bytes'
	parsed := font.parse_colr(colr) or { panic('one.ttf COLR must parse: ${err}') }
	assert parsed.v1_nodes.len == 2 && parsed.v1_layers.len == 0, 'one.ttf must collapse to PaintGlyph, not a LayerList'
	idx := parsed.v1_paints[u16(2)] or { panic('one.ttf base 2 has no paint') }
	base := parsed.v1_nodes[idx]
	assert base.format == 10 && base.glyph_id == u16(3), 'one.ttf base is PaintGlyph(3)'
	solid := parsed.v1_nodes[base.children[0]]
	assert solid.format == 2 && solid.palette_index == 0 && solid.alpha == i16(0x4000), 'one.ttf child is PaintSolid(0, 1.0)'
	clip := font.parse_colr_clip(colr) or { panic('one.ttf ClipList must parse: ${err}') }
	box := clip.box_for(2) or { panic('one.ttf base 2 has no clip box') }
	assert [int(box.start_gid), int(box.end_gid), int(box.x_min), int(box.y_min), int(box.x_max),
		int(box.y_max)] == [
		2,
		2,
		100,
		100,
		800,
		600,
	], 'one.ttf clip box moved'
	palette := font.parse_cpal(cpal) or { panic('one.ttf CPAL must parse: ${err}') }
	red := palette.color(0, 0) or { panic('one.ttf palette entry 0 missing') }
	assert [red.r, red.g, red.b, red.a] == [u8(255), 0, 0, 255], 'one.ttf palette entry is opaque red'
	// HarfAra with the same spec writes byte-identical COLR and CPAL.
	bases := [font.CpBase{
		base_gid: 2
		paint:    font.CpPaint{
			kind:     font.CpKind.glyph
			glyph_id: 3
			children: [font.CpPaint{ kind: font.CpKind.solid, palette_index: 0, alpha: 0x4000 }]
		}
	}]
	our := font.build_colr_v1_clip(bases, [font.clip_static(2, 2, 100, 100, 800, 600)], none) or {
		panic('HarfAra clip writer refused: ${err}')
	}
	assert nm_hex(our) == nm_one_colr_hex, 'HarfAra COLR is not byte-identical to nanoemoji one.ttf'
	our_cpal := font.build_cpal_v0([[font.CpalColor{255, 0, 0, 255}]], 1) or {
		panic('HarfAra CPAL writer refused: ${err}')
	}
	assert nm_hex(our_cpal) == nm_one_cpal_hex, 'HarfAra CPAL is not byte-identical to nanoemoji one.ttf'
}

fn test_nm_one_render_matches_nanoemoji_reference() {
	f := nm_face('one.ttf')
	assert f.face.has_color(), 'one.ttf reports no color face'
	fg := raster.Rgba{255, 255, 255, 255}
	small := f.face.render_colr_v1(2, 8.0, 0, 0, 0, fg) or { panic('one.ttf v1 render refused: ${err}') }
	via_color := f.face.render_color(2, 8.0, 0, 0, 0, fg)
	assert via_color.pixels == small.pixels, 'render_color did not take the v1 path'
	m8 := nm_metrics(small)
	assert [m8.w, m8.h, m8.left, m8.top] == [7, 5, 0, 5], 'one.ttf 8px box moved'
	assert nm_hex(small.pixels) == nm_one_pixels8_hex, 'one.ttf 8px RGBA moved from the HarfAra pin'
	assert [m8.alpha_sum, m8.opaque, m8.checksum] == [5712, 15, 14637], 'one.ttf 8px metrics moved'
	// resvg (from nanoemoji's COLR-to-SVG) reported bbox (8,16,64,56),
	// alpha_sum 571200, 2240 opaque pixels and checksum 1142400 at 80px.
	// HarfAra's left is distance left of the pen, so -left == bbox.x.
	big := f.face.render_colr_v1(2, 80.0, 0, 0, 0, fg) or { panic('one.ttf 80px render refused: ${err}') }
	m80 := nm_metrics(big)
	assert [m80.w, m80.h, m80.left, m80.top] == [56, 40, -8, 48], 'one.ttf 80px box moved'
	assert -m80.left == 8, 'HarfAra left does not mirror the reference bbox x'
	assert [m80.alpha_sum, m80.opaque, m80.checksum] == [571200, 2240, 1142400], 'one.ttf 80px pixels differ from the nanoemoji+resvg reference'
}

fn test_nm_overlap_tree_and_writer_parity() {
	colr, cpal := nm_tables('overlap.ttf')
	assert nm_hex(colr) == nm_overlap_colr_hex, 'nanoemoji overlap.ttf COLR bytes moved'
	assert nm_hex(cpal) == nm_overlap_cpal_hex, 'nanoemoji overlap.ttf CPAL bytes moved'
	nm_two_layer_tree(colr, 'nanoemoji overlap.ttf')
	clip := font.parse_colr_clip(colr) or { panic('overlap.ttf ClipList must parse: ${err}') }
	box := clip.box_for(2) or { panic('overlap.ttf base 2 has no clip box') }
	assert [int(box.x_min), int(box.y_min), int(box.x_max), int(box.y_max)] == [0, -200, 1000,
		800], 'overlap.ttf clip box moved'
	// nanoemoji's palette is green at index 0, red at index 1.
	our_cpal := font.build_cpal_v0([[font.CpalColor{0, 255, 0, 255}, font.CpalColor{255, 0, 0, 255}]], 2) or {
		panic('HarfAra CPAL writer refused: ${err}')
	}
	assert nm_hex(our_cpal) == nm_overlap_cpal_hex, 'HarfAra CPAL is not byte-identical to nanoemoji overlap.ttf'
	// The COLR bytes differ only in LayerList paint interleaving, so the pin
	// is the decompiled tree, not a false byte-parity claim.
	spec := [font.ColrV1Base{
		base_gid: 2
		paint:    font.colr_v1_layers([
			font.colr_v1_glyph(3, font.colr_v1_solid(1, 0x4000))
			font.colr_v1_glyph(4, font.colr_v1_solid(0, 0x4000)),
		])
	}]
	base_bytes := font.build_colr_v1(spec) or { panic('HarfAra COLR writer refused: ${err}') }
	our := font.attach_colr_clip(base_bytes, [font.clip_static(2, 2, 0, -200, 1000, 800)]) or {
		panic('HarfAra clip writer refused: ${err}')
	}
	assert nm_hex(our) == nm_overlap_writer_colr_hex, 'HarfAra two-layer COLR bytes moved from the recorded pin'
	assert nm_hex(our) != nm_hex(colr), 'the two writers must not be claimed byte-identical here'
	nm_two_layer_tree(our, 'HarfAra overlap writer')
}

fn test_nm_overlap_render_matches_nanoemoji_reference() {
	f := nm_face('overlap.ttf')
	fg := raster.Rgba{255, 255, 255, 255}
	small := f.face.render_colr_v1(2, 8.0, 0, 0, 0, fg) or { panic('overlap.ttf v1 render refused: ${err}') }
	assert f.face.render_color(2, 8.0, 0, 0, 0, fg).pixels == small.pixels, 'render_color did not take the v1 path'
	m8 := nm_metrics(small)
	assert [m8.w, m8.h, m8.left, m8.top] == [8, 9, 0, 7], 'overlap.ttf 8px box moved'
	assert [m8.alpha_sum, m8.checksum] == [11097, 24867], 'overlap.ttf 8px metrics moved'
	// resvg reported bbox (0,0,80,80), alpha_sum 1109760, 4352 opaque
	// pixels and checksum 2219520 at 80px.
	big := f.face.render_colr_v1(2, 80.0, 0, 0, 0, fg) or { panic('overlap.ttf 80px render refused: ${err}') }
	m80 := nm_metrics(big)
	assert [m80.w, m80.h, m80.left, m80.top] == [80, 80, 0, 64], 'overlap.ttf 80px box moved'
	assert [m80.alpha_sum, m80.opaque, m80.checksum] == [1109760, 4352, 2219520], 'overlap.ttf 80px pixels differ from the nanoemoji+resvg reference'
}

fn test_nm_reuse_translate_refusal_is_named() {
	colr, cpal := nm_tables('reuse.ttf')
	assert nm_hex(colr) == nm_reuse_colr_hex, 'nanoemoji reuse.ttf COLR bytes moved'
	assert nm_hex(cpal) == nm_reuse_cpal_hex, 'nanoemoji reuse.ttf CPAL bytes moved'
	if _ := font.parse_colr(colr) {
		assert false, 'PaintColrLayers with a format-14 layer parsed without error'
	} else {
		assert err.msg().contains(nm_translate_refusal), 'the compact reader must name format 14: ${err}'
	}
	if _ := font.parse_colr_paints(colr) {
		assert false, 'the extended parser accepted PaintTranslate without error'
	} else {
		assert err.msg().contains(nm_extended_translate_refusal), 'the extended parser must name format 14: ${err}'
	}
	f := nm_face('reuse.ttf')
	if _ := f.face.render_colr_v1(2, 8.0, 0, 0, 0, raster.Rgba{255, 255, 255, 255}) {
		assert false, 'a face with a format-14 layer painted silently'
	} else {
		assert err.msg().contains(nm_translate_refusal), 'the renderer must name format 14: ${err}'
	}
}

fn test_nm_break_fix_pins_are_live() {
	mut changed_spec := font.CpBase{
		base_gid: 2
		paint:    font.CpPaint{
			kind:     font.CpKind.glyph
			glyph_id: 3
			children: [font.CpPaint{ kind: font.CpKind.solid, palette_index: 1, alpha: 0x4000 }]
		}
	}
	changed := font.build_colr_v1_clip([changed_spec], [font.clip_static(2, 2, 100, 100, 800, 600)], none) or {
		panic('changed palette spec refused: ${err}')
	}
	assert nm_hex(changed) != nm_one_colr_hex, 'changing the palette index changed no COLR byte'
	parsed := font.parse_colr(changed) or { panic('changed COLR must parse: ${err}') }
	idx := parsed.v1_paints[u16(2)] or { panic('changed base 2 has no paint') }
	assert parsed.v1_nodes[parsed.v1_nodes[idx].children[0]].palette_index == 1, 'the changed palette index did not reach the paint'
	mut colors := [[font.CpalColor{255, 0, 0, 255}]]
	red_cpal := font.build_cpal_v0(colors, 1) or { panic('red CPAL refused: ${err}') }
	colors[0][0] = font.CpalColor{0, 0, 255, 255}
	blue_cpal := font.build_cpal_v0(colors, 1) or { panic('blue CPAL refused: ${err}') }
	assert nm_hex(red_cpal) == nm_one_cpal_hex && nm_hex(blue_cpal) != nm_one_cpal_hex, 'changing the palette color changed no CPAL byte'
	smaller := font.build_colr_v1_clip([font.CpBase{
		base_gid: 2
		paint:    font.CpPaint{
			kind:     font.CpKind.glyph
			glyph_id: 3
			children: [font.CpPaint{ kind: font.CpKind.solid, palette_index: 0, alpha: 0x4000 }]
		}
	}], [font.clip_static(2, 2, 50, 50, 700, 500)], none) or { panic('changed clip refused: ${err}') }
	assert nm_hex(smaller) != nm_one_colr_hex, 'changing the clip box changed no COLR byte'
	clip := font.parse_colr_clip(smaller) or { panic('changed ClipList must parse: ${err}') }
	box := clip.box_for(2) or { panic('changed base 2 has no clip box') }
	assert int(box.x_max) == 700 && int(box.y_max) == 500, 'the changed clip box did not reach the parsed table'
}
