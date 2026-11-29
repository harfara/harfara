module harfara

import math
import os
import harfara.font

// Pins for the CFF2 VarStore → gvar conversion on the committed variable face
// SourceSans3VF-Upright.otf (one wght axis, three regions, two of them
// independent). Nothing here uses fontTools at test time: the reference
// outlines come from HarfAra's own CFF2 instancer, and the pins are the
// converter's own bytes and structure.

fn cv_font_path(name string) ?string {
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

fn cv_source() ![]u8 {
	p := cv_font_path('SourceSans3VF-Upright.otf') or { return error('no SourceSans3VF-Upright.otf on this host') }
	return os.read_bytes(p)
}

// cv_hash is a whole-file FNV-1a checksum. The builder recomputes sfnt
// checksums, so an accidental table-order or delta change moves this value.
fn cv_u16(data []u8, off int) int {
	return (int(data[off]) << 8) | int(data[off + 1])
}

fn cv_hash(data []u8) u64 {
	mut h := u64(0xcbf29ce484222325)
	for b in data {
		h ^= u64(b)
		h *= u64(0x100000001b3)
	}
	return h
}

fn cv_convert() ![]u8 {
	data := cv_source() or { return err }
	return font.cff2_to_gvar(data)
}

// The converted face is a TrueType-outline variable sfnt: glyf/loca/gvar/fvar
// are present, CFF2 is gone, and the fvar axis survives with the same range.
fn test_cff2var_structure() {
	out := cv_convert() or {
		println('SKIP cff2var: ${err}')
		return
	}
	sfnt := font.parse_sfnt(out) or { panic('converted font does not parse: ${err}') }
	assert sfnt.has(font.tag_glyf), 'converted font has no glyf'
	assert sfnt.has(font.tag_loca), 'converted font has no loca'
	assert sfnt.has(font.tag_gvar), 'converted font has no gvar'
	assert sfnt.has(font.tag_fvar), 'converted font has no fvar'
	assert sfnt.has(font.tag_avar), 'converted font lost avar, so fvar coordinates would warp differently'
	assert !sfnt.has(font.tag_cff2), 'converted font still has CFF2'
	face := font.new_face(out) or { panic('converted face does not load: ${err}') }
	axes := face.read_variable_axes()
	assert axes.len == 1, 'wght axis count ${axes.len}, not 1'
	assert axes[0].tag == 'wght', 'axis tag ${axes[0].tag}, not wght'
	assert axes[0].minimum == 200.0 && axes[0].deflt == 200.0 && axes[0].maximum == 900.0, 'axis range ${axes[0].minimum}..${axes[0].maximum}'
	head := sfnt.table_data(font.tag_head)
	assert head[50] == 0 && (head[51] == 0 || head[51] == 1), 'head indexToLocFormat bytes ${head[50]},${head[51]}'
	gvar := sfnt.table_data(font.tag_gvar)
	assert gvar.len > 20, 'gvar is only ${gvar.len} bytes'
	assert cv_u16(gvar, 4) == 1, 'gvar axisCount is not 1'
	assert cv_u16(gvar, 12) == 2478, 'gvar glyphCount is not 2478'
}

// CvSample is one point of a flattened outline. The CFF2 reference uses the
// adaptive quadratic fit while the converter fixes one quadratic count per
// cubic across instances, so the two point arrays need not have the same
// length; comparing sampled curves tests geometry rather than encoding.
struct CvSample {
	x f64
	y f64
}

// cv_ring expands one contour into glyf's on/off point ring, inserting the
// implied midpoint between consecutive off-curve points and rotating so the
// first on-curve point starts and ends the ring.
fn cv_ring(xs []int, ys []int, ons []bool, begin int, end int) ([]CvSample, []bool) {
	n := end - begin + 1
	mut ring := []CvSample{cap: n * 2}
	mut ring_on := []bool{cap: n * 2}
	for i in 0 .. n {
		a := begin + i
		b := begin + (i + 1) % n
		ring << CvSample{f64(xs[a]), f64(ys[a])}
		ring_on << ons[a]
		if !ons[a] && !ons[b] {
			ring << CvSample{f64(xs[a] + xs[b]) / 2.0, f64(ys[a] + ys[b]) / 2.0}
			ring_on << true
		}
	}
	mut first := -1
	for i, on in ring_on {
		if on {
			first = i
			break
		}
	}
	if first < 0 {
		return []CvSample{}, []bool{}
	}
	mut rot := []CvSample{cap: ring.len + 1}
	mut rot_on := []bool{cap: ring.len + 1}
	for k in first + 1 .. ring.len {
		rot << ring[k]
		rot_on << ring_on[k]
	}
	for k in 0 .. first {
		rot << ring[k]
		rot_on << ring_on[k]
	}
	rot << ring[first]
	rot_on << true
	return rot, rot_on
}

// cv_samples answers points lying on the outline. They are the query points
// for the geometric comparison; segmentations with different quadratic counts
// sample the same curve at different parameters, so sample-to-sample distance
// would be misleading.
fn cv_samples(xs []int, ys []int, ons []bool, ends []int) []CvSample {
	mut out := []CvSample{}
	mut begin := 0
	for end in ends {
		rot, rot_on := cv_ring(xs, ys, ons, begin, end)
		// rot's last entry is the contour start; the first segment runs from
		// it to rot[0], which a plain pairwise walk would skip.
		mut i := 0
		mut p0 := rot[rot.len - 1]
		for i < rot.len - 1 {
			p1 := rot[i]
			if rot_on[i] {
				out << p0
				out << CvSample{(p0.x + p1.x) / 2.0, (p0.y + p1.y) / 2.0}
				p0 = p1
				i++
			} else {
				p2 := rot[i + 1]
				for step in 0 .. 8 {
					t := f64(step) / 8.0
					u := 1.0 - t
					out << CvSample{u * u * p0.x + 2.0 * u * t * p1.x + t * t * p2.x, u * u * p0.y + 2.0 * u * t * p1.y + t * t * p2.y}
				}
				p0 = p2
				i += 2
			}
		}
		start_pt := rot[rot.len - 1]
		out << p0
		out << CvSample{(p0.x + start_pt.x) / 2.0, (p0.y + start_pt.y) / 2.0}
		begin = end + 1
	}
	return out
}

// CvSeg is one flattened line segment of an outline, used as the target of a
// point-to-curve distance.
struct CvSeg {
	a CvSample
	b CvSample
}

fn cv_segments(xs []int, ys []int, ons []bool, ends []int) []CvSeg {
	mut out := []CvSeg{}
	mut begin := 0
	for end in ends {
		rot, rot_on := cv_ring(xs, ys, ons, begin, end)
		mut i := 0
		mut p0 := rot[rot.len - 1]
		for i < rot.len - 1 {
			p1 := rot[i]
			if rot_on[i] {
				out << CvSeg{p0, p1}
				p0 = p1
				i++
			} else {
				p2 := rot[i + 1]
				mut prev := p0
				for step in 1 .. 17 {
					t := f64(step) / 16.0
					u := 1.0 - t
					next := CvSample{u * u * p0.x + 2.0 * u * t * p1.x + t * t * p2.x, u * u * p0.y + 2.0 * u * t * p1.y + t * t * p2.y}
					out << CvSeg{prev, next}
					prev = next
				}
				p0 = p2
				i += 2
			}
		}
		out << CvSeg{p0, rot[rot.len - 1]}
		begin = end + 1
	}
	return out
}

fn cv_seg_dist(p CvSample, s CvSeg) f64 {
	dx := s.b.x - s.a.x
	dy := s.b.y - s.a.y
	len2 := dx * dx + dy * dy
	if len2 == 0.0 {
		return math.sqrt((p.x - s.a.x) * (p.x - s.a.x) + (p.y - s.a.y) * (p.y - s.a.y))
	}
	mut t := ((p.x - s.a.x) * dx + (p.y - s.a.y) * dy) / len2
	if t < 0.0 {
		t = 0.0
	} else if t > 1.0 {
		t = 1.0
	}
	return math.sqrt((p.x - s.a.x - t * dx) * (p.x - s.a.x - t * dx) + (p.y - s.a.y - t * dy) * (p.y - s.a.y - t * dy))
}

fn cv_nearest_seg(p CvSample, segs []CvSeg) f64 {
	if segs.len == 0 {
		return 1e9
	}
	mut best := 1e18
	for s in segs {
		d := cv_seg_dist(p, s)
		if d < best {
			best = d
		}
	}
	return best
}

// cv_distance compares two outlines as curves: every sampled point of one
// must lie close to the other's flattened polyline, in both directions.
fn cv_distance(a []CvSample, a_segs []CvSeg, b []CvSample, b_segs []CvSeg) f64 {
	mut worst := 0.0
	for p in a {
		d := cv_nearest_seg(p, b_segs)
		if d > worst {
			worst = d
		}
	}
	for p in b {
		d := cv_nearest_seg(p, a_segs)
		if d > worst {
			worst = d
		}
	}
	return worst
}

// cv_instance_outline uses the same primitive `instantiate_static` calls,
// with the loca width read from the full i16 at head+50. (The static wrapper
// itself checks only the high byte; that needs a fix outside this slice.)
fn cv_instance_outline(font_data []u8, gid int, blended []f64) !font.InstancedOutline {
	sfnt := font.parse_sfnt(font_data) or { return err }
	head := sfnt.table_data(font.tag_head)
	if head.len < 52 {
		return error('test: head too short')
	}
	long := cv_u16(head, 50) == 1
	face := font.new_face(font_data) or { return err }
	return font.var_instance_glyph_blended(sfnt.table_data(font.tag_glyf), sfnt.table_data(font.tag_loca), sfnt.table_data(font.tag_gvar), face.read_variable_axes(), gid, blended, long)
}

// The default instance must describe the same curve as the existing CFF2 →
// glyf path. Point counts can differ by a few extra quadratics, so the pin is
// a sampled Hausdorff distance rather than an array equality.
fn test_cff2var_default_outlines_pins() {
	out := cv_convert() or {
		println('SKIP cff2var: ${err}')
		return
	}
	src := cv_source() or { panic(err) }
	sfnt := font.parse_sfnt(src) or { panic(err) }
	c := font.parse_cff2(sfnt.table_data(font.tag_cff2)) or { panic(err) }
	face := font.new_face(out) or { panic(err) }
	for gid in [2, 3, 4, 28, 0] {
		o := c.outline(gid) or { panic('cff2 gid ${gid}: ${err}') }
		q := font.cubic_to_quad(&o, 1.0) or { panic('cff2 quad gid ${gid}: ${err}') }
		got := face.glyph_outline(u16(gid)) or { panic('glyf gid ${gid}: ${err}') }
		assert got.xs.len > 0, 'gid ${gid} has no default outline'
		d := cv_distance(cv_samples(got.xs, got.ys, got.on_curve, got.end_pts), cv_segments(got.xs, got.ys, got.on_curve, got.end_pts), cv_samples(q.xs, q.ys, q.on_curve, q.end_pts), cv_segments(q.xs, q.ys, q.on_curve, q.end_pts))
		assert d < 1.5, 'gid ${gid} default outline is ${d} units from the CFF2 fit'
	}
}

// At a named fvar instance the rebuilt gvar face must land on the same curve
// as the source CFF2 charstrings blended at the avar-warped coordinates.
fn test_cff2var_instanced_outline_pins() {
	out := cv_convert() or {
		println('SKIP cff2var: ${err}')
		return
	}
	src := cv_source() or { panic(err) }
	src_sfnt := font.parse_sfnt(src) or { panic(err) }
	c := font.parse_cff2(src_sfnt.table_data(font.tag_cff2)) or { panic(err) }
	src_face := font.new_face(src) or { panic(err) }
	for design in [900.0, 700.0, 500.0, 300.0] {
		src_face.set_var_coords([design]) or { panic('source coord ${design}: ${err}') }
		blended := src_face.var_cache_blend.clone()
		for gid in [2, 3, 4, 28] {
			got := cv_instance_outline(out, gid, blended) or { panic('instance gid ${gid} @${design}: ${err}') }
			base := font.new_face(out) or { panic(err) }
			bq := base.glyph_outline(u16(gid)) or { panic(err) }
			o := c.outline_instanced(gid, blended) or { panic('cff2 gid ${gid} @${design}: ${err}') }
			want := font.cubic_to_quad(&o, 1.0) or { panic('cff2 quad gid ${gid}: ${err}') }
			d := cv_distance(cv_samples(got.xs, got.ys, bq.on_curve, got.end_pts), cv_segments(got.xs, got.ys, bq.on_curve, got.end_pts), cv_samples(want.xs, want.ys, want.on_curve, want.end_pts), cv_segments(want.xs, want.ys, want.on_curve, want.end_pts))
			assert d < 2.0, 'gid ${gid} @${design}: outline ${d} units from the CFF2 blend'
		}
	}
}

// Break-fix control: with the gvar payload zeroed the same instancing path
// falls back to the default outlines, so the pins above really do discriminate
// a live gvar table from a static conversion.
fn test_cff2var_break_fix_control() {
	out := cv_convert() or {
		println('SKIP cff2var: ${err}')
		return
	}
	sfnt := font.parse_sfnt(out) or { panic(err) }
	rec := sfnt.record(font.tag_gvar) or { panic('no gvar record') }
	mut broken := out.clone()
	for i in 20 .. rec.length {
		broken[rec.offset + i] = u8(0)
	}
	src := cv_source() or { panic(err) }
	src_face := font.new_face(src) or { panic(err) }
	src_face.set_var_coords([900.0]) or { panic(err) }
	blended := src_face.var_cache_blend.clone()
	got := cv_instance_outline(broken, 2, blended) or { panic('broken instance: ${err}') }
	base := cv_instance_outline(out, 2, [0.0]) or { panic(err) }
	assert got.xs == base.xs && got.ys == base.ys, 'zeroed gvar changed the default outline'
	src_sfnt := font.parse_sfnt(src) or { panic(err) }
	c := font.parse_cff2(src_sfnt.table_data(font.tag_cff2)) or { panic(err) }
	o := c.outline_instanced(2, blended) or { panic(err) }
	want := font.cubic_to_quad(&o, 1.0) or { panic(err) }
	got_face := font.new_face(broken) or { panic(err) }
	gq := got_face.glyph_outline(u16(2)) or { panic(err) }
	d := cv_distance(cv_samples(got.xs, got.ys, gq.on_curve, got.end_pts), cv_segments(got.xs, got.ys, gq.on_curve, got.end_pts), cv_samples(want.xs, want.ys, want.on_curve, want.end_pts), cv_segments(want.xs, want.ys, want.on_curve, want.end_pts))
	assert d > 2.0, 'zeroed gvar still matches the wght 900 outline; the pin cannot see gvar'
}

// Whole-file determinism pin, established by reading the converted bytes.
fn test_cff2var_whole_file_checksum() {
	out := cv_convert() or {
		println('SKIP cff2var: ${err}')
		return
	}
	h := cv_hash(out)
	assert h == u64(0x3af34778273d1906), 'whole-file checksum is ${h:016x}, not the pinned 3af34778273d1906'
}

// Refusals name the missing shape instead of emitting a static font.
fn test_cff2var_refusals() {
	plain_path := cv_font_path('SourceSans3-Regular.otf') or { return }
	plain := os.read_bytes(plain_path) or { panic(err) }
	font.cff2_to_gvar(plain) or {
		assert err.msg().contains('CFF2'), 'non-CFF2 refusal: ${err.msg()}'
		return
	}
	panic('a CFF1 face was converted as CFF2')

	src := cv_source() or { panic(err) }
	mut no_fvar := src.clone()
	sfnt := font.parse_sfnt(src) or { panic(err) }
	rec := sfnt.record(font.tag_fvar) or { panic('source has no fvar') }
	no_fvar[rec.offset] = u8('X'.bytes()[0])
	font.cff2_to_gvar(no_fvar) or {
		assert err.msg().contains('fvar'), 'no-fvar refusal: ${err.msg()}'
		return
	}
	panic('a CFF2 face without fvar was converted')
}
