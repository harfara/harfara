module font

import math
import harfara.raster

// CFF2 raster backend: default-instance outlines through the interpreter,
// flattened and filled in-tree. CFF2 has no other path in this tree; glyf
// and CFF1 have their own backend in font/glyph_raster.v.
//
// A glyph draws its CharString at the default instance (non-default
// instancing blends the same outline against the VarStore and is a separate
// slice), scales it to pixels with the caller's subpixel shift, flattens the
// cubics, and fills with the same 4x4-supersampled nonzero-winding rule
// stb_truetype and FreeType fill by, so overlapping contours ink the way
// both references do. Pixels the samples all miss but an edge touches count
// one hit, so subpixel slivers never vanish the way a pure grid lets them. The box is the floor/ceil of the flattened polygons
// in the same left/top convention box_only uses, so measuring and drawing
// agree.

// Cff2Point is one flattened pixel-space point of a CFF2 outline.
struct Cff2Point {
	x f64
	y f64
}

// cff2_flatten_tol is the pixel-space flatness bound: a cubic is subdivided
// until both controls sit within this of the chord. 0.05 keeps the box error
// an order of magnitude below the floor/ceil boundary on every corpus pin,
// and depth 12 terminates hostile curves.
const cff2_flatten_tol = 0.05

// cff2_flatten_cubic appends p3's subdivision: one segment when the controls
// sit within tol of the chord, two halves of recursion otherwise. The same
// adaptive shape as the quad flatteners, one degree up; endpoints land
// exactly on the curve, so the polyline never overshoots it.
fn cff2_flatten_cubic(p0 Cff2Point, p1 Cff2Point, p2 Cff2Point, p3 Cff2Point, tol f64, depth int, mut out []Cff2Point) {
	dx := p3.x - p0.x
	dy := p3.y - p0.y
	len2 := dx * dx + dy * dy
	mut d := 0.0
	if len2 == 0.0 {
		dx1 := p1.x - p0.x
		dy1 := p1.y - p0.y
		dx2 := p2.x - p0.x
		dy2 := p2.y - p0.y
		d = math.sqrt(math.max(dx1 * dx1 + dy1 * dy1, dx2 * dx2 + dy2 * dy2))
	} else {
		len := math.sqrt(len2)
		// Distance of each control from the chord, abs of the cross product
		// over the chord length.
		c1 := math.abs((p1.x - p0.x) * dy - (p1.y - p0.y) * dx) / len
		c2 := math.abs((p2.x - p0.x) * dy - (p2.y - p0.y) * dx) / len
		d = if c1 > c2 { c1 } else { c2 }
	}
	if depth >= 12 || d <= tol {
		out << p3
		return
	}
	// De Casteljau at one half.
	mx1 := (p0.x + p1.x) / 2.0
	my1 := (p0.y + p1.y) / 2.0
	mx2 := (p1.x + p2.x) / 2.0
	my2 := (p1.y + p2.y) / 2.0
	mx3 := (p2.x + p3.x) / 2.0
	my3 := (p2.y + p3.y) / 2.0
	ax := (mx1 + mx2) / 2.0
	ay := (my1 + my2) / 2.0
	bx := (mx2 + mx3) / 2.0
	by := (my2 + my3) / 2.0
	cx := (ax + bx) / 2.0
	cy := (ay + by) / 2.0
	cff2_flatten_cubic(p0, Cff2Point{mx1, my1}, Cff2Point{ax, ay}, Cff2Point{cx, cy},
		tol, depth + 1, mut out)
	cff2_flatten_cubic(Cff2Point{cx, cy}, Cff2Point{bx, by}, Cff2Point{mx3, my3}, p3,
		tol, depth + 1, mut out)
}

// cff2_outline_polys interprets gid's CharString and answers its contours in
// pixel space: scaled by em_px over the face's units, y flipped to point
// down, shifted by the caller's quarter-pixel bins. Curves are flattened;
// lines pass through. Every contour the interpreter closes is one polygon.
fn (c &Cff2) cff2_outline_polys(gid int, scale f64, fx f64, fy f64, blended []f64) ![][]Cff2Point {
	o := c.outline_instanced(gid, blended) or { return err }
	mut polys := [][]Cff2Point{}
	mut cur := []Cff2Point{}
	shift := fn (x f64, y f64, s f64, ox f64, oy f64) Cff2Point {
		return Cff2Point{x * s + ox, -y * s + oy}
	}
	for op in o.ops {
		match op.kind {
			.move_to {
				if cur.len > 0 {
					polys << cur
				}
				cur = [shift(op.pts[0], op.pts[1], scale, fx, fy)]
			}
			.line_to {
				if cur.len == 0 {
					cur << Cff2Point{fx, fy}
				}
				cur << shift(op.pts[0], op.pts[1], scale, fx, fy)
			}
			.curve_to {
				if cur.len == 0 {
					cur << Cff2Point{fx, fy}
				}
				p0 := cur[cur.len - 1]
				p3 := shift(op.pts[4], op.pts[5], scale, fx, fy)
				cff2_flatten_cubic(p0, shift(op.pts[0], op.pts[1], scale, fx, fy),
					shift(op.pts[2], op.pts[3], scale, fx, fy), p3, cff2_flatten_tol,
					0, mut cur)
			}
			.close_path {
				if cur.len > 0 {
					polys << cur
					cur = []Cff2Point{}
				}
			}
		}
	}
	if cur.len > 0 {
		polys << cur
	}
	return polys
}

// cff2_box_of answers the ink box of flattened polygons: floor/ceil in the
// same left/top convention box_only uses. Coverageless, like box_only.
fn cff2_box_of(polys [][]Cff2Point) raster.GlyphBitmap {
	mut first := true
	mut xmin := 0.0
	mut xmax := 0.0
	mut ymin := 0.0
	mut ymax := 0.0
	for poly in polys {
		for p in poly {
			if first {
				xmin = p.x
				xmax = p.x
				ymin = p.y
				ymax = p.y
				first = false
				continue
			}
			if p.x < xmin {
				xmin = p.x
			}
			if p.x > xmax {
				xmax = p.x
			}
			if p.y < ymin {
				ymin = p.y
			}
			if p.y > ymax {
				ymax = p.y
			}
		}
	}
	if first {
		return raster.GlyphBitmap{}
	}
	ix0 := int(math.floor(xmin))
	ix1 := int(math.ceil(xmax))
	iy0 := int(math.floor(ymin))
	iy1 := int(math.ceil(ymax))
	w := ix1 - ix0
	h := iy1 - iy0
	if w <= 0 || h <= 0 || w > 4096 || h > 4096 {
		return raster.GlyphBitmap{}
	}
	return raster.GlyphBitmap{
		width:  w
		height: h
		left:   -ix0
		top:    -iy0
	}
}

// Cff2Edge is one flattened contour segment as four numbers: the flattened
// polygons walked once per raster, instead of once per sample.
struct Cff2Edge {
	x1 f64
	y1 f64
	x2 f64
	y2 f64
}

// cff2_flatten_edges converts flattened polygons to one flat edge array.
// Contours under three points draw nothing under the winding rule, so they
// are dropped here rather than skipped per sample. Edge direction is the
// winding the fill counts, so edges run contour order as walked.
fn cff2_flatten_edges(polys [][]Cff2Point) []Cff2Edge {
	mut out := []Cff2Edge{}
	for poly in polys {
		if poly.len < 3 {
			continue
		}
		mut j := poly.len - 1
		for i in 0 .. poly.len {
			out << Cff2Edge{
				x1: poly[j].x
				y1: poly[j].y
				x2: poly[i].x
				y2: poly[i].y
			}
			j = i
		}
	}
	return out
}

// Cff2Crossing is one edge crossing a sample row: where it crosses, and the
// winding direction it contributes.
struct Cff2Crossing {
	x   f64
	dir int
}

// cff2_sample_offsets is the 4x4 subpixel grid, computed once instead of
// per sample per pixel.
const cff2_sample_offsets = [0.125, 0.375, 0.625, 0.875]

// lb_clip clips the Liang-Barsky interval against one half-plane: the
// segment enters at q/p when p is negative and leaves when p is positive.
// A negative denominator with a negative numerator, or a zero denominator
// with a negative numerator, misses the square outright. Answers whether
// anything survives plus the narrowed interval.
fn lb_clip(p f64, q f64, t0 f64, t1 f64) (bool, f64, f64) {
	mut lo := t0
	mut hi := t1
	if p < 0.0 {
		r := q / p
		if r > hi {
			return false, lo, hi
		}
		if r > lo {
			lo = r
		}
	} else if p > 0.0 {
		r := q / p
		if r < lo {
			return false, lo, hi
		}
		if r < hi {
			hi = r
		}
	} else if q < 0.0 {
		return false, lo, hi
	}
	return true, lo, hi
}

// edge_touches_pixel answers whether the segment passes through the unit
// square at (bx, by): an endpoint inside, or a proper crossing (the clip
// accepts). A touched pixel always carries some ink under analytic coverage,
// so promoting it to one hit matches the references; without this a sliver
// thinner than the sample grid vanishes entirely, which is how a row of
// real ink went missing.
fn edge_touches_pixel(e Cff2Edge, bx f64, by f64) bool {
	if e.x1 >= bx && e.x1 <= bx + 1.0 && e.y1 >= by && e.y1 <= by + 1.0 {
		return true
	}
	if e.x2 >= bx && e.x2 <= bx + 1.0 && e.y2 >= by && e.y2 <= by + 1.0 {
		return true
	}
	mut t0 := 0.0
	mut t1 := 1.0
	dx := e.x2 - e.x1
	dy := e.y2 - e.y1
	mut ok := true
	ok, t0, t1 = lb_clip(-dx, e.x1 - bx, t0, t1)
	if !ok {
		return false
	}
	ok, t0, t1 = lb_clip(dx, bx + 1.0 - e.x1, t0, t1)
	if !ok {
		return false
	}
	ok, t0, t1 = lb_clip(-dy, e.y1 - by, t0, t1)
	if !ok {
		return false
	}
	ok, t0, t1 = lb_clip(dy, by + 1.0 - e.y1, t0, t1)
	if !ok {
		return false
	}
	return t0 <= t1
}

// cff2_fill_into fills the caller's w*h buffer from the flat edge array at
// the shifted origin: buffer pixel (dx, dy) covers the square at
// (ix0+dx, iy0+dy) plus the quarter-pixel sample grid. A sample is ink when
// its ray to the right crosses a nonzero winding of edges, up-edges against
// down-edges: the rule stb_truetype and FreeType fill by, so this backend
// agrees with both on overlapping contours.
//
// Each sample row is swept once. Its crossings are the same expression, in
// the same operand order, the per-sample test used to evaluate, sorted by x;
// walking the row left to right then keeps a running winding sum and
// subtracts a crossing as its x is passed. That sum is exactly what the
// per-sample test computed, so comparisons and coverage are unchanged, but
// the work per row is edges + width instead of edges * width * samples.
//
// A pixel the samples all miss but an edge touches is promoted to one hit:
// analytic coverage never reports zero there, and the promotion is what
// keeps a subpixel sliver from vanishing. The single fill every raster path
// shares, so box and bitmap never disagree on a pixel; the C caller owns the
// buffer, so the writes are unchecked the way render_into writes stb ink.
fn cff2_fill_into(edges []Cff2Edge, ix0 int, iy0 int, out &u8, w int, h int) {
	mut hits := []int{len: w}
	mut touched := []bool{len: w}
	mut crossings := []Cff2Crossing{cap: edges.len}
	mut active := []int{cap: edges.len}
	unsafe {
		for dy in 0 .. h {
			for dx in 0 .. w {
				hits[dx] = 0
			}
			by := f64(iy0 + dy)
			// Edges the row's pixel square can reach at all. An edge outside
			// it contributes no crossing for any of the four sample rows and
			// is rejected by the touch test's bounding check, so filtering
			// here changes no comparison, only how many are made.
			mut na := 0
			for ei, e in edges {
				if (e.y1 < by && e.y2 < by) || (e.y1 > by + 1.0 && e.y2 > by + 1.0) {
					continue
				}
				active[na] = ei
				na++
			}
			for sy in 0 .. 4 {
				py := by + cff2_sample_offsets[sy]
				crossings.clear()
				for ai in 0 .. na {
					e := edges[active[ai]]
					if (e.y2 > py) != (e.y1 > py) {
						crossings << Cff2Crossing{
							x:   (e.x1 - e.x2) * (py - e.y2) / (e.y1 - e.y2) + e.x2
							dir: if e.y2 > e.y1 { 1 } else { -1 }
						}
					}
				}
				// Insertion sort, inline: the crossing list per sample row is
				// short (one per edge spanning it), and a comparator callback
				// per comparison costs more than the sort itself in V.
				for i in 1 .. crossings.len {
					c := crossings[i]
					mut j := i - 1
					for j >= 0 && crossings[j].x > c.x {
						crossings[j + 1] = crossings[j]
						j -= 1
					}
					crossings[j + 1] = c
				}
				mut total := 0
				for c in crossings {
					total += c.dir
				}
				mut p := 0
				for dx in 0 .. w {
					bx := f64(ix0 + dx)
					for sx in 0 .. 4 {
						t := bx + cff2_sample_offsets[sx]
						for p < crossings.len && crossings[p].x <= t {
							total -= crossings[p].dir
							p += 1
						}
						if total != 0 {
							hits[dx]++
						}
					}
				}
			}
			for dx in 0 .. w {
				touched[dx] = false
			}
			// Touch promotion, inverted: walk each edge once over the columns
			// its x range can reach instead of walking every empty pixel over
			// every edge. edge_touches_pixel still decides each pixel, so the
			// answer is the same one the per-pixel scan gave.
			for ai in 0 .. na {
				e := edges[active[ai]]
				xlo := if e.x1 < e.x2 { e.x1 } else { e.x2 }
				xhi := if e.x1 < e.x2 { e.x2 } else { e.x1 }
				d0 := int(math.floor(xlo - f64(ix0))) - 1
				d1 := int(math.floor(xhi - f64(ix0))) + 1
				lo := if d0 < 0 { 0 } else { d0 }
				hi := if d1 >= w { w - 1 } else { d1 }
				for dx in lo .. hi + 1 {
					if !touched[dx] && edge_touches_pixel(e, f64(ix0 + dx), by) {
						touched[dx] = true
					}
				}
			}
			for dx in 0 .. w {
				mut hit := hits[dx]
				if hit == 0 && touched[dx] {
					hit = 1
				}
				out[dy * w + dx] = u8((hit * 255 + 8) / 16)
			}
		}
	}
}

// cff2_fill_bitmap fills the box from the flat edge array.
fn cff2_fill_bitmap(box raster.GlyphBitmap, edges []Cff2Edge) raster.GlyphBitmap {
	if box.is_empty() || edges.len == 0 {
		return raster.GlyphBitmap{}
	}
	mut cov := []u8{len: box.width * box.height}
	unsafe {
		cff2_fill_into(edges, -box.left, -box.top, cov.data, box.width, box.height)
	}
	return raster.GlyphBitmap{
		coverage: cov
		width:    box.width
		height:   box.height
		left:     box.left
		top:      box.top
	}
}

// cff2_blended answers the normalized blend coordinates a CFF2 outline
// instances at: the prepared avar-warped blend when coordinates were stored
// through set_var_coords, else zeros (the default instance). A length that
// does not match the store's axis count also answers zeros: a malformed
// blend renders the default rather than failing the raster, the way corrupt
// outlines rasterize empty.
fn (f &Face) cff2_blended(axis_count int) []f64 {
	if f.var_cache_ready && f.var_cache_blend.len == axis_count {
		return f.var_cache_blend
	}
	return []f64{len: axis_count}
}

// cff2_box answers gid's ink box without rendering, through the interpreter
// and the flattener. Empty when the glyph has no ink or the face has no
// usable CFF2 table.
pub fn (f &Face) cff2_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	c := f.cff2 or { return raster.GlyphBitmap{} }
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	blended := f.cff2_blended(c.var_store.axis_count)
	polys := c.cff2_outline_polys(int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25,
		blended) or {
		return raster.GlyphBitmap{}
	}
	return cff2_box_of(polys)
}

// cff2_bitmap renders gid's outline at em_px and the caller's shift: the
// box from cff2_box with coverage from the same polygons, so measuring and
// drawing agree. The outline instances at the face's prepared blend.
pub fn (f &Face) cff2_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	c := f.cff2 or { return raster.GlyphBitmap{} }
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	blended := f.cff2_blended(c.var_store.axis_count)
	polys := c.cff2_outline_polys(int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25,
		blended) or {
		return raster.GlyphBitmap{}
	}
	return cff2_fill_bitmap(cff2_box_of(polys), cff2_flatten_edges(polys))
}

// cff2_render_into fills the caller's w*h buffer with gid's outline at the
// caller's shift, positioned the way render_into positions stb ink: buffer
// pixel (dx, dy) covers the square at the shifted origin plus (dx, dy).
pub fn (f &Face) cff2_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int) {
	c := f.cff2 or { return }
	if w <= 0 || h <= 0 || em_px <= 0 || f.units_per_em_f <= 0 {
		return
	}
	scale := em_px / f.units_per_em_f
	blended := f.cff2_blended(c.var_store.axis_count)
	polys := c.cff2_outline_polys(int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25,
		blended) or {
		return
	}
	box := cff2_box_of(polys)
	if box.is_empty() {
		return
	}
	cff2_fill_into(cff2_flatten_edges(polys), -box.left, -box.top, out, w, h)
}
