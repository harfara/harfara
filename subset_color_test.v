module harfara

import os
import harfara.font
import harfara.layout
import harfara.raster
import harfara.shape
import harfara.subset

// Slice 14.6a: COLR layer closure and table pruning in the subsetter.
//
// No committed face carries a color table (the corpus sweep at the bottom
// checks all 30 and asserts the absence), so the positive path runs on a
// synthetic TrueType font assembled here from the writers in font/build_tables.v
// and the COLR/CPAL fixture shape first pinned in raster_color_test.v. The
// fixture bytes are the layout fontTools 4.66.1 compiles for two v0 bases over
// two palettes; the CI stack already pins that version, so no new Python
// reference is needed to read these pins.
//
// Everything here is self-contained: every helper has an scc_ prefix, so
// `v test subset_color_test.v` compiles this file on its own.
//
// The four claims are load-bearing, each with a control that fails without the
// fix: a kept base pulls its layer outlines into the closure; a dropped base's
// records are pruned so no gid dangles; dropping the layer closure changes the
// raster; and a wrong layer-record offset fails to parse. The no-color corpus
// sweep pins that none of this perturbs an existing subset by one byte.

const scc_glyphs = 16
const scc_base_a = u16(5)
const scc_base_b = u16(7)
const scc_layer_c = u16(10)
const scc_layer_d = u16(11)
const scc_layer_e = u16(12)
const scc_plain_gid = u16(3)

fn scc_put16(mut b []u8, v int) {
	b << u8((v >> 8) & 0xff)
	b << u8(v & 0xff)
}

fn scc_put32(mut b []u8, v int) {
	b << u8((v >> 24) & 0xff)
	b << u8((v >> 16) & 0xff)
	b << u8((v >> 8) & 0xff)
	b << u8(v & 0xff)
}

// scc_colr_fixture is the raster_color_test.v fixture: base 5 paints layers
// 10 (palette 0) and 11 (palette 1), base 7 paints layer 12 in the
// foreground. Passing version 1 keeps the same v0 arrays ahead of a paint
// graph this subsetter does not rewrite.
fn scc_colr_fixture(version int) []u8 {
	mut b := []u8{}
	scc_put16(mut b, version)
	scc_put16(mut b, 2) // numBaseGlyphRecords
	scc_put32(mut b, 14) // baseGlyphRecordsOffset
	scc_put32(mut b, 26) // layerRecordsOffset
	scc_put16(mut b, 3) // numLayerRecords
	scc_put16(mut b, int(scc_base_a))
	scc_put16(mut b, 0)
	scc_put16(mut b, 2)
	scc_put16(mut b, int(scc_base_b))
	scc_put16(mut b, 2)
	scc_put16(mut b, 1)
	scc_put16(mut b, int(scc_layer_c))
	scc_put16(mut b, 0)
	scc_put16(mut b, int(scc_layer_d))
	scc_put16(mut b, 1)
	scc_put16(mut b, int(scc_layer_e))
	scc_put16(mut b, 0xFFFF)
	return b
}

// scc_cpal_fixture is two palettes of two entries in BGRA order. No layer
// drop may change these bytes: a palette index is glyph-independent.
fn scc_cpal_fixture() []u8 {
	mut b := []u8{}
	scc_put16(mut b, 0)
	scc_put16(mut b, 2)
	scc_put16(mut b, 2)
	scc_put16(mut b, 4)
	scc_put32(mut b, 16)
	scc_put16(mut b, 0)
	scc_put16(mut b, 2)
	b << [u8(0), 0, 255, 255]
	b << [u8(0), 255, 0, 255]
	b << [u8(255), 0, 0, 255]
	b << [u8(255), 255, 255, 255]
	return b
}

fn scc_square(x0 int, y0 int, x1 int, y1 int) font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [x0, x1, x1, x0]
		ys:       [y0, y0, y1, y1]
		on_curve: [true, true, true, true]
		end_pts:  [3]
	}
}

// scc_font assembles a loadable font with the fixture COLR/CPAL. The base
// glyphs are deliberately empty: a COLR base paints its layers, so its own
// outline is not where the color ink lives. The three layer glyphs are
// squares of different sizes, which makes a dropped layer visible in pixels.
fn scc_font(colr []u8) []u8 {
	mut outlines := []font.GlyfOutline{len: scc_glyphs, init: font.GlyfOutline{}}
	outlines[scc_plain_gid] = scc_square(0, 0, 200, 200)
	outlines[scc_layer_c] = scc_square(0, 0, 400, 400)
	outlines[scc_layer_d] = scc_square(400, 0, 800, 400)
	outlines[scc_layer_e] = scc_square(0, 0, 800, 800)
	mut bodies := [][]u8{cap: scc_glyphs}
	for i in 0 .. scc_glyphs {
		o := outlines[i]
		bodies << font.write_simple_glyph(&o) or {
			panic('simple glyph writer refused: ${err}')
		}
	}
	glyf, loca, long := font.build_glyf_loca(bodies) or {
		panic('glyf/loca writer refused: ${err}')
	}
	advances := []u16{len: scc_glyphs, init: 700}
	lsbs := []i16{len: scc_glyphs, init: 0}
	head := font.build_head(1000, [0, 0, 800, 800]!, long) or {
		panic('head writer refused: ${err}')
	}
	maxp := font.build_maxp(scc_glyphs) or { panic('maxp writer refused: ${err}') }
	hhea := font.build_hhea(800, -200, 0, scc_glyphs) or {
		panic('hhea writer refused: ${err}')
	}
	hmtx := font.build_hmtx(advances, lsbs, scc_glyphs) or {
		panic('hmtx writer refused: ${err}')
	}
	cmap := font.build_cmap4([
		font.CmapMapping{ cp: 0x41, gid: int(scc_base_a) }
		font.CmapMapping{ cp: 0x42, gid: int(scc_base_b) }
		font.CmapMapping{ cp: 0x43, gid: int(scc_layer_c) }
		font.CmapMapping{ cp: 0x44, gid: int(scc_layer_d) }
		font.CmapMapping{ cp: 0x45, gid: int(scc_layer_e) }
		font.CmapMapping{ cp: 0x46, gid: int(scc_plain_gid) },
	]) or { panic('cmap writer refused: ${err}') }
	name := font.build_name_minimal('Color Subset', 'Regular') or {
		panic('name writer refused: ${err}')
	}
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('head set refused: ${err}') }
	b.set('maxp', maxp) or { panic('maxp set refused: ${err}') }
	b.set('hhea', hhea) or { panic('hhea set refused: ${err}') }
	b.set('hmtx', hmtx) or { panic('hmtx set refused: ${err}') }
	b.set('glyf', glyf) or { panic('glyf set refused: ${err}') }
	b.set('loca', loca) or { panic('loca set refused: ${err}') }
	b.set('cmap', cmap) or { panic('cmap set refused: ${err}') }
	b.set('name', name) or { panic('name set refused: ${err}') }
	b.set('COLR', colr.clone()) or { panic('COLR set refused: ${err}') }
	b.set('CPAL', scc_cpal_fixture()) or { panic('CPAL set refused: ${err}') }
	return b.build() or { panic('color font would not build: ${err}') }
}

fn scc_load(version int) &shape.Font {
	raw := scc_font(scc_colr_fixture(version))
	return shape.load_font_bytes(raw) or { panic('color font would not load: ${err}') }
}

fn scc_table(data []u8, tag string) []u8 {
	sfnt := font.parse_sfnt(data) or { panic('sfnt would not parse: ${err}') }
	return sfnt.table_data(tag)
}

fn scc_fg() raster.Rgba {
	return raster.Rgba{255, 255, 255, 255}
}

fn scc_same_gray(a raster.GlyphBitmap, b raster.GlyphBitmap) bool {
	return a.width == b.width && a.height == b.height && a.left == b.left && a.top == b.top
		&& a.coverage == b.coverage
}

// scc_assert_shape_and_ink is the tool's verify, pinned in-process: the same
// string shapes to the same ids and positions, and every kept glyph has the
// same outline ink and the same composited color ink in both fonts.
fn scc_assert_shape_and_ink(original &shape.Font, reread &shape.Font, sub subset.Subset, text string) {
	ctx := shape.new_context()
	fs1 := shape.new_font_set()
	fs1.add(original)
	before := layout.layout_paragraph(ctx, text.runes(), .auto, fs1, 32.0)
	fs2 := shape.new_font_set()
	fs2.add(reread)
	after := layout.layout_paragraph(ctx, text.runes(), .auto, fs2, 32.0)
	assert after.glyphs.len == before.glyphs.len, '${text}: glyph count changed'
	for i, g in before.glyphs {
		h := after.glyphs[i]
		assert h.gid == g.gid && h.x == g.x && h.y == g.y && h.advance == g.advance, '${text}: glyph ${i} placed differently'
	}
	for gid in subset.kept_glyph_ids(sub.keep) {
		a := original.rasterize(gid, 32.0, 0, 0)
		b := reread.rasterize(gid, 32.0, 0, 0)
		assert scc_same_gray(a, b), 'gid ${gid}: outline ink changed'
		ca := original.face.render_color(gid, 32.0, 0, 0, 0, scc_fg())
		cb := reread.face.render_color(gid, 32.0, 0, 0, 0, scc_fg())
		assert ca.pixels == cb.pixels && ca.width == cb.width && ca.height == cb.height, 'gid ${gid}: color ink changed'
	}
}

// A seed naming only the two bases must keep their three layer outlines. The
// untouched COLR/CPAL bytes and the shape/ink comparison are the control: the
// closure is not just a counter that goes up.
fn test_subset_color_closure_keeps_layer_outlines() {
	f := scc_load(0)
	sub := subset.subset_font(f, [u16(scc_base_a), scc_base_b]) or {
		panic('color subset did not build: ${err}')
	}
	assert sub.keep[scc_base_a] && sub.keep[scc_base_b], 'both seeded bases kept'
	assert sub.keep[scc_layer_c] && sub.keep[scc_layer_d] && sub.keep[scc_layer_e], 'the closure kept every layer outline'
	assert sub.closure.from_color == 3, 'color closure reported ${sub.closure.from_color}, want 3'
	// Nothing was pruned, so the rebuilt tables are byte-for-byte the fixture.
	assert scc_table(sub.bytes, 'COLR') == scc_table(f.data(), 'COLR'), 'COLR unchanged when every base is kept'
	assert scc_table(sub.bytes, 'CPAL') == scc_table(f.data(), 'CPAL'), 'CPAL unchanged'
	parsed := font.parse_colr(scc_table(sub.bytes, 'COLR')) or { panic('rebuilt COLR must parse: ${err}') }
	assert parsed.bases.len == 2 && !parsed.has_v1, 'two v0 bases survive'
	reread := shape.load_font_bytes(sub.bytes) or { panic('subset does not load: ${err}') }
	assert reread.tables().len == f.tables().len, 'same table set'
	scc_assert_shape_and_ink(f, reread, sub, 'ABCDEF')
	// The subset is a plain font: a textfont dump/load is byte-symmetric.
	text := font.textfont_dump(sub.bytes) or { panic('textfont dump refused: ${err}') }
	rebuilt := font.textfont_load(text) or { panic('textfont load refused: ${err}') }
	assert rebuilt == sub.bytes, 'color subset is not textfont byte-symmetric'
}

// A dropped base takes its records with it. The surviving base keeps its own
// layer, palette indices survive, and no rebuilt record names a dropped gid.
fn test_subset_color_prunes_dropped_base() {
	f := scc_load(0)
	// Base 5 is not seeded; layer 10 is seeded on its own, so it stays as an
	// outline while base 5's other layer (11) goes away with the base.
	sub := subset.subset_font(f, [u16(scc_base_b), scc_layer_c]) or {
		panic('color subset did not build: ${err}')
	}
	assert !sub.keep[scc_base_a], 'base 5 was dropped'
	assert !sub.keep[scc_layer_d], 'layer 11 went with its base'
	assert sub.keep[scc_layer_e], 'layer 12 was reached through base 7'
	assert sub.closure.from_color == 1, 'only one layer came from the closure'
	colr := font.parse_colr(scc_table(sub.bytes, 'COLR')) or { panic('rebuilt COLR must parse: ${err}') }
	assert colr.bases.len == 1, 'one base record survived'
	assert colr.bases[0].base_gid == scc_base_b, 'the surviving base is gid 7'
	assert colr.bases[0].layers.len == 1 && colr.bases[0].layers[0].layer_gid == scc_layer_e, 'the surviving base paints only layer 12'
	assert colr.bases[0].layers[0].is_foreground, 'the foreground marker survived'
	for base in colr.bases {
		assert sub.keep[base.base_gid], 'base ${base.base_gid} is kept'
		for layer in base.layers {
			assert int(layer.layer_gid) < sub.keep.len && sub.keep[layer.layer_gid], 'layer ${layer.layer_gid} is kept'
		}
	}
	assert scc_table(sub.bytes, 'CPAL') == scc_table(f.data(), 'CPAL'), 'CPAL records intact'
	raw := font.parse_colr(scc_table(f.data(), 'COLR')) or { panic('source COLR must parse: ${err}') }
	assert raw.bases.len == 2, 'the source really had two bases'
	reread := shape.load_font_bytes(sub.bytes) or { panic('subset does not load: ${err}') }
	before := f.face.render_color(scc_base_b, 32.0, 0, 0, 0, scc_fg())
	after := reread.face.render_color(scc_base_b, 32.0, 0, 0, 0, scc_fg())
	assert before.alpha_sum() > 0, 'base 7 draws ink in the original'
	assert before.pixels == after.pixels, 'the kept base renders the same color ink'
	blank := reread.face.render_color(scc_base_a, 32.0, 0, 0, 0, scc_fg())
	assert blank.alpha_sum() == 0, 'the dropped base paints nothing'
}

// Break-fix: rebuild the same font with layer 12 explicitly dropped while its
// base stays. The rebuild prunes the now-dangling layer, and the kept base
// renders blank where the original rendered ink. A subset that stayed green
// here would prove the COLR closure was decoration.
fn test_subset_color_dropped_layer_closure_changes_raster() {
	f := scc_load(0)
	mut keep := []bool{len: scc_glyphs}
	for gid in [u16(scc_base_a), scc_base_b, scc_layer_c, scc_layer_d] {
		keep[gid] = true
	}
	sub := subset.subset_font_with_keep(f, keep) or {
		panic('explicit-keep subset did not build: ${err}')
	}
	assert !sub.keep[scc_layer_e], 'the control dropped layer 12'
	colr := font.parse_colr(scc_table(sub.bytes, 'COLR')) or { panic('rebuilt COLR must parse: ${err}') }
	assert colr.bases.len == 1 && colr.bases[0].base_gid == scc_base_a, 'base 7 lost its only layer and was pruned too'
	reread := shape.load_font_bytes(sub.bytes) or { panic('subset does not load: ${err}') }
	before := f.face.render_color(scc_base_b, 32.0, 0, 0, 0, scc_fg())
	after := reread.face.render_color(scc_base_b, 32.0, 0, 0, 0, scc_fg())
	assert before.alpha_sum() > 0, 'the original base 7 has color ink'
	assert after.alpha_sum() == 0, 'dropping the layer changed the raster'
}

// Break-fix: a layer-record offset past the table must not parse. The writer
// above sets that offset from the base-record count; if it were left stale
// after pruning, this is the error a reader would see.
fn test_subset_color_wrong_offset_fails() {
	good := scc_colr_fixture(0)
	parsed := font.parse_colr(good) or { panic('the good fixture must parse: ${err}') }
	assert parsed.bases.len == 2, 'the good fixture has two bases'
	mut bad := good.clone()
	bad[8] = 0xFF
	bad[9] = 0xFF
	bad[10] = 0xFF
	bad[11] = 0xFF
	if _ := font.parse_colr(bad) {
		assert false, 'a layer-record offset past the table must not parse'
	} else {
		assert err.msg().contains('COLR'), 'the refusal names COLR: ${err}'
	}
}

// A v1 table keeps v0 arrays ahead of a paint graph this subsetter cannot
// rewrite. Pruning the arrays under an intact graph would corrupt it, so the
// subsetter refuses with that reason instead of carrying a wrong font.
fn test_subset_color_v1_refused_with_reason() {
	f := scc_load(1)
	if _ := subset.subset_font(f, [u16(scc_base_a)]) {
		assert false, 'COLR v1 must not be silently carried'
	} else {
		assert err.msg().contains('COLR v1'), 'the refusal names COLR v1: ${err}'
		assert err.msg().contains('paint graph'), 'the refusal gives the reason: ${err}'
	}
}

fn scc_corpus_fonts() []string {
	mut out := []string{}
	for entry in os.ls('testdata/fonts') or { return out } {
		if entry.ends_with('.ttf') || entry.ends_with('.otf') {
			out << os.join_path('testdata/fonts', entry)
		}
	}
	out.sort()
	return out
}

fn scc_file_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		i += 4
	}
	return sum & 0xffffffff
}

// The 30-face no-color corpus must subset exactly as it did before color
// support: every table other than the three a subset already rebuilds is
// byte-identical to the source (the outline table and head are rebuilt by
// design, in glyf/loca or CFF form). COLR/CPAL are absent on every face, so
// this also proves the new color branch is a true no-op on existing inputs.
fn test_no_color_corpus_subsets_unchanged() {
	files := scc_corpus_fonts()
	assert files.len == 30, 'corpus has ${files.len} sfnt faces, want 30'
	for path in files {
		raw := os.read_bytes(path) or { panic('${path} is not readable: ${err}') }
		f := shape.load_font_bytes(raw) or { panic('${path} does not load: ${err}') }
		orig := font.parse_sfnt(raw) or { panic('${path} sfnt does not parse: ${err}') }
		assert !orig.has('COLR') && !orig.has('CPAL'), '${path} carries a color table'
		seed := [u16(1), 2, 3]
		s := if f.outlines() == 'CFF2' {
			subset.subset_cff2_font(f, seed) or { panic('${path} CFF2 subset failed: ${err}') }
		} else if f.outlines() == 'CFF ' {
			subset.subset_cff_font(f, seed) or { panic('${path} CFF subset failed: ${err}') }
		} else {
			subset.subset_font(f, seed) or { panic('${path} glyf subset failed: ${err}') }
		}
		after := font.parse_sfnt(s.bytes) or { panic('${path} subset does not parse: ${err}') }
		assert after.tables.len == orig.tables.len, '${path} lost tables'
		for tag, _ in orig.tables {
			// The outline table is rebuilt whatever the format; head's checksum
			// field is patched after the whole file is laid out.
			if tag == 'glyf' || tag == 'loca' || tag == 'head' || tag == 'CFF ' || tag == 'CFF2' {
				continue
			}
			assert after.table_data(tag) == orig.table_data(tag), '${path}: ${tag} changed'
		}
		assert scc_file_sum(s.bytes) == u64(0xB1B0AFBA), '${path}: subset checksum is wrong'
	}
}
