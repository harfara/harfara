module harfara

import harfara.font
import harfara.shape
import os

// Tests for slice 14.4b: `font.instantiate_partial` pins named axes and keeps
// the rest variable, and `font.var_read_avar` reads plain avar 2.0 segment
// maps. Self-contained like build_gvar_test.v: every helper has an ip_ prefix,
// so `v test instancer_partial_test.v` compiles this file alone.
//
// The scratch two-axis font below is wght 300..700/500 plus wdth 75..125/100,
// one real glyph (gid 1) at (100,0),(200,300) with advance 500, and three
// gvar tuples: wght-only (+1), wdth-only (+1) and a wght/wdth interaction.
// Pinning wght at 600 (normalized +0.5) scales the wght-participating tuples
// by 0.5; the interaction tuple is the break-fix: if its deltas were not
// scaled, the point at wdth 125 would be 2 units wide of the recorded value.
// No Python runs at test time.

fn ip_w16(mut out []u8, off int, v u16) {
	out[off] = u8(v >> 8)
	out[off + 1] = u8(v & 0xff)
}

fn ip_w32(mut out []u8, off int, v u32) {
	out[off] = u8((v >> 24) & 0xff)
	out[off + 1] = u8((v >> 16) & 0xff)
	out[off + 2] = u8((v >> 8) & 0xff)
	out[off + 3] = u8(v & 0xff)
}

fn ip_corpus(name string) []u8 {
	for dir in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts'] {
		if dir == '' {
			continue
		}
		path := if dir.ends_with('/') { dir + name } else { dir + '/' + name }
		if os.exists(path) {
			return os.read_bytes(path) or { panic('read ${path}: ${err.msg()}') }
		}
	}
	panic('missing corpus font ${name}')
}

// ip_pack mirrors build_gvar's delta packing: 64-value runs, zero fill when
// every value is zero, signed bytes when they fit, signed words otherwise.
fn ip_pack(vals []i16) []u8 {
	mut out := []u8{}
	mut i := 0
	for i < vals.len {
		n := if vals.len - i < 64 { vals.len - i } else { 64 }
		mut zero := true
		mut byte := true
		for v in vals[i..i + n] {
			if v != 0 {
				zero = false
			}
			if v < -128 || v > 127 {
				byte = false
			}
		}
		if zero {
			out << u8(0x80 | u8(n - 1))
		} else if byte {
			out << u8(n - 1)
			for v in vals[i..i + n] {
				mut x := i64(v)
				if x < 0 {
					x += 256
				}
				out << u8(x & 0xff)
			}
		} else {
			out << u8(0x40 | u8(n - 1))
			for v in vals[i..i + n] {
				mut x := i64(v)
				if x < 0 {
					x += 65536
				}
				out << u8(u16(x) >> 8)
				out << u8(u16(x) & 0xff)
			}
		}
		i += n
	}
	return out
}

struct IpTestTuple {
	peak []i16
	dx   []i16
	dy   []i16
}

// ip_gvar writes a two-axis gvar with one embedded, all-points tuple per entry.
fn ip_gvar(tuples []IpTestTuple) []u8 {
	mut data := []u8{}
	mut offsets := []int{len: 3}
	offsets[0] = 0
	// .notdef is empty; gid 1 carries the tuples.
	offsets[1] = 0
	mut header_size := 4
	for t in tuples {
		header_size += 4 + 2 * 2
	}
	data << u8(0)
	data << u8(u8(tuples.len))
	data << u8(u16(header_size) >> 8)
	data << u8(u16(header_size) & 0xff)
	for t in tuples {
		xb := ip_pack(t.dx)
		yb := ip_pack(t.dy)
		data << u8(u16(xb.len + yb.len) >> 8)
		data << u8(u16(xb.len + yb.len) & 0xff)
		data << u8(0xa0)
		data << u8(0x00) // embedded peak (0x8000), private all-points set (0x2000)
		for v in t.peak {
			data << u8(u16(v) >> 8)
			data << u8(u16(v) & 0xff)
		}
	}
	for t in tuples {
		data << u8(0) // point count 0 = all points
		data << ip_pack(t.dx)
		data << ip_pack(t.dy)
	}
	if data.len % 2 != 0 {
		data << u8(0)
	}
	offsets[2] = data.len
	data_base := 20 + 2 * 3
	mut out := []u8{len: data_base + data.len}
	ip_w16(mut out, 0, 1)
	ip_w16(mut out, 4, 2)
	ip_w32(mut out, 8, u32(data_base))
	ip_w16(mut out, 12, 2)
	ip_w32(mut out, 16, u32(data_base))
	for i, off in offsets {
		ip_w16(mut out, 20 + i * 2, u16(off / 2))
	}
	for i, b in data {
		out[data_base + i] = b
	}
	return out
}

fn ip_tuples() []IpTestTuple {
	return [
		IpTestTuple{
			peak: [i16(0x4000), 0]
			dx:   [i16(10), -20, 4, 5, 30, 0]
			dy:   [i16(7), -3, 0, 0, 0, 0]
		},
		IpTestTuple{
			peak: [i16(0), 0x4000]
			dx:   [i16(6), -6, 0, 0, 12, 0]
			dy:   [i16(0), 0, 0, 0, 0, 0]
		},
		IpTestTuple{
			peak: [i16(0x4000), 0x4000]
			dx:   [i16(4), 4, 0, 0, 8, 0]
			dy:   [i16(2), 2, 0, 0, 0, 0]
		},
	]
}

fn ip_font(gvar []u8) []u8 {
	return ip_font_with_avar(gvar, []u8{})
}

fn ip_font_with_avar(gvar []u8, avar []u8) []u8 {
	axes := [
		font.VariableAxisSpec{ tag: 'wght', minimum: 300, deflt: 500, maximum: 700, flags: 0, name_id: 256 },
		font.VariableAxisSpec{ tag: 'wdth', minimum: 75, deflt: 100, maximum: 125, flags: 0, name_id: 257 },
	]
	fvar := font.build_fvar(axes, []) or { panic('fvar: ${err.msg()}') }
	head := font.build_head(1000, [0, 0, 1000, 1000]!, false) or { panic('head: ${err.msg()}') }
	maxp := font.build_maxp(2) or { panic('maxp: ${err.msg()}') }
	hhea := font.build_hhea(800, -200, 0, 2) or { panic('hhea: ${err.msg()}') }
	hmtx := font.build_hmtx([u16(500), 500], [i16(0), 0], 2) or { panic('hmtx: ${err.msg()}') }
	mut glyf := []u8{len: 10}
	glyf << [
		u8(0),
		1,
		0,
		100,
		0,
		0,
		0,
		200,
		1,
		44,
		0,
		1,
		0,
		0,
		0x37,
		0x13,
		100,
		100,
		0,
		1,
		44,
		0,
	]
	loca := [u8(0), 0, 0, 5, 0, 16]
	name := font.build_name_minimal('IP', 'Regular') or { panic('name: ${err.msg()}') }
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
	b.set('fvar', fvar) or { panic('set fvar: ${err.msg()}') }
	b.set('gvar', gvar) or { panic('set gvar: ${err.msg()}') }
	if avar.len > 0 {
		b.set('avar', avar) or { panic('set avar: ${err.msg()}') }
	}
	return b.build() or { panic('build: ${err.msg()}') }
}

fn ip_points(data []u8) ([]int, []int, int) {
	mut f := shape.load_font_bytes(data) or { panic('load: ${err.msg()}') }
	inst := f.instanced_glyph_points(1) or { panic('points: ${err.msg()}') }
	return inst.xs, inst.ys, inst.advance_dx
}

// ip_set loads a font, sets design coordinates and reads gid 1's instanced
// outline.advance. Used to compare a partial product against its source.
fn ip_at(data []u8, coords []f64) ([]int, []int, int) {
	mut f := shape.load_font_bytes(data) or { panic('load: ${err.msg()}') }
	f.set_var_coords(coords) or { panic('coords: ${err.msg()}') }
	inst := f.instanced_glyph_points(1) or { panic('points: ${err.msg()}') }
	return inst.xs, inst.ys, inst.advance_dx
}

fn test_ipp_scratch_partial() {
	src := ip_font(ip_gvar(ip_tuples()))
	mut orig := shape.load_font_bytes(src) or { panic('load source: ${err.msg()}') }
	assert orig.variable_axes().len == 2, 'source does not have two axes'

	// Pin wght at 600 = normalized +0.5. The result stays variable on wdth.
	out := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 600 }]) or {
		panic('partial: ${err.msg()}')
	}
	mut pf := shape.load_font_bytes(out) or { panic('load partial: ${err.msg()}') }
	assert pf.is_variable(), 'a partial instance with one axis left is not variable'
	left := pf.variable_axes()
	assert left.len == 1 && left[0].tag == 'wdth', 'pin did not drop wght, got ${left}'
	assert left[0].minimum == 75 && left[0].deflt == 100 && left[0].maximum == 125, 'wdth range moved: ${left}'
	sfnt := font.parse_sfnt(out) or { panic('parse partial: ${err.msg()}') }
	assert sfnt.has(font.tag_gvar) && !sfnt.has(font.tag_hvar), 'partial gvar/hvar state moved'

	// At the surviving default (wdth 100) only the wght-only gain tuple acts:
	// base (100,0),(200,300) + [10,-20]*0.5 = (105,-10),(190,303), adv 515.
	xs, ys, adv := ip_points(out)
	assert xs == [105, 190], 'pinned default x is not the halved gain, got ${xs}'
	assert ys == [4, 299], 'pinned default y is not the halved gain, got ${ys}'
	assert adv == 1, 'pinned default advance shift is not 1, got ${adv}'

	// At wdth 125 the interaction tuple must also be halved. Without scaling
	// its deltas the point would land two units wide of the recorded value.
	xs2, ys2, _ := ip_at(out, [125.0])
	assert xs2 == [113, 186], 'wdth 125 x is not the scaled interaction, got ${xs2}'
	assert ys2 == [5, 300], 'wdth 125 y is not the scaled interaction, got ${ys2}'

	// The same coordinate on the source font must agree point for point.
	sx, sy, _ := ip_at(src, [600.0, 125.0])
	assert sx == xs2 && sy == ys2, 'partial response differs from the source instance, got ${sx}/${sy} vs ${xs2}/${ys2}'
}

fn test_ipp_break_fix() {
	src := ip_font(ip_gvar(ip_tuples()))

	// Wrong pin: wght 400 (normalized -0.5) is outside the wght-only tent, so
	// its tuple is dropped and the base outline comes back. If the pin value
	// were ignored, the outline would still carry the +0.5-scaled delta.
	lo := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 400 }]) or {
		panic('partial 400: ${err.msg()}')
	}
	xs, ys, adv := ip_points(lo)
	assert xs == [100, 200] && ys == [0, 300], 'wrong pin kept a gvar delta, got ${xs}/${ys}'
	assert adv == 0, 'wrong pin kept an advance delta, got ${adv}'

	// Pinning wdth instead leaves wght variable and the two fonts respond on
	// different axes; checking the surviving tag catches a swapped pin map.
	wd := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wdth', coord: 125 }]) or {
		panic('partial wdth: ${err.msg()}')
	}
	mut wf := shape.load_font_bytes(wd) or { panic('load wdth: ${err.msg()}') }
	wl := wf.variable_axes()
	assert wl.len == 1 && wl[0].tag == 'wght', 'wrong axis survived the pin, got ${wl}'
	wx, wy, _ := ip_at(wd, [700.0])
	ox, oy, _ := ip_at(src, [700.0, 125.0])
	assert wx == ox && wy == oy, 'wdth pin response differs from source, got ${wx}/${wy} vs ${ox}/${oy}'
}

fn test_ipp_firacode_all_pinned() {
	src := ip_corpus('FiraCode-Variable.ttf')
	st := font.instantiate_static(src, [f64(700)]) or { panic('static: ${err.msg()}') }
	pa := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 700 }]) or {
		panic('partial: ${err.msg()}')
	}
	assert pa == st, 'all-axes-pinned partial is not byte-identical to instantiate_static'
	mut f := shape.load_font_bytes(pa) or { panic('load pinned: ${err.msg()}') }
	assert !f.is_variable(), 'a fully pinned product still reports as variable'
}

fn test_ipp_corpus_multi_axis() {
	src := ip_corpus('NotoSansArmenian-Variable.ttf')
	out := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 700 }]) or {
		panic('partial: ${err.msg()}')
	}
	mut pf := shape.load_font_bytes(out) or { panic('load partial: ${err.msg()}') }
	assert pf.is_variable(), 'partial corpus font is not variable'
	axes := pf.variable_axes()
	assert axes.len == 1 && axes[0].tag == 'wdth', 'wght pin did not leave only wdth: ${axes}'
	assert axes[0].minimum == 62.5 && axes[0].deflt == 100 && axes[0].maximum == 100, 'wdth range moved: ${axes}'

	// Outlines must agree with the source at (wght 700, wdth X) for several
	// glyphs and both ends of the surviving axis. Advances are compared at the
	// default only: the source prefers HVAR (which the partial drops), while
	// the product derives the shift from gvar phantom points.
	// gids 32 and 79 are composites in this font: their gvar deltas name
	// components, so they also pin the composite width of the rebuilt gvar.
	for gid in [u16(1), 2, 5, 20, 32, 45, 79] {
		for wdth in [f64(62.5), 81.25, 100] {
			mut of := shape.load_font_bytes(src) or { panic('load orig: ${err.msg()}') }
			of.set_var_coords([700.0, wdth]) or { panic('orig coords: ${err.msg()}') }
			o := of.instanced_glyph_points(gid) or { panic('orig points: ${err.msg()}') }
			mut nf := shape.load_font_bytes(out) or { panic('load new: ${err.msg()}') }
			nf.set_var_coords([wdth]) or { panic('new coords: ${err.msg()}') }
			n := nf.instanced_glyph_points(gid) or { panic('new points: ${err.msg()}') }
			assert o.xs == n.xs && o.ys == n.ys, 'gid ${gid} wdth ${wdth} outline differs: ${o.xs}/${o.ys} vs ${n.xs}/${n.ys}'
		}
	}
}

fn test_ipp_refusals() {
	src := ip_font(ip_gvar(ip_tuples()))
	if _ := font.instantiate_partial(src, [font.AxisLimit{ tag: 'opsz', coord: 12 }]) {
		assert false, 'an unknown axis was accepted'
	}
	if _ := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 900 }]) {
		assert false, 'an out-of-range coordinate was accepted'
	}
	if _ := font.instantiate_partial(src, [
		font.AxisLimit{ tag: 'wght', coord: 600 }
		font.AxisLimit{ tag: 'wght', coord: 500 },
	]) {
		assert false, 'a duplicate pin was accepted'
	}
}

// ip_avar2 builds a minimal version-2 avar: one plain segment map, then zero
// cross-axis offsets. The segment map is non-identity so a read can be pinned.
fn ip_avar2() []u8 {
	// version 0x00020000, reserved 0, axisCount 1, one two-pair segment map
	// ((0,0), (1.0,0.5)), then zero cross-axis offsets.
	mut out := []u8{}
	for b in [u8(0), 2, 0, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 0, 0x40, 0, 0x20, 0] {
		out << b
	}
	for _ in 0 .. 8 {
		out << u8(0)
	}
	return out
}

fn test_ipp_avar2_read() {
	av := ip_avar2()
	assert av.len == 26, 'fixture is ${av.len} bytes, want 18 header+map + 8 tail'
	segs := font.var_read_avar(av, 1) or { panic('avar2 read: ${err.msg()}') }
	assert segs.len == 1 && segs[0].len == 2, 'avar2 segment map not read: ${segs}'
	assert segs[0][0].from == 0.0 && segs[0][0].to == 0.0, 'first F2DOT14 pair moved: ${segs[0][0]}'
	assert segs[0][1].from == 1.0 && segs[0][1].to == 0.5, 'second F2DOT14 pair moved: ${segs[0][1]}'
	// var_apply_avar is the read path callers use: an exact mapping answers
	// its `to`, and a value between two mappings interpolates linearly.
	at_map := font.var_apply_avar(segs, [f64(1.0)])
	assert at_map.len == 1 && at_map[0] == 0.5, 'avar2 exact mapping warped to ${at_map}'
	between := font.var_apply_avar(segs, [f64(0.5)])
	assert between.len == 1 && between[0] == 0.25, 'avar2 interpolation warped to ${between}'

	// A cross-axis avar2 store is refused instead of silently read as a v1 map.
	mut cross := av.clone()
	cross[18] = 1
	if _ := font.var_read_avar(cross, 1) {
		assert false, 'avar2 with a cross-axis store was read'
	}
	// A v2 map whose axis count disagrees with fvar is refused as v1 is.
	if _ := font.var_read_avar(av, 2) {
		assert false, 'avar2 with wrong axis count was read'
	}
	// A still unknown version stays unknown.
	mut bad := av.clone()
	bad[0] = 0
	bad[1] = 3
	if _ := font.var_read_avar(bad, 1) {
		assert false, 'avar version 3.0 was read'
	}
}

// ip_avar2_two is a two-axis v2 table: wght warps 1.0 to 0.5, wdth is an
// identity map. Both cross-axis offsets are zero, so it is a plain per-axis
// warp the instancer can reduce.
fn ip_avar2_two() []u8 {
	mut out := []u8{}
	for b in [
		u8(0),
		2,
		0,
		0, // version 2.0
		0,
		0,
		0,
		2, // reserved, axisCount 2
		0,
		2,
		0,
		0,
		0,
		0,
		0x40,
		0,
		0x20,
		0, // wght: (0,0), (1,0.5)
		0,
		2,
		0xc0,
		0,
		0xc0,
		0,
		0x40,
		0,
		0x40,
		0, // wdth: (-1,-1), (1,1)
	] {
		out << b
	}
	for _ in 0 .. 8 {
		out << u8(0)
	}
	return out
}

fn test_ipp_avar2_partial() {
	src := ip_font_with_avar(ip_gvar(ip_tuples()), ip_avar2_two())
	// wght 700 normalizes to 1.0, which avar2 maps to 0.5: scaled deltas are
	// exact halves, so the source and the instanced product round identically.
	out := font.instantiate_partial(src, [font.AxisLimit{ tag: 'wght', coord: 700 }]) or {
		panic('avar2 partial: ${err.msg()}')
	}
	sfnt := font.parse_sfnt(out) or { panic('parse: ${err.msg()}') }
	nav := sfnt.table_data(font.tag_avar)
	assert nav.len > 0, 'an avar2 source lost its avar on pinning'
	assert int(nav[0]) * 256 + int(nav[1]) == 2, 'reduced avar is not version 2'
	segs := font.var_read_avar(nav, 1) or { panic('reduced avar2 read: ${err.msg()}') }
	assert segs.len == 1 && segs[0].len == 2, 'the wrong avar2 segment map survived: ${segs}'
	assert segs[0][0].from == -1.0 && segs[0][1].to == 1.0, 'wdth warp was replaced by wght: ${segs[0]}'

	// The pin is warped through avar2 (wght 700 -> normalized 0.5), so the
	// product must agree with the source at (wght 700, wdth 125) exactly.
	mut pf := shape.load_font_bytes(out) or { panic('load: ${err.msg()}') }
	axes := pf.variable_axes()
	assert axes.len == 1 && axes[0].tag == 'wdth', 'avar2 pin left the wrong axis: ${axes}'
	px, py, _ := ip_at(out, [125.0])
	sx, sy, _ := ip_at(src, [700.0, 125.0])
	assert px == sx && py == sy, 'avar2 partial differs from the source instance: ${px}/${py} vs ${sx}/${sy}'
}
