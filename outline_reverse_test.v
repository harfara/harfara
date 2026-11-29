module harfara

import os
import math
import harfara.font
import harfara.shape

// Tests for font/outline_conv.v 14.5b (CFF/CFF2 → simple glyf) against
// tools/outline_convert_ref.py. Every point, box, sum and tolerance below was
// measured there with fontTools 4.66.1 Cu2QuPen and harfara's own raster
// backends. This file never calls Python; it compiles and runs on its own.

struct OrrPts {
	key  string
	xs   []int
	ys   []int
	on   []int
	ends []int
}

struct OrrInk {
	key   string
	box   [4]int
	sum_a u64
	sum_b u64
}

struct OrrPair {
	raw  []u8
	conv []u8
}

fn orr_sum(c []u8) u64 {
	mut h := u64(2166136261)
	for b in c {
		h = (h ^ u64(b)) * u64(16777619)
	}
	return h & 0xffffffff
}

fn orr_eq(o &font.GlyfOutline, w OrrPts) bool {
	if o.xs.len != w.xs.len || o.ys.len != w.ys.len || o.on_curve.len != w.on.len || o.end_pts.len != w.ends.len {
		return false
	}
	for i, v in w.xs {
		if o.xs[i] != v || o.ys[i] != w.ys[i] || o.on_curve[i] != (w.on[i] == 1) {
			return false
		}
	}
	for i, v in w.ends {
		if o.end_pts[i] != v {
			return false
		}
	}
	return true
}

fn orr_check(label string, o &font.GlyfOutline, w OrrPts) {
	assert orr_eq(o, w), '${label}: got xs=${o.xs} ys=${o.ys} on=${o.on_curve} ends=${o.end_pts}'
}

// The 14.5a decompiler ops for the synthetic fixtures, in the same absolute
// move/line/curve/close form the CFF reader returns.
fn orr_bowl() font.CffOutline {
	return font.CffOutline{
		ops: [
			font.CffOp{ kind: .move_to, pts: [f64(0), 0] },
			font.CffOp{ kind: .curve_to, pts: [f64(33), 67, 67, 67, 100, 0] },
			font.CffOp{ kind: .close_path, pts: []f64{} },
		]
	}
}

fn orr_tri() font.CffOutline {
	return font.CffOutline{
		ops: [
			font.CffOp{ kind: .move_to, pts: [f64(0), 0] },
			font.CffOp{ kind: .line_to, pts: [f64(100), 0] },
			font.CffOp{ kind: .line_to, pts: [f64(50), 80] },
			font.CffOp{ kind: .close_path, pts: []f64{} },
		]
	}
}

fn orr_lead() font.CffOutline {
	return font.CffOutline{
		ops: [
			font.CffOp{ kind: .move_to, pts: [f64(100), 0] },
			font.CffOp{ kind: .curve_to, pts: [f64(67), 60, 48, 82, 45, 65] },
			font.CffOp{ kind: .curve_to, pts: [f64(42), 48, 40, 40, 40, 40] },
			font.CffOp{ kind: .curve_to, pts: [f64(40), 40, 60, 27, 100, 0] },
			font.CffOp{ kind: .close_path, pts: []f64{} },
		]
	}
}

fn orr_run2() font.CffOutline {
	return font.CffOutline{
		ops: [
			font.CffOp{ kind: .move_to, pts: [f64(0), 0] },
			font.CffOp{ kind: .curve_to, pts: [f64(20), 60, 37, 90, 50, 90] },
			font.CffOp{ kind: .curve_to, pts: [f64(63), 90, 80, 60, 100, 0] },
			font.CffOp{ kind: .close_path, pts: []f64{} },
		]
	}
}

// Pin (a): the fitter's point arrays on the four synthetic fixtures match
// Cu2QuPen(TTGlyphPen(None), max_err=1, all_quadratic=True) exactly.
fn test_orr_cu2qu_fixtures() {
	cases := [
		OrrPts{'tri', [0, 100, 50], [0, 0, 80], [1, 1, 1], [2]},
		OrrPts{'bowl', [0, 50, 100], [0, 102, 0], [1, 0, 1], [2]},
		OrrPts{'lead', [100, 50, 45, 43, 40, 40, 40, 70], [0, 91, 65, 52, 40, 40, 40, 20], [1,
			0, 1, 0, 0, 1, 0, 0], [7]},
		OrrPts{'run2', [0, 30, 50, 70, 100], [0, 90, 90, 90, 0], [1, 0, 1, 0, 1], [4]},
	]
	outs := [orr_tri(), orr_bowl(), orr_lead(), orr_run2()]
	for i, want in cases {
		got := font.cubic_to_quad(&outs[i], 1.0) or { panic('${want.key}: ${err}') }
		orr_check(want.key, &got, want)
	}
}

// The fitter itself is public: pin the bowl control before otRound, then prove
// a zero error bound is refused.
fn test_orr_cu2qu_float_and_error() {
	c := [
		font.CqVec{0.0, 0.0},
		font.CqVec{33.0, 67.0},
		font.CqVec{67.0, 67.0},
		font.CqVec{100.0, 0.0},
	]
	s := font.cq_curve_to_quad(c, 1.0) or { panic(err) }
	assert s.len == 3, 'bowl spline has ${s.len} points, not 3'
	// fontTools' unrounded intersection for this cubic is (50, 101.5151515);
	// otRound turns it into the pinned integer (50, 102).
	assert math.abs(s[1].x - 50.0) < 1e-9 && math.abs(s[1].y - 101.51515151515152) < 1e-9, 'bowl control ${s[1].x},${s[1].y}'
	if _ := font.cq_curve_to_quad(c, 0.0) {
		assert false, 'a zero error bound fitted a curved cubic'
	} else {
		assert err.msg().contains('no quadratic spline fits'), 'unexpected fit refusal: ${err.msg()}'
	}
}

fn orr_font_path(name string) ?string {
	for d in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts'] {
		if d == '' {
			continue
		}
		p := os.join_path(d, name)
		if os.exists(p) {
			return p
		}
	}
	return none
}

fn orr_pair(name string) ?OrrPair {
	p := orr_font_path(name) or { return none }
	raw := os.read_bytes(p) or { panic('${p}: ${err}') }
	conv := font.cff_to_glyf(raw) or { panic('convert ${p}: ${err}') }
	return OrrPair{raw, conv}
}

// Pin (b): engine read-back points on the two committed CFF faces match the
// fontTools arrays. Two half-unit controls are recorded as a one-unit residual
// in the reference leg and checked with that tolerance here.
fn orr_points_cff1() {
	pair := orr_pair('SourceSans3-Regular.otf') or { return }
	conv := pair.conv
	face := font.new_face(conv) or { panic(err) }
	cases := [
		OrrPts{'cff1_0', [89, 565, 565, 89, 197, 271, 325, 329, 381, 454, 325, 275, 209, 444, 378,
			329, 154, 154, 281, 498, 372, 498], [0, 0, 660, 660, 58, 190, 293, 293, 190, 58, 387,
			481, 600, 600, 481, 387, 110, 572, 340, 110, 340, 572], [1, 1, 1, 1, 1, 1, 1, 1, 1,
			1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [3, 9, 15, 18, 21]},
		OrrPts{'cff1_2', [203, 221, 253, 268, 272, 288, 320, 338, 369, 172, 3, 88, 151, 390, 452,
			541, 319, 225], [367, 422, 531, 588, 588, 531, 422, 367, 267, 267, 0, 0, 200, 200,
			0, 0, 656, 656], [1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [9, 17]},
		OrrPts{'cff1_28', [194, 240, 319, 355, 358, 365, 433, 433, 433, 353, 264, 206, 107, 73,
			105, 134, 208, 250, 290, 333, 350, 351, 195, 51, 51, 51, 133, 217, 182, 132, 132, 132,
			173, 269, 351, 351, 316, 252], [-12, -12, 29, 58, 58, 0, 0, 298, 389, 498, 498, 498,
			458, 435, 379, 397, 429, 429, 429, 394, 340, 309, 292, 208, 126, 60, -12, 56, 56, 91,
			131, 163, 209, 241, 250, 119, 88, 56], [1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1, 1,
			0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 1, 0, 0], [26, 37]},
	]
	for case in cases {
		gid := if case.key == 'cff1_0' {
			0
		} else if case.key == 'cff1_2' {
			2
		} else {
			28
		}
		o := face.glyph_outline(u16(gid)) or { panic('${case.key}: ${err}') }
		orr_check(case.key, &o, case)
	}
	b := face.glyph_outline(3) or { panic(err) }
	assert b.xs == [90, 299, 373, 485, 548, 548, 548, 476, 414, 414, 461, 510, 510, 510, 453, 352,
		285, 90, 173, 173, 274, 351, 428, 428, 428, 354, 270, 173, 173, 287, 373, 466, 466, 466,
		372, 287], 'B xs'
	assert b.end_pts == [17, 26, 35], 'B ends'
	// Recorded one-unit half-boundary residual on B's y controls.
	assert b.ys[4] == 129 && b.ys[13] == 553, 'B y boundary ${b.ys[4]},${b.ys[13]}'
	want_y := [0, 0, 0, 43, 130, 195, 261, 338, 349, 353, 368, 445, 496, 554, 624, 656, 656, 656,
		377, 590, 590, 590, 542, 485, 435, 377, 377, 66, 313, 313, 313, 256, 195, 129, 66, 66]
	for i, y in b.ys {
		if i != 4 && i != 13 {
			assert y == want_y[i], 'B y[${i}] ${y}, want ${want_y[i]}'
		}
	}
}

fn orr_points_cff2() {
	pair := orr_pair('SourceSans3VF-Upright.otf') or { return }
	conv := pair.conv
	face := font.new_face(conv) or { panic(err) }
	cases := [
		OrrPts{'cff2_0', [96, 528, 528, 96, 144, 246, 310, 314, 376, 476, 310, 254, 160, 462, 368,
			314, 134, 134, 288, 488, 336, 488], [0, 0, 660, 660, 32, 208, 314, 314, 208, 32, 366,
			458, 626, 626, 458, 366, 74, 610, 340, 74, 340, 610], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
			1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [3, 9, 15, 18, 21]},
		OrrPts{'cff2_2', [10, 42, 182, 203, 240, 258, 262, 280, 317, 338, 476, 510, 274, 246, 112,
			405, 405, 112], [0, 0, 396, 456, 565, 626, 626, 565, 456, 396, 0, 0, 660, 660, 236,
			236, 264, 264], [1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1], [13, 17]},
		OrrPts{'cff2_3', [100, 284, 397, 528, 528, 528, 448, 382, 382, 433, 486, 486, 486, 371,
			272, 100, 132, 132, 258, 354, 454, 454, 454, 360, 252, 132, 132, 272, 379, 496, 496,
			496, 376, 272], [0, 0, 0, 98, 192, 261, 342, 352, 356, 371, 448, 500, 581, 660, 660,
			660, 366, 632, 632, 632, 572, 498, 437, 366, 366, 28, 338, 338, 338, 265, 190, 106,
			28, 28], [1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1,
			1, 1, 1, 0, 0, 1, 0, 0, 1], [15, 24, 33]},
	]
	for case in cases {
		gid := if case.key == 'cff2_0' {
			0
		} else if case.key == 'cff2_2' {
			2
		} else {
			3
		}
		o := face.glyph_outline(u16(gid)) or { panic('${case.key}: ${err}') }
		orr_check(case.key, &o, case)
	}
	a := face.glyph_outline(28) or { panic(err) }
	want_x := [198, 246, 335, 372, 374, 378, 404, 404, 404, 378, 314, 258, 219, 151, 99, 84, 100,
		123, 205, 256, 306, 358, 375, 374, 212, 60, 60, 60, 98, 161, 200, 157, 92, 92, 92, 146,
		269, 374, 374, 326, 244]
	want_y := [-12, -12, 34, 64, 64, 0, 0, 310, 358, 440, 490, 490, 490, 469, 440, 428, 406, 423,
		462, 462, 462, 413, 337, 298, 280, 197, 117, 72, 15, -12, 16, 16, 63, 118, 159, 219, 260,
		272, 98, 58, 16]
	assert a.xs == want_x, 'a xs'
	assert a.end_pts == [29, 40], 'a ends'
	assert a.ys[27] == 71, 'a y boundary ${a.ys[27]}'
	for i, y in a.ys {
		if i != 27 {
			assert y == want_y[i], 'a y[${i}] ${y}, want ${want_y[i]}'
		}
	}
}

fn test_orr_real_glyph_points() {
	orr_points_cff1()
	orr_points_cff2()
}

fn orr_name(table []u8, id int) string {
	r := font.new_reader(table)
	count := int(r.u16_at(2))
	strings_at := int(r.u16_at(4))
	for i in 0 .. count {
		rec := 6 + i * 12
		if int(r.u16_at(rec + 6)) != id {
			continue
		}
		nlen := int(r.u16_at(rec + 8))
		off := strings_at + int(r.u16_at(rec + 10))
		mut s := ''
		for k in 0 .. nlen / 2 {
			if r.u8_at(off + k * 2) == 0 {
				s += r.u8_at(off + k * 2 + 1).ascii_str()
			}
		}
		return s
	}
	return ''
}

// Pin (d): the rebuilt sfnt, gids, metrics, names and a textfont round trip.
fn orr_shape_cff1() {
	pair := orr_pair('SourceSans3-Regular.otf') or { return }
	conv := pair.conv
	sfnt := font.parse_sfnt(conv) or { panic(err) }
	assert sfnt.sfnt_version == font.sfnt_version_truetype, 'sfnt version is not 0x00010000'
	want_tags := ['cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp', 'name']
	assert sfnt.tables.len == want_tags.len, 'tables ${sfnt.tables.keys()}'
	for tag in want_tags {
		assert sfnt.has(tag), 'missing ${tag}'
	}
	assert !sfnt.has(font.tag_cff) && !sfnt.has(font.tag_cff2), 'CFF survived the conversion'
	head := sfnt.table_data(font.tag_head)
	maxp := sfnt.table_data(font.tag_maxp)
	loca := sfnt.table_data(font.tag_loca)
	hr := font.new_reader(head)
	mr := font.new_reader(maxp)
	assert hr.i16_at(50) == 1, 'loca format ${hr.i16_at(50)} is not long'
	assert loca.len == (2478 + 1) * 4, 'loca length ${loca.len}'
	assert mr.u16_at(0) == 1 && mr.u16_at(2) == 0, 'maxp is not 1.0'
	assert mr.u16_at(4) == 2478, 'numGlyphs ${mr.u16_at(4)}'
	assert hr.u16_at(18) == 1000, 'upm ${hr.u16_at(18)}'
	face := font.new_face(conv) or { panic(err) }
	assert face.num_glyphs == 2478, 'face glyphs ${face.num_glyphs}'
	assert face.glyph_index(`A`) == 2 && face.glyph_index(`a`) == 28 && face.glyph_index(` `) == 1, 'gids were renumbered'
	assert face.advances[2] == 544 && face.advances[28] == 504, 'advances ${face.advances[2]},${face.advances[28]}'
	assert orr_name(sfnt.table_data(font.tag_name), 1) == 'Source Sans 3', 'family was not carried'
	assert orr_name(sfnt.table_data(font.tag_name), 2) == 'Regular', 'style was not carried'
	text := font.textfont_dump(conv) or { panic('dump: ${err}') }
	back := font.textfont_load(text) or { panic('load: ${err}') }
	assert back == conv, 'textfont round trip is not byte-symmetric'
	assert font.textfont_dump(back) or { panic(err) } == text, 'textfont dump is not idempotent'
}

fn orr_shape_cff2() {
	pair := orr_pair('SourceSans3VF-Upright.otf') or { return }
	conv := pair.conv
	sfnt := font.parse_sfnt(conv) or { panic(err) }
	assert sfnt.sfnt_version == font.sfnt_version_truetype, 'CFF2 sfnt version'
	assert !sfnt.has(font.tag_cff2) && !sfnt.has(font.tag_cff), 'CFF2 survived'
	face := font.new_face(conv) or { panic(err) }
	assert face.num_glyphs == 2478, 'CFF2 glyph count ${face.num_glyphs}'
	assert face.glyph_index(`A`) == 2 && face.glyph_index(`a`) == 28, 'CFF2 gids'
	assert face.advances[2] == 520 && face.advances[28] == 486, 'CFF2 advances ${face.advances[2]},${face.advances[28]}'
	text := font.textfont_dump(conv) or { panic(err) }
	back := font.textfont_load(text) or { panic('CFF2 load: ${err}') }
	assert back == conv, 'CFF2 textfont round trip is not byte-symmetric'
}

fn test_orr_converted_font_shape() {
	orr_shape_cff1()
	orr_shape_cff2()
}

const orr_cff1_ink = [
	OrrInk{'16:0', [-1, 11, 9, 11], 3347044954, 3347044954},
	OrrInk{'16:2', [0, 11, 9, 11], 145962528, 1187273492},
	OrrInk{'16:3', [-1, 11, 8, 11], 2806801105, 2832088012},
	OrrInk{'16:28', [0, 8, 7, 9], 2395843395, 1078501590},
	OrrInk{'32:0', [-2, 22, 17, 22], 3025408556, 3025408556},
	OrrInk{'32:2', [0, 21, 18, 21], 2914902663, 1802594248},
	OrrInk{'32:3', [-2, 21, 16, 21], 1430230370, 3114171690},
	OrrInk{'32:28', [-1, 16, 13, 17], 2151914968, 2558018201},
	OrrInk{'64:0', [-5, 43, 32, 43], 4063024550, 4063024550},
	OrrInk{'64:2', [0, 42, 35, 42], 463953126, 1405641695},
	OrrInk{'64:3', [-5, 42, 31, 42], 1447204199, 891150023},
	OrrInk{'64:28', [-3, 32, 25, 33], 3639583608, 2000318693},
]

const orr_cff2_ink = [
	OrrInk{'16:0', [-1, 11, 8, 11], 4048987166, 3167089512},
	OrrInk{'16:2', [0, 11, 9, 11], 1936394055, 2406173056},
	OrrInk{'16:3', [-1, 11, 8, 11], 674272861, 2194132701},
	OrrInk{'16:28', [0, 8, 7, 9], 14502830, 2095419863},
	OrrInk{'32:0', [-3, 22, 14, 22], 368503243, 1075293804},
	OrrInk{'32:2', [0, 22, 17, 22], 2572887164, 3945487078},
	OrrInk{'32:3', [-3, 22, 14, 22], 3884271506, 25117432},
	OrrInk{'32:28', [-1, 16, 12, 17], 2650074863, 479581067},
	OrrInk{'64:0', [-6, 43, 28, 43], 405205613, 2172354215},
	OrrInk{'64:2', [0, 43, 33, 43], 295898768, 3976557174},
	OrrInk{'64:3', [-6, 43, 28, 43], 394364360, 2487657693},
	OrrInk{'64:28', [-3, 32, 23, 33], 3836540962, 425563411},
]

// Pin (c): exact ink boxes and coverage sums on both sides, with the alpha
// difference bounded by the reference leg's measured mean and fraction.
fn orr_ink_check(label string, raw []u8, conv []u8, want []OrrInk) {
	a := shape.load_font_bytes(raw) or { panic('${label}: original: ${err}') }
	b := shape.load_font_bytes(conv) or { panic('${label}: converted: ${err}') }
	mut k := 0
	for px in [16.0, 32.0, 64.0] {
		for gid in [0, 2, 3, 28] {
			key := '${int(px)}:${gid}'
			assert k < want.len && want[k].key == key, '${label}: case order ${key} vs ${want[k].key}'
			x := a.rasterize(u16(gid), px, 0, 0)
			y := b.rasterize(u16(gid), px, 0, 0)
			box := [x.left, x.top, x.width, x.height]
			assert box == want[k].box, '${label}:${key} box ${box}, want ${want[k].box}'
			assert [y.left, y.top, y.width, y.height] == want[k].box, '${label}:${key} converted box'
			assert orr_sum(x.coverage) == want[k].sum_a, '${label}:${key} original coverage ${orr_sum(x.coverage)}'
			assert orr_sum(y.coverage) == want[k].sum_b, '${label}:${key} converted coverage ${orr_sum(y.coverage)}'
			assert x.coverage.len == y.coverage.len, '${label}:${key} coverage length'
			mut total := 0
			mut over := 0
			for i, av in x.coverage {
				d := int(av) - int(y.coverage[i])
				ad := if d < 0 { -d } else { d }
				total += ad
				if ad > 16 {
					over++
				}
			}
			assert f64(total) / f64(x.coverage.len) <= 20.0, '${label}:${key} mean alpha ${f64(total) / f64(x.coverage.len)}'
			assert f64(over) / f64(x.coverage.len) <= 0.5, '${label}:${key} fraction over 16 ${f64(over) / f64(x.coverage.len)}'
			k++
		}
	}
	assert k == want.len, '${label}: only ${k} of ${want.len} cases compared'
}

fn test_orr_ink_parity_at_three_sizes() {
	pair1 := orr_pair('SourceSans3-Regular.otf') or { return }
	orr_ink_check('cff1', pair1.raw, pair1.conv, orr_cff1_ink)
	pair2 := orr_pair('SourceSans3VF-Upright.otf') or { return }
	orr_ink_check('cff2', pair2.raw, pair2.conv, orr_cff2_ink)
}

// loca unit pins: short offsets are halved, two-byte aligned, and the table
// promotes to long at the first offset past 0x1fffe.
fn test_orr_loca_format_and_padding() {
	mut first := []u8{}
	first << [u8(1), 2, 3]
	mut second := []u8{}
	second << u8(4)
	mut small := [][]u8{}
	small << first
	small << second
	small << []u8{}
	glyf, loca, long := font.build_glyf_loca(small) or { panic(err) }
	assert !long, 'three tiny glyphs took long loca'
	assert glyf == [u8(1), 2, 3, 0, 4, 0], 'odd glyphs were not padded: ${glyf}'
	// Offsets are byte offsets: 3 bytes padded to 4, 1 padded to 2, so the
	// short-form entries store [0, 4, 6, 6] halved.
	assert loca == [u8(0), 0, 0, 2, 0, 3, 0, 3], 'short loca ${loca}'
	big := []u8{len: 0x20000, init: u8(7)}
	mut many := [][]u8{}
	many << big
	many << []u8{}
	_, big_loca, big_long := font.build_glyf_loca(many) or { panic(err) }
	assert big_long, 'a 0x20000-byte glyph did not promote to long loca'
	assert big_loca.len == 12, 'long loca length ${big_loca.len}'
	r := font.new_reader(big_loca)
	assert r.u32_at(4) == 0x20000, 'long loca offset ${r.u32_at(4)}'
}

// Break-fix one: shift one cubic control by one unit. The point pin moves
// from 102 to 103, the exact recorded signature, not a vague "output changed".
fn test_orr_breakfix_control_shift() {
	mut o := orr_bowl()
	// fontTools moves the control from (50, 102) to (49, 103) for a two-unit
	// handle shift: the exact changed point pair is the signature here.
	o.ops[1] = font.CffOp{ kind: .curve_to, pts: [f64(33), 69, 67, 67, 100, 0] }
	got := font.cubic_to_quad(&o, 1.0) or { panic(err) }
	assert got.xs[1] == 49 && got.ys[1] == 103, 'a control shift did not move the recorded point: ${got.xs},${got.ys}'
	assert !orr_eq(&got, OrrPts{'bowl', [0, 50, 100], [0, 102, 0], [1, 0, 1], [2]}), 'the point pin accepted a shifted control'
}

// Break-fix two: nudge one long-loca offset by a byte. The glyph that used to
// start there no longer parses into the recorded outline.
fn test_orr_breakfix_loca_offset() {
	pair := orr_pair('SourceSans3-Regular.otf') or { return }
	conv := pair.conv
	mut bad := conv.clone()
	sfnt := font.parse_sfnt(bad) or { panic(err) }
	loca_off := sfnt.tables[font.tag_loca].offset
	assert loca_off >= 0, 'loca record not found'
	at := loca_off + 2 * 4
	bad[at] += 1
	face := font.new_face(bad) or { panic(err) }
	if _ := face.glyph_outline(2) {
		assert false, 'a shifted loca offset still read the glyph outline'
	}
}

// Refusals: no CFF outlines, CID, an existing TrueType font, and an op with
// the wrong operand count.
fn orr_cid_font() ![]u8 {
	mut top := []u8{}
	// The reader checks the offsets before it names ROS, so give it plausible
	// ones: the refusal must be the CID one, not a missing CharStrings offset.
	font.cff_dict_int(mut top, 100) or { return err }
	top << u8(17)
	font.cff_dict_int(mut top, 1) or { return err }
	font.cff_dict_int(mut top, 101) or { return err }
	top << u8(18)
	font.cff_dict_int(mut top, 102) or { return err }
	top << u8(15)
	for _ in 0 .. 3 {
		font.cff_dict_int(mut top, 0) or { return err }
	}
	top << u8(12)
	top << u8(30) // ROS
	mut table := [u8(1), 0, 4, 1]
	table << font.cff_write_index(['CID'.bytes()]) or { return err }
	table << font.cff_write_index([top]) or { return err }
	table << [u8(0), 0, 0, 0]

	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set(font.tag_head, font.build_head(1000, [4]int{}, false) or { return err }) or { return err }
	b.set(font.tag_hhea, font.build_hhea(0, 0, 0, 1) or { return err }) or { return err }
	b.set(font.tag_maxp, font.build_maxp(1) or { return err }) or { return err }
	b.set(font.tag_hmtx, font.build_hmtx([u16(500)], [i16(0)], 1) or { return err }) or { return err }
	b.set(font.tag_cmap, font.build_cmap4([]font.CmapMapping{}) or { return err }) or { return err }
	b.set(font.tag_name, font.build_name_minimal('CID', 'Regular') or { return err }) or { return err }
	b.set(font.tag_cff, table) or { return err }
	return b.build()
}

fn test_orr_refusals() {
	if _ := font.cff_to_glyf([]u8{}) {
		assert false, 'an empty file converted'
	} else {
		assert err.msg().contains('sfnt'), 'unexpected empty-file refusal: ${err.msg()}'
	}
	ttf := orr_font_path('NotoSansNKo-Regular.ttf') or { return }
	data := os.read_bytes(ttf) or { panic(err) }
	if _ := font.cff_to_glyf(data) {
		assert false, 'a TrueType font converted'
	} else {
		assert err.msg() == 'outline_conv: the font already has TrueType outlines', 'unexpected TTF refusal: ${err.msg()}'
	}
	cid := orr_cid_font() or { panic(err) }
	if _ := font.cff_to_glyf(cid) {
		assert false, 'a CID-keyed font converted'
	} else {
		assert err.msg().contains('CID-keyed'), 'unexpected CID refusal: ${err.msg()}'
	}
	mut bad := font.CffOutline{ ops: [font.CffOp{ kind: .move_to, pts: [f64(1)] }] }
	if _ := font.cubic_to_quad(&bad, 1.0) {
		assert false, 'a move with one operand was accepted'
	} else {
		assert err.msg().contains('move_to has 1 values'), 'unexpected op refusal: ${err.msg()}'
	}
}
