module harfara

import harfara.font
import harfara.raster
import harfara.shape

// Slice 14.7b: COLR v1 gradient, VarColor and transform paints.
//
// Self-contained: every helper has a cp_ prefix, so `v test color_paint_test.v`
// compiles this file alone. The scratch face carries one CPAL palette of two
// opaque entries (red, green) and one square outline at glyph 10; the corpus
// has no color tables, so every pixel pin below comes from this face.
//
// Reference legs (measured, not guessed):
//
//   * fontTools 4.66.1 decompiles all six recorded COLR byte strings to these
//     paint trees (PaintFormat values are the spec's 4/5/6/7/8/9/12, not 10
//     or 11 -- those name PaintGlyph and PaintColrGlyph in 14.7a):
//       0: BaseGlyphPaintRecord(g5) -> PaintGlyph(g10) -> PaintLinearGradient
//          ColorLine(extend=PAD, stops=[(0, red, 1), (1, green, 1)]),
//          p0=(0,0), p1=(800,0), p2=(0,400).
//       1: ... -> PaintRadialGradient, c0=(400,400,r0=0), c1=(400,400,r1=400).
//       2: ... -> PaintSweepGradient, center=(400,400), start=180deg,
//          end=270deg (BiasedAngle: stored 0x0000 is 180deg, 0x2000 is 270).
//       3: PaintTransform(matrix=[2,0,0,1,0,0] Fixed 16.16) ->
//          PaintGlyph(g10) -> PaintSolid(red, alpha=1).
//       4: ... -> PaintVarSolid(red, alpha=1, varIndexBase=0);
//          COLR.varIndexMapOffset=95, varStoreOffset=59.
//       5: ... -> PaintVarLinearGradient (format 5, varIndexBase=0),
//          VarColorLine with two VarColorStops; map at 135, store at 93.
//     The same one-axis, one-region ItemVariationStore layout fontTools'
//     OnlineVarStoreBuilder emits for model [{wght:0},{wght:1}] is what the
//     writer produces: store=0001 0000000c 0001 0000001a 0001 0001 0001
//     0000 4000 4000 <itemCount> <NumShorts=1> 0001 0000 <i16 deltas...>.
//     NumShorts is short deltas PER ITEM, not the item count. The map is
//     DeltaSetIndexMap format 0, entryFormat 0, mapping i -> (outer 0, inner i).
//
//   * An independent Python source-over twin (no V code) was run against
//     tools/colorref.py's stb coverages for glyph 10 at 8px:
//     cov rows = 3333330a / ffffff33 * 3; scale = 8/1000 design units per px;
//     t_linear = px/800 with px=(x+0.5)/scale;
//     t_radial = hypot(px-400, py-400)/400 with py=(4-y-0.5)/scale;
//     t_sweep = (angle-180)/90 clamped by PAD where
//     angle = degrees(atan2(py-400, px-400)) mod 360;
//     color = round-half-up lerp between red and green on straight channels;
//     alpha = round-half-up(coverage * stop_alpha / 255).
//     Its three strings are cp_pixels_linear/radial/sweep below, byte equal
//     to this engine's output. Nanoemoji equivalence is pinned at 80px for the
//     single/two-layer subsets in tools/nanoemoji_ref.py, not claimed broadly.

const cp_linear_hex = '000100000000000000000000000000000022000000000000000000000000000000000000000100050000000a0a000006000a04000010000000000320000000000190000002000000004000400000014000'
const cp_radial_hex = '000100000000000000000000000000000022000000000000000000000000000000000000000100050000000a0a000006000a06000010019001900000019001900190000002000000004000400000014000'
const cp_sweep_hex = '000100000000000000000000000000000022000000000000000000000000000000000000000100050000000a0a000006000a0800000c0190019000002000000002000000004000400000014000'
const cp_transform_hex = '000100000000000000000000000000000022000000000000000000000000000000000000000100050000000a0c0000070000120a000006000a0200004000000200000000000000000000000100000000000000000000'
const cp_var_solid_hex = '00010000000000000000000000000000002200000000000000000000005f0000003b0000000100050000000a0a000006000a03000040000000000000010000000c00010000001a00010001000100004000400000000001000100010000e0000000000100'
const cp_var_linear_hex = '0001000000000000000000000000000000220000000000000000000000870000005d0000000100050000000a0a000006000a0500001400000000032000000000019000000000000002000000004000000000004000000140000000000200010000000c00010000001a000100010001000040004000000000040001000100000000e000000000000001000400010203'

const cp_pixels_linear = 'eb140033c33c00339b640033748b000aeb1400ffc33c00ff9b6400ff748b0033eb1400ffc33c00ff9b6400ff748b0033eb1400ffc33c00ff9b6400ff748b0033'
const cp_pixels_radial = '27d80033758a0033c23d0033dd22000a21de00ff6c9300ffb04f00ffc23d003301fe00ff3fc000ff6c9300ff758a003300ff00ff01fe00ff21de00ff27d80033'
const cp_pixels_sweep = 'ff000033ff000033ff000033ff00000ad62900ffc03f00ff808000ff00ff0033a45b00ff808000ff3fc000ff00ff0033808000ff5ba400ff29d600ff00ff0033'
const cp_pixels_transform = 'ff000033ff000033ff000033ff000033ff000033ff000033ff000033ff00000aff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff0000ffff000033'
const cp_pixels_var_solid_0 = 'ff000033ff000033ff000033ff00000aff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff000033ff0000ffff0000ffff0000ffff000033'
const cp_pixels_var_solid_1 = 'ff00001aff00001aff00001aff000005ff000080ff000080ff000080ff00001aff000080ff000080ff000080ff00001aff000080ff000080ff000080ff00001a'
const cp_pixels_var_linear_0 = cp_pixels_linear
const cp_pixels_var_linear_1 = 'eb14001cc33c00209b640024748b0008eb14008ac33c009e9b6400b2748b0027eb14008ac33c009e9b6400b2748b0027eb14008ac33c009e9b6400b2748b0027'

const cp_glyph_count = 16
const cp_base = u16(5)
const cp_layer = u16(10)

fn cp_hex(data []u8) string {
	digits := '0123456789abcdef'
	mut out := []u8{cap: data.len * 2}
	for b in data {
		out << digits[int(b >> 4)]
		out << digits[int(b & 0xf)]
	}
	return out.bytestr()
}

fn cp_square(x0 int, y0 int, x1 int, y1 int) font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [x0, x1, x1, x0]
		ys:       [y0, y0, y1, y1]
		on_curve: [true, true, true, true]
		end_pts:  [3]
	}
}

fn cp_line(is_var bool, index u16) font.CpLine {
	return font.CpLine{
		extend:    u8(0)
		stops:     [font.CpStop{0, 0, 0x4000}, font.CpStop{0x4000, index, 0x4000}]
		is_var:    is_var
		var_index: 0
	}
}

fn cp_fixture(i int) []u8 {
	plain := cp_line(false, 1)
	var_line := cp_line(true, 1)
	return match i {
		0 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_glyph(cp_layer, font.cp_linear(plain, 0, 0, 800, 0, 0, 400))
			}], font.CpVariation{}) or { panic('linear writer refused: ${err}') }
		}
		1 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_glyph(cp_layer, font.cp_radial(plain, 400, 400, 0, 400, 400, 400))
			}], font.CpVariation{}) or { panic('radial writer refused: ${err}') }
		}
		2 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_glyph(cp_layer, font.cp_sweep(plain, 400, 400, 0, 0x2000))
			}], font.CpVariation{}) or { panic('sweep writer refused: ${err}') }
		}
		3 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_transform(font.cp_glyph(cp_layer, font.cp_solid(0, 0x4000)), font.CpAffine{
					xx: 0x20000
					xy: 0
					yx: 0
					yy: 0x10000
					dx: 0
					dy: 0
				})
			}], font.CpVariation{}) or { panic('transform writer refused: ${err}') }
		}
		4 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_glyph(cp_layer, font.cp_var_solid(0, 0x4000, 0))
			}], font.CpVariation{ deltas: [-0x2000], peak: 0x4000 }) or {
				panic('var solid writer refused: ${err}')
			}
		}
		5 {
			font.build_colr_v1_paint([font.CpBase{
				base_gid: cp_base
				paint:    font.cp_glyph(cp_layer, font.cp_var_linear(var_line, 0, 0, 800, 0, 0, 400, 0))
			}], font.CpVariation{ deltas: [0, -0x2000, 0, 0], peak: 0x4000 }) or {
				panic('var linear writer refused: ${err}')
			}
		}
		else {
			panic('no fixture ${i}')
		}
	}
}

// cp_font assembles a loadable scratch TrueType face around one COLR table.
// The base glyph is empty; glyph 10 is the square every paint fills.
fn cp_font(colr []u8) []u8 {
	mut outlines := []font.GlyfOutline{len: cp_glyph_count, init: font.GlyfOutline{}}
	outlines[cp_layer] = cp_square(0, 0, 400, 400)
	mut bodies := [][]u8{cap: cp_glyph_count}
	for o in outlines {
		bodies << font.write_simple_glyph(&o) or { panic('glyph writer refused: ${err}') }
	}
	glyf, loca, long := font.build_glyf_loca(bodies) or { panic('glyf writer refused: ${err}') }
	advances := []u16{len: cp_glyph_count, init: 700}
	lsbs := []i16{len: cp_glyph_count, init: 0}
	cpal := font.build_cpal_v0([
		[font.CpalColor{255, 0, 0, 255}, font.CpalColor{0, 255, 0, 255}],
	], 2) or { panic('CPAL writer refused: ${err}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', font.build_head(1000, [0, 0, 800, 800]!, long) or { panic(err) }) or { panic(err) }
	b.set('maxp', font.build_maxp(cp_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('hhea', font.build_hhea(800, -200, 0, cp_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('hmtx', font.build_hmtx(advances, lsbs, cp_glyph_count) or { panic(err) }) or { panic(err) }
	b.set('glyf', glyf) or { panic(err) }
	b.set('loca', loca) or { panic(err) }
	b.set('cmap', font.build_cmap4([font.CmapMapping{ cp: 0x41, gid: int(cp_base) }]) or { panic(err) }) or { panic(err) }
	b.set('name', font.build_name_minimal('Color Paint V1', 'Regular') or { panic(err) }) or { panic(err) }
	b.set('COLR', colr) or { panic(err) }
	b.set('CPAL', cpal) or { panic(err) }
	return b.build() or { panic('scratch color font would not build: ${err}') }
}

fn cp_load(colr []u8) &shape.Font {
	return shape.load_font_bytes(cp_font(colr)) or { panic('scratch font would not load: ${err}') }
}

fn cp_render(colr []u8, coord f64) raster.ColorBitmap {
	f := cp_load(colr)
	return f.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0, raster.Rgba{255, 255, 255, 255},
		coord) or { panic('extended v1 paint refused: ${err}') }
}

fn cp_table(data []u8, tag string) []u8 {
	sfnt := font.parse_sfnt(data) or { panic('sfnt would not parse: ${err}') }
	return sfnt.table_data(tag)
}

// ---- byte pins ------------------------------------------------------------

fn test_cpb_writer_bytes_are_recorded() {
	want := [
		cp_linear_hex
		cp_radial_hex
		cp_sweep_hex
		cp_transform_hex
		cp_var_solid_hex
		cp_var_linear_hex,
	]
	lengths := [81, 81, 77, 86, 100, 143]
	for i in 0 .. want.len {
		bytes := cp_fixture(i)
		assert cp_hex(bytes) == want[i], 'fixture ${i} moved from the fontTools-recorded pin'
		assert bytes.len == lengths[i], 'fixture ${i} length moved from ${lengths[i]}'
	}
	r := font.new_reader(cp_fixture(4))
	assert [int(r.u32_at(14)), int(r.u32_at(18)), int(r.u32_at(22))] == [34, 0, 0], 'v1 list/clip offsets moved'
	assert [int(r.u32_at(26)), int(r.u32_at(30))] == [95, 59], 'varIndexMap/varStore offsets moved'
	rv := font.new_reader(cp_fixture(5))
	assert [int(rv.u32_at(26)), int(rv.u32_at(30))] == [135, 93], 'var gradient offsets moved'
}

// ---- parsed tree ----------------------------------------------------------

fn test_cpb_fonttools_paint_tree() {
	c := font.parse_colr_paints(cp_fixture(0)) or { panic('linear table must parse: ${err}') }
	assert c.nodes.len == 2, 'PaintGlyph plus one gradient, got ${c.nodes.len}'
	root := c.paints[cp_base]
	assert c.nodes[root].format == font.cp_glyph_format && c.nodes[root].glyph == cp_layer, 'base 5 is PaintGlyph over glyph 10'
	grad := c.nodes[c.nodes[root].child]
	assert grad.format == font.cp_linear_format, 'gradient is PaintLinearGradient format 4'
	assert [grad.x0, grad.y0, grad.x1, grad.y1, grad.x2, grad.y2] == [i16(0), 0, 800, 0, 0, 400], 'linear geometry moved'
	assert grad.line.stops.len == 2 && grad.line.is_var == false, 'two static color stops'
	assert [grad.line.stops[0].stop_offset, grad.line.stops[0].palette_index, grad.line.stops[0].alpha] == [
		i16(0),
		u16(0),
		i16(0x4000),
	], 'stop 0 is opaque palette entry 0'
	assert [grad.line.stops[1].stop_offset, grad.line.stops[1].palette_index] == [
		i16(0x4000),
		u16(1),
	], 'stop 1 is palette entry 1 at offset 1.0'

	rad := font.parse_colr_paints(cp_fixture(1)) or { panic('radial table must parse: ${err}') }
	rg := rad.nodes[rad.nodes[rad.paints[cp_base]].child]
	assert rg.format == font.cp_radial_format, 'radial is format 6'
	assert [rg.x0, rg.y0, rg.r0, rg.x1, rg.y1, rg.r1] == [i16(400), i16(400), u16(0), i16(400),
		i16(400), u16(400)], 'radial circles moved'

	sw := font.parse_colr_paints(cp_fixture(2)) or { panic('sweep table must parse: ${err}') }
	sg := sw.nodes[sw.nodes[sw.paints[cp_base]].child]
	assert sg.format == font.cp_sweep_format, 'sweep is format 8'
	assert [sg.x0, sg.y0, sg.start_angle, sg.end_angle] == [i16(400), i16(400), i16(0), i16(0x2000)], 'sweep biased angles moved'

	tr := font.parse_colr_paints(cp_fixture(3)) or { panic('transform table must parse: ${err}') }
	xf := tr.nodes[tr.paints[cp_base]]
	assert xf.format == font.cp_transform_format && xf.child >= 0, 'base 5 is PaintTransform 12'
	assert [xf.affine.xx, xf.affine.xy, xf.affine.yx, xf.affine.yy, xf.affine.dx, xf.affine.dy] == [
		i32(0x20000),
		i32(0),
		i32(0),
		i32(0x10000),
		i32(0),
		i32(0),
	], 'Fixed matrix moved'
	assert tr.nodes[xf.child].format == font.cp_glyph_format, 'transform child is PaintGlyph'
}

fn test_cpb_varcolor_encoding() {
	vs := font.parse_colr_paints(cp_fixture(4)) or { panic('var solid must parse: ${err}') }
	assert vs.deltas == [i16(-0x2000)], 'one short delta for the alpha'
	assert vs.index_map == [u32(0)], 'DeltaSetIndexMap maps entry 0 to VarData 0 inner 0'
	assert vs.region_peak == i16(0x4000), 'region peak is 1.0'
	solid := vs.nodes[vs.nodes[vs.paints[cp_base]].child]
	assert solid.format == font.cp_var_solid_format && solid.var_index == 0, 'PaintVarSolid names var index 0'
	d0 := font.cp_delta(&vs, 0.0, 0) or { panic('delta 0 refused: ${err}') }
	d1 := font.cp_delta(&vs, 1.0, 0) or { panic('delta 1 refused: ${err}') }
	dh := font.cp_delta(&vs, 0.5, 0) or { panic('delta half refused: ${err}') }
	assert d0 == i16(0), 'no delta at the default axis position'
	assert d1 == i16(-0x2000), 'full delta at peak'
	assert dh == i16(-0x1000), 'half delta at half the axis'
	assert font.cp_scalar(2.0, 0x4000) == f64(1), 'coordinate past peak clamps'
	assert font.cp_scalar(-1.0, 0x4000) == f64(0), 'negative coordinate contributes nothing'

	vl := font.parse_colr_paints(cp_fixture(5)) or { panic('var gradient must parse: ${err}') }
	assert vl.deltas == [i16(0), -0x2000, 0, 0], 'two stops carry four deltas'
	assert vl.index_map.len == 4, 'map has one entry per delta'
	line := vl.nodes[vl.nodes[vl.paints[cp_base]].child]
	assert line.format == font.cp_var_linear_format && line.line.is_var, 'VarColorLine path is live'
	assert line.var_index == 0 && line.line.var_index == 0, 'var stops share base index 0'
}

// ---- rendering ------------------------------------------------------------

fn test_cpb_gradient_pixels_match_python_twin() {
	for case in [
		CpbCase{ index: 0, hex: cp_pixels_linear }
		CpbCase{ index: 1, hex: cp_pixels_radial }
		CpbCase{ index: 2, hex: cp_pixels_sweep },
	] {
		bm := cp_render(cp_fixture(case.index), 0.0)
		assert bm.width == 4 && bm.height == 4 && bm.left == 0 && bm.top == 4, 'fixture ${case.index} box moved'
		assert cp_hex(bm.pixels) == case.hex, 'fixture ${case.index} RGBA differs from the Python twin'
	}
}

struct CpbCase {
	index int
	hex   string
}

fn test_cpb_transform_and_varcolor_paint_through_engine() {
	bm := cp_render(cp_fixture(3), 0.0)
	assert bm.width == 8 && bm.height == 4, 'scale-2 transform did not double the box: ${bm.width}x${bm.height}'
	assert cp_hex(bm.pixels) == cp_pixels_transform, 'transformed pixels moved'

	flat := cp_render(cp_fixture(4), 0.0)
	thin := cp_render(cp_fixture(4), 1.0)
	assert cp_hex(flat.pixels) == cp_pixels_var_solid_0, 'var solid at coord 0 moved'
	assert cp_hex(thin.pixels) == cp_pixels_var_solid_1, 'var solid at coord 1 moved'
	assert thin.alpha_sum() < flat.alpha_sum(), 'the negative alpha delta did not thin the paint'
	assert cp_hex(cp_render(cp_fixture(4), 2.0).pixels) == cp_pixels_var_solid_1, 'coord past peak must clamp to the full delta'

	g0 := cp_render(cp_fixture(5), 0.0)
	g1 := cp_render(cp_fixture(5), 1.0)
	assert cp_hex(g0.pixels) == cp_pixels_var_linear_0, 'var gradient at coord 0 moved'
	assert cp_hex(g1.pixels) == cp_pixels_var_linear_1, 'the varying stop alpha did not reach the pixels'
	assert g1.pixel(0, 0).a < g0.pixel(0, 0).a, 'variable stop alpha did not lower coverage alpha'
}

fn test_cpb_var_radial_and_sweep_paths() {
	var_line := cp_line(true, 1)
	variation := font.CpVariation{ deltas: [0, -0x2000, 0, 0], peak: 0x4000 }
	bytes := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_layers([
			font.cp_glyph(cp_layer, font.cp_var_radial(var_line, 400, 400, 0, 400, 400, 400, 0))
			font.cp_glyph(cp_layer, font.cp_var_sweep(var_line, 400, 400, 0, 0x2000, 0)),
		])
	}], variation) or { panic('var radial/sweep writer refused: ${err}') }
	c := font.parse_colr_paints(bytes) or { panic('var radial/sweep must parse: ${err}') }
	assert c.layers.len == 2, 'two var layers were not recorded'
	grad0 := c.nodes[c.nodes[c.layers[0]].child]
	grad1 := c.nodes[c.nodes[c.layers[1]].child]
	assert grad0.format == font.cp_var_radial_format, 'layer 0 fills with PaintVarRadialGradient 7'
	assert grad1.format == font.cp_var_sweep_format, 'layer 1 fills with PaintVarSweepGradient 9'
	flat := cp_render(bytes, 0.0)
	thin := cp_render(bytes, 1.0)
	assert flat.alpha_sum() > 0 && thin.alpha_sum() > 0, 'a var gradient layer painted nothing'
	assert thin.alpha_sum() < flat.alpha_sum(), 'varying stop alpha did not reach radial/sweep layers'
}

fn test_cpb_layers_and_colr_glyph_reuse() {
	line := cp_line(false, 1)
	spec := [
		font.CpBase{
			base_gid: cp_base
			paint:    font.cp_layers([
				font.cp_glyph(cp_layer, font.cp_linear(line, 0, 0, 800, 0, 0, 400))
				font.cp_glyph(cp_layer, font.cp_sweep(line, 400, 400, 0, 0x2000)),
			])
		}
		font.CpBase{ base_gid: u16(7), paint: font.cp_colr_glyph(cp_base) },
	]
	bytes := font.build_colr_v1_paint(spec, font.CpVariation{}) or {
		panic('layered spec refused: ${err}')
	}
	c := font.parse_colr_paints(bytes) or { panic('layered table must parse: ${err}') }
	assert c.layers.len == 2 && c.nodes[c.paints[cp_base]].format == font.cp_layers_format, 'PaintColrLayers root with two shared layers'
	assert c.nodes[c.paints[u16(7)]].format == font.cp_colr_glyph_format, 'base 7 reuses base 5'
	direct := cp_render(bytes, 0.0)
	reused := cp_load(bytes).face.render_colr_v1_paint(u16(7), 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, 0.0) or { panic('reuse refused: ${err}') }
	assert cp_hex(reused.pixels) == cp_hex(direct.pixels), 'PaintColrGlyph did not paint the referenced base'
	assert direct.alpha_sum() > 0, 'the layered gradient painted nothing'
}

fn test_cpb_foreground_stop() {
	line := font.CpLine{
		extend: u8(0)
		stops:  [font.CpStop{0, 0xffff, 0x4000}, font.CpStop{0x4000, 1, 0x4000}]
	}
	bytes := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_glyph(cp_layer, font.cp_linear(line, 0, 0, 800, 0, 0, 400))
	}], font.CpVariation{}) or { panic('foreground spec refused: ${err}') }
	f := cp_load(bytes)
	bm := f.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0, raster.Rgba{7, 11, 13, 255}, 0.0) or {
		panic('foreground gradient refused: ${err}')
	}
	// At t~0.078 the first stop is lerped toward green, so these are the
	// interpolated foreground channels, not the raw foreground.
	assert bm.pixel(0, 0) == raster.Rgba{6, 30, 12, 51}, 'the foreground color did not reach the stop'
}

fn test_cpb_textfont_symmetry() {
	raw := cp_font(cp_fixture(5))
	text := font.textfont_dump(raw) or { panic('scratch color font would not dump: ${err}') }
	rebuilt := font.textfont_load(text) or { panic('scratch color font would not load: ${err}') }
	assert rebuilt == raw, 'extended COLR scratch font is not textfont byte-symmetric'
	assert cp_table(rebuilt, 'COLR') == cp_fixture(5), 'COLR bytes changed over the text round-trip'
}

// ---- refusals -------------------------------------------------------------

fn test_cpb_unknown_formats_refuse_with_reason() {
	for bad_format in [u8(0), u8(17), u8(99)] {
		mut bad := cp_fixture(0)
		bad[50] = bad_format
		if _ := font.parse_colr_paints(bad) {
			assert false, 'paint format ${bad_format} parsed without error'
		} else {
			assert err.msg().contains('format ${bad_format}'), 'refusal must name the format: ${err}'
		}
	}
}

fn test_cpb_malformed_tables_refuse_with_reason() {
	if _ := font.parse_colr_paints(cp_fixture(0)[0..20]) {
		assert false, 'a 20-byte table parsed as v1'
	} else {
		assert err.msg().contains('34-byte'), 'the header reason is missing: ${err}'
	}
	mut version := cp_fixture(0)
	version[0], version[1] = 0, 0
	if _ := font.parse_colr_paints(version) {
		assert false, 'version 0 parsed as an extended graph'
	} else {
		assert err.msg().contains('version 0'), 'the version reason is missing: ${err}'
	}
	mut line_offset := cp_fixture(0)
	for i in 51 .. 54 {
		line_offset[i] = 0xff
	}
	if _ := font.parse_colr_paints(line_offset) {
		assert false, 'a color line past the table parsed'
	} else {
		assert err.msg().contains('color line offset'), 'the offset reason is missing: ${err}'
	}
	mut extend := cp_fixture(0)
	extend[66] = 9
	if _ := font.parse_colr_paints(extend) {
		assert false, 'extend mode 9 parsed'
	} else {
		assert err.msg().contains('extend mode 9'), 'the extend reason is missing: ${err}'
	}
	mut stops := cp_fixture(0)
	stops[67], stops[68] = 0, 0
	if _ := font.parse_colr_paints(stops) {
		assert false, 'a color line with no stops parsed'
	} else {
		assert err.msg().contains('0 stops'), 'the stop reason is missing: ${err}'
	}
	mut bad_index := cp_fixture(4)
	bad_index[55], bad_index[56], bad_index[57], bad_index[58] = 0, 0, 0, 9
	bad_font := cp_load(bad_index)
	if _ := bad_font.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, 1.0) {
		assert false, 'var index 9 painted past a one-entry map'
	} else {
		assert err.msg().contains('variation index 9'), 'the var index reason is missing: ${err}'
	}
}

fn test_cpb_degenerate_geometry_refuses_with_reason() {
	mut parallel := cp_fixture(0)
	parallel[58], parallel[59] = 0, 0 // p1=(0,0) makes p0p1 parallel to p0p2
	parallel_font := cp_load(parallel)
	if _ := parallel_font.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, 0.0) {
		assert false, 'a degenerate linear gradient painted'
	} else {
		assert err.msg().contains('parallel'), 'the geometry reason is missing: ${err}'
	}
	singular := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_transform(font.cp_glyph(cp_layer, font.cp_solid(0, 0x4000)), font.CpAffine{
			xx: 0
			xy: 0
			yx: 0
			yy: 0
			dx: 0
			dy: 0
		})
	}], font.CpVariation{}) or { panic('singular spec refused: ${err}') }
	singular_font := cp_load(singular)
	if _ := singular_font.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, 0.0) {
		assert false, 'a singular matrix painted'
	} else {
		assert err.msg().contains('singular'), 'the matrix reason is missing: ${err}'
	}
	line := cp_line(false, 5)
	missing := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_glyph(cp_layer, font.cp_linear(line, 0, 0, 800, 0, 0, 400))
	}], font.CpVariation{}) or { panic('bad palette spec refused: ${err}') }
	missing_font := cp_load(missing)
	if _ := missing_font.face.render_colr_v1_paint(cp_base, 8.0, 0, 0, 0,
		raster.Rgba{255, 255, 255, 255}, 0.0) {
		assert false, 'palette entry 5 painted with a two-entry palette'
	} else {
		assert err.msg().contains('palette index 5'), 'the palette reason is missing: ${err}'
	}
	if _ := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_glyph(cp_layer, font.cp_var_solid(0, 0x4000, 0))
	}], font.CpVariation{}) {
		assert false, 'a var paint with no variation store was written'
	} else {
		assert err.msg().contains('no delta'), 'the missing-store reason is missing: ${err}'
	}
}

// ---- break-fix ------------------------------------------------------------

fn test_cpb_break_fix_each_piece_is_live() {
	baseline := cp_fixture(0)
	base_pixels := cp_hex(cp_render(baseline, 0.0).pixels)
	assert base_pixels == cp_pixels_linear, 'the baseline itself moved'

	// p1.x 800 -> 400: every sample's t doubles, so the colors must move.
	mut geometry := baseline.clone()
	geometry[58], geometry[59] = 0x01, 0x90
	geometry_pixels := cp_hex(cp_render(geometry, 0.0).pixels)
	assert geometry_pixels != base_pixels, 'changing p1.x changed no pixels'

	// Stop 0 alpha 0x4000 -> 0x2000: row 0 alpha must drop.
	mut alpha := baseline.clone()
	alpha[73], alpha[74] = 0x20, 0x00
	alpha_bm := cp_render(alpha, 0.0)
	assert alpha_bm.pixel(0, 0).a < 0x33, 'halving the stop alpha changed no coverage alpha'
	assert cp_hex(alpha_bm.pixels) != base_pixels, 'halving alpha changed no pixels'

	// The color line offset is load-bearing: shifting it by one byte turns
	// the stop-count byte into the extend mode and reads a stop array that
	// runs past the table, so the reader must refuse instead of painting.
	mut offset := baseline.clone()
	offset[53] += 1
	if _ := font.parse_colr_paints(offset) {
		assert false, 'a shifted color line offset still parsed'
	} else {
		assert err.msg().contains('color stop array'), 'the offset reason is missing: ${err}'
	}

	// The variation delta is live in both directions.
	up_delta := font.build_colr_v1_paint([font.CpBase{
		base_gid: cp_base
		paint:    font.cp_glyph(cp_layer, font.cp_var_solid(0, 0x4000, 0))
	}], font.CpVariation{ deltas: [0x2000], peak: 0x4000 }) or { panic('positive delta refused: ${err}') }
	assert cp_hex(cp_render(up_delta, 1.0).pixels) == cp_pixels_var_solid_0, 'a positive alpha delta should clamp to opaque'

	// Matrix xx is live: 2.0 -> 1.0 restores the unscaled box width.
	mut matrix := cp_fixture(3)
	matrix[62], matrix[63], matrix[64], matrix[65] = 0, 0x01, 0, 0
	assert cp_render(matrix, 0.0).width == 4, 'changing matrix xx changed no box'

	// A BaseGlyphList count past the records stays load-bearing for the
	// extended reader too: the table has one base record, not two.
	mut count := baseline.clone()
	count[37] = 2
	if _ := font.parse_colr_paints(count) {
		assert false, 'two base records parsed from a one-record list'
	} else {
		assert err.msg().contains('COLR paint'), 'the refusal name is missing: ${err}'
	}
}
