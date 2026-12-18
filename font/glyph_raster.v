module font

import math
import harfara.raster

// Default raster backend: glyf and CFF1 outlines, flattened and filled
// in-tree. stb_truetype used to serve these two formats; this file is the
// path render_into, rasterize_glyph and box_only take for them now. CFF2
// and instanced outlines keep their own backends.
//
// The box is the floor/ceil of the font's own measurements and the fill is
// the same 4x4-supersampled nonzero-winding rule the CFF2 backend uses, with
// the same touch rule for subpixel slivers, shared through scaled_box,
// cff2_flatten_edges and cff2_fill_into, so measuring and drawing agree the
// way the box-agreement sweep asserts.
// Charstring space is design units in both CFF revisions (the standard
// 0.001 FontMatrix on a 1000-upm face), so the scale is em_px over the
// face's units exactly the way the CFF2 backend scales.

// glyf_outline_polys flattens gid's TrueType outline into pixel-space
// polygons: y down, pen at the origin, the caller's quarter-pixel shift
// applied. The outline converts through quad_to_cubic first, so TrueType
// curves flatten through the same cubic the CFF backend uses; a glyph and
// its converted twin walk the same subdivision. Contours resolve through
// glyph_outline, so composites arrive already flattened with their
// transforms applied. Empty when the glyph has no ink. Outlines the
// converter refuses fall back to the direct quad flattener rather than
// refusing a drawable glyph.
fn (f &Face) glyf_outline_polys(gid u16, scale f64, fx f64, fy f64) ![][]Cff2Point {
	o := f.glyph_outline(gid) or { return err }
	ops := quad_to_cubic(&o) or {
		return f.glyf_quad_polys(&o, scale, fx, fy)
	}
	return cff_outline_polys_from_ops(ops, scale, fx, fy)
}

// glyf_quad_polys flattens the hard way: the direct quad walk the backend
// used before conversion went through quad_to_cubic. Only outlines
// quad_to_cubic refuses ever reach here, so this path never sets a pin;
// it exists so a drawable glyph stays drawable.
fn (f &Face) glyf_quad_polys(o &GlyfOutline, scale f64, fx f64, fy f64) [][]Cff2Point {
	mut polys := [][]Cff2Point{cap: o.end_pts.len}
	mut s := 0
	for _, e in o.end_pts {
		flat := var_flatten_contour(o.xs, o.ys, o.on_curve, s, e, 1.0)
		mut poly := []Cff2Point{cap: flat.len}
		for p in flat {
			poly << Cff2Point{
				x: p.x * scale + fx
				y: -p.y * scale + fy
			}
		}
		// Drop degenerate polygons; they contribute no crossings.
		if poly.len >= 3 {
			polys << poly
		}
		s = e + 1
	}
	return polys
}

// cff_outline_polys_from_ops interprets already-built charstring ops and
// answers their contours in pixel space: scaled by em_px over the face's
// units, y flipped to point down, shifted by the caller's quarter-pixel
// bins. Curves flatten through the shared cubic; lines pass through. Every
// contour the interpreter closes is one polygon. Both the CFF interpreter's
// output and converted TrueType outlines (via quad_to_cubic, which rounds
// the same way the charstring writer does) flow through here, so a glyph
// and its converted twin flatten identically.
fn cff_outline_polys_from_ops(ops []CffOp, scale f64, fx f64, fy f64) [][]Cff2Point {
	mut polys := [][]Cff2Point{}
	mut cur := []Cff2Point{}
	shift := fn (x f64, y f64, s f64, ox f64, oy f64) Cff2Point {
		return Cff2Point{x * s + ox, -y * s + oy}
	}
	for op in ops {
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

// cff1_outline_polys interprets gid's CFF charstring and answers its
// contours in pixel space through the shared op walk.
fn cff1_outline_polys(c &Cff, gid int, scale f64, fx f64, fy f64) ![][]Cff2Point {
	o := c.outline(gid) or { return err }
	return cff_outline_polys_from_ops(o.ops, scale, fx, fy)
}

// scaled_box answers the ink box for design-space bounds x0/y0/x1/y1: scaled
// with the caller's shift, y flipped to point down, floor/ceil in the same
// left/top convention box_only uses. The bounds come from the font's own
// measurements (the glyf header, the charstring points) rather than from the
// flattened polygons, the way the reference rasterizer sizes its bitmaps,
// so a loose header still measures what the reference measures.
fn scaled_box(x0 f64, y0 f64, x1 f64, y1 f64, scale f64, fx f64, fy f64) raster.GlyphBitmap {
	ix0 := int(math.floor(x0 * scale + fx))
	ix1 := int(math.ceil(x1 * scale + fx))
	iy0 := int(math.floor(-y1 * scale + fy))
	iy1 := int(math.ceil(-y0 * scale + fy))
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

// glyf_header_box answers the box the reference rasterizer reports for a
// TrueType glyph: the floor/ceil of the outline header's ink box, never of
// the flattened curves. The header covers composites whole, and an empty
// loca range, missing tables or a range running outside glyf is an empty
// box rather than a corrupt read.
fn (f &Face) glyf_header_box(gid int, scale f64, fx f64, fy f64) raster.GlyphBitmap {
	if !f.sfnt.has(tag_glyf) || !f.sfnt.has(tag_loca) {
		return raster.GlyphBitmap{}
	}
	glyf := f.sfnt.table_data(tag_glyf)
	loca := f.sfnt.table_data(tag_loca)
	start, stop := glyf_loca_range(loca, f.loca_is_long(), gid, f.num_glyphs) or {
		return raster.GlyphBitmap{}
	}
	if start == stop || start < 0 || stop > glyf.len || start + 10 > glyf.len {
		return raster.GlyphBitmap{}
	}
	r := new_reader(glyf)
	x0 := f64(r.i16_at(start + 2))
	y0 := f64(r.i16_at(start + 4))
	x1 := f64(r.i16_at(start + 6))
	y1 := f64(r.i16_at(start + 8))
	return scaled_box(x0, y0, x1, y1, scale, fx, fy)
}

// cff1_charstring_box answers the box the reference rasterizer reports for
// a CFF glyph: the floor/ceil of the charstring points, endpoints and curve
// controls alike, each truncated toward zero the way the reference truncates
// its running position. Controls can reach past the curve they shape, so
// these bounds are looser than the flattened polygons; measuring what the
// reference measures is what keeps the box and the pinned sizes agreeing.
fn cff1_charstring_box(c &Cff, gid int, scale f64, fx f64, fy f64) raster.GlyphBitmap {
	o := c.outline(gid) or { return raster.GlyphBitmap{} }
	mut started := false
	mut xmin, xmax, ymin, ymax := 0, 0, 0, 0
	for op in o.ops {
		mut k := 0
		for k + 1 < op.pts.len {
			x := int(op.pts[k])
			y := int(op.pts[k + 1])
			if !started {
				xmin, xmax, ymin, ymax = x, x, y, y
				started = true
			} else {
				if x < xmin {
					xmin = x
				}
				if x > xmax {
					xmax = x
				}
				if y < ymin {
					ymin = y
				}
				if y > ymax {
					ymax = y
				}
			}
			k += 2
		}
	}
	if !started {
		return raster.GlyphBitmap{}
	}
	return scaled_box(f64(xmin), f64(ymin), f64(xmax), f64(ymax), scale, fx, fy)
}

// glyf_box answers gid's ink box without rendering: the outline header's
// box, scaled, in the same left/top convention box_only uses. Coverageless,
// like box_only.
pub fn (f &Face) glyf_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	return f.glyf_header_box(int(gid), em_px / f.units_per_em_f, f64(sub_x) * 0.25,
		f64(sub_y) * 0.25)
}

// cff1_box answers gid's ink box without rendering: the charstring points'
// box, scaled, in the same left/top convention box_only uses. Coverageless,
// like box_only.
pub fn (f &Face) cff1_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	c := f.cff or { return raster.GlyphBitmap{} }
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	return cff1_charstring_box(c, int(gid), em_px / f.units_per_em_f, f64(sub_x) * 0.25,
		f64(sub_y) * 0.25)
}

// fill_box fills the caller's zeroed w*h buffer from the flat edge array at
// the shifted origin: buffer pixel (dx, dy) covers the square at
// (ix0+dx, iy0+dy). The box comes from the font's own measurements, which
// can be looser than the flattened polygons; the fill only inks the
// polygons, so the padding stays zero the way the reference leaves it.
fn fill_box(box raster.GlyphBitmap, edges []Cff2Edge, mut cov []u8) {
	if box.is_empty() || cov.len < box.width * box.height {
		return
	}
	unsafe {
		cff2_fill_into(edges, -box.left, -box.top, cov.data, box.width, box.height)
	}
}

// glyf_bitmap renders gid's TrueType outline at em_px and the caller's
// shift: the header box from glyf_box with coverage from the flattened
// polygons, so measuring and drawing agree. A glyph with header ink but no
// drawable contours answers the box with zero coverage.
pub fn (f &Face) glyf_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	box := f.glyf_box(gid, em_px, sub_x, sub_y)
	if box.is_empty() {
		return raster.GlyphBitmap{}
	}
	mut cov := []u8{len: box.width * box.height}
	if em_px > 0 && f.units_per_em_f > 0 {
		scale := em_px / f.units_per_em_f
		polys := f.glyf_outline_polys(gid, scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
			[][]Cff2Point{}
		}
		if polys.len > 0 {
			fill_box(box, cff2_flatten_edges(polys), mut cov)
		}
	}
	return raster.GlyphBitmap{
		coverage: cov
		width:    box.width
		height:   box.height
		left:     box.left
		top:      box.top
	}
}

// cff1_bitmap renders gid's CFF outline at em_px and the caller's shift:
// the charstring box from cff1_box with coverage from the flattened
// polygons, so measuring and drawing agree. A glyph with measured ink but
// no drawable contours answers the box with zero coverage.
pub fn (f &Face) cff1_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	box := f.cff1_box(gid, em_px, sub_x, sub_y)
	if box.is_empty() {
		return raster.GlyphBitmap{}
	}
	mut cov := []u8{len: box.width * box.height}
	if c := f.cff {
		if em_px > 0 && f.units_per_em_f > 0 {
			scale := em_px / f.units_per_em_f
			polys := cff1_outline_polys(c, int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
				[][]Cff2Point{}
			}
			if polys.len > 0 {
				fill_box(box, cff2_flatten_edges(polys), mut cov)
			}
		}
	}
	return raster.GlyphBitmap{
		coverage: cov
		width:    box.width
		height:   box.height
		left:     box.left
		top:      box.top
	}
}

// glyf_render_into fills the caller's w*h buffer with gid's TrueType
// outline at the caller's shift, positioned the way the other render_into
// paths position ink: buffer pixel (dx, dy) covers the shifted origin plus
// (dx, dy).
pub fn (f &Face) glyf_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int) {
	if w <= 0 || h <= 0 || em_px <= 0 || f.units_per_em_f <= 0 {
		return
	}
	scale := em_px / f.units_per_em_f
	polys := f.glyf_outline_polys(gid, scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		[][]Cff2Point{}
	}
	box := f.glyf_header_box(int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25)
	if box.is_empty() {
		return
	}
	if polys.len == 0 {
		unsafe {
			for i in 0 .. w * h {
				out[i] = 0
			}
		}
		return
	}
	cff2_fill_into(cff2_flatten_edges(polys), -box.left, -box.top, out, w, h)
}

// cff1_render_into fills the caller's w*h buffer with gid's CFF outline at
// the caller's shift, positioned the way the other render_into paths
// position ink: buffer pixel (dx, dy) covers the shifted origin plus
// (dx, dy).
pub fn (f &Face) cff1_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int) {
	c := f.cff or { return }
	if w <= 0 || h <= 0 || em_px <= 0 || f.units_per_em_f <= 0 {
		return
	}
	scale := em_px / f.units_per_em_f
	polys := cff1_outline_polys(c, int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		[][]Cff2Point{}
	}
	box := cff1_charstring_box(c, int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25)
	if box.is_empty() {
		return
	}
	if polys.len == 0 {
		unsafe {
			for i in 0 .. w * h {
				out[i] = 0
			}
		}
		return
	}
	cff2_fill_into(cff2_flatten_edges(polys), -box.left, -box.top, out, w, h)
}

// render_into draws gid into a caller-owned buffer of exactly w*h bytes, at
// the same scale and subpixel shift rasterize_glyph would use. The buffer is
// the caller's so that a C caller can own it outright: a V array dropped
// across the C boundary would have to be freed with the C free, which couples
// the caller to the allocator the V array came from. When the face carries a
// non-default variation instance, the instanced outline is authoritative
// instead: the fill comes from the flattened instanced polygons, so
// instanced (and composite) glyphs rasterize varied rather than as their
// default. CBDT/sbix strikes and COLR layers keep their own paths and never
// reach this branch for strike glyphs.
pub fn (f &Face) render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int) {
	if f.is_cff2() {
		f.cff2_render_into(gid, em_px, sub_x, sub_y, out, w, h)
		return
	}
	if f.var_wants_instanced() {
		f.var_render_into(gid, em_px, sub_x, sub_y, out, w, h)
		return
	}
	if _ := f.cff {
		f.cff1_render_into(gid, em_px, sub_x, sub_y, out, w, h)
		return
	}
	f.glyf_render_into(gid, em_px, sub_x, sub_y, out, w, h)
}

// rasterize_glyph renders one glyph at an integer pixel size.
//
// sub_x and sub_y snap the position to quarter-pixel bins, which is what
// stops animated text from shimmering as the pen lands on fractional
// coordinates. A non-default variation instance renders from the instanced
// outline; otherwise the default outline fills through the shared even-odd
// backend.
pub fn (f &Face) rasterize_glyph(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	if f.is_cff2() {
		return f.cff2_bitmap(gid, em_px, sub_x, sub_y)
	}
	if f.var_wants_instanced() {
		return f.var_instanced_bitmap(gid, em_px, sub_x, sub_y)
	}
	if _ := f.cff {
		return f.cff1_bitmap(gid, em_px, sub_x, sub_y)
	}
	return f.glyf_bitmap(gid, em_px, sub_x, sub_y)
}

// box_only reports a glyph's ink box without rendering.
//
// The bitmap it returns carries left, top, width and height and no coverage, which is everything a caller
// measuring an extent needs and nothing a caller drawing would want. This is the difference between
// measuring a line and drawing one: rasterize_glyph runs a scanline fill over the whole box and allocates
// a width*height buffer to do it, and a layout pass that wants to know how tall a line is throws all of
// that away. Asking for the box instead skips the fill, skips the allocation, and is what makes measuring
// a paragraph cheap enough to do for every candidate width.
//
// The box comes from the same flattened polygons the fill walks: box and
// bitmap agree because they share the outline walk, not because two
// implementations were kept in step. A non-default variation instance
// measures the instanced outline instead, so instanced composites measure
// varied; CBDT/sbix/COLR callers keep their own boxes.
pub fn (f &Face) box_only(gid u16, em_px f64) raster.GlyphBitmap {
	if f.is_cff2() {
		return f.cff2_box(gid, em_px, 0, 0)
	}
	if f.var_wants_instanced() {
		inst := f.var_instanced_box(gid, em_px, 0, 0)
		if !inst.is_empty() || f.instanced_glyph_points(gid) or { InstancedOutline{} }.xs.len == 0 {
			return inst
		}
	}
	if _ := f.cff {
		return f.cff1_box(gid, em_px, 0, 0)
	}
	return f.glyf_box(gid, em_px, 0, 0)
}

// affine_polys flattens gid's outline into pixel-space polygons at the pen
// origin, whichever backend the face would rasterize through: CFF2,
// instanced, CFF1 or glyf. Empty when em_px is not positive or the outline
// does not resolve.
fn (f &Face) affine_polys(gid u16, em_px f64) [][]Cff2Point {
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return [][]Cff2Point{}
	}
	scale := em_px / f.units_per_em_f
	if f.is_cff2() {
		c := f.cff2 or { return [][]Cff2Point{} }
		blended := f.cff2_blended(c.var_store.axis_count)
		return c.cff2_outline_polys(int(gid), scale, 0, 0, blended) or { [][]Cff2Point{} }
	}
	if f.var_wants_instanced() {
		mut polys := [][]Cff2Point{}
		for poly in f.var_instanced_polys(gid, em_px, 0, 0) {
			mut out := []Cff2Point{cap: poly.len}
			for p in poly {
				out << Cff2Point{p.x, p.y}
			}
			polys << out
		}
		if polys.len > 0 {
			return polys
		}
	}
	if c := f.cff {
		return cff1_outline_polys(c, int(gid), scale, 0, 0) or { [][]Cff2Point{} }
	}
	return f.glyf_outline_polys(gid, scale, 0, 0) or { [][]Cff2Point{} }
}

// affine_transform_polys applies m to every point of every polygon.
fn affine_transform_polys(polys [][]Cff2Point, m raster.Affine) [][]Cff2Point {
	mut out := [][]Cff2Point{cap: polys.len}
	for poly in polys {
		mut tp := []Cff2Point{cap: poly.len}
		for p in poly {
			x, y := m.point(p.x, p.y)
			tp << Cff2Point{x, y}
		}
		out << tp
	}
	return out
}

// affine_box answers gid's ink box under an arbitrary matrix: the
// floor/ceil of the transformed flattened outline, in the same left/top
// convention box_only uses. The identity answers box_only itself, so the
// untransformed case keeps the reference-matching box exactly; under a
// transform the box is the coverage's own, because a transformed outline
// has no reference box to match.
pub fn (f &Face) affine_box(gid u16, em_px f64, m raster.Affine) raster.GlyphBitmap {
	if m.is_identity() {
		return f.box_only(gid, em_px)
	}
	polys := affine_transform_polys(f.affine_polys(gid, em_px), m)
	return cff2_box_of(polys)
}

// rasterize_affine renders gid at em_px and then applies m: the outline is
// flattened at the pen origin in y-down pixel space, every point is mapped
// through m, and the result fills with the shared nonzero-winding rule. This
// is the arbitrary-matrix rasterizer rotated and sheared runs need; the
// identity answers rasterize_glyph unchanged. LCD masks stay axis-aligned
// (raster.to_lcd works on the bitmap afterwards) because an LCD filter is
// defined along the pixel grid, not along a rotated baseline.
pub fn (f &Face) rasterize_affine(gid u16, em_px f64, m raster.Affine) raster.GlyphBitmap {
	if m.is_identity() {
		return f.rasterize_glyph(gid, em_px, 0, 0)
	}
	polys := affine_transform_polys(f.affine_polys(gid, em_px), m)
	return cff2_fill_bitmap(cff2_box_of(polys), cff2_flatten_edges(polys))
}

// affine_render_into fills the caller's w*h buffer with gid under m, the
// buffer-owning form of rasterize_affine: the box is affine_box's, and
// buffer pixel (dx, dy) covers the transformed origin plus (dx, dy).
pub fn (f &Face) affine_render_into(gid u16, em_px f64, m raster.Affine, out &u8, w int, h int) {
	if w <= 0 || h <= 0 {
		return
	}
	if m.is_identity() {
		f.render_into(gid, em_px, 0, 0, out, w, h)
		return
	}
	polys := affine_transform_polys(f.affine_polys(gid, em_px), m)
	box := cff2_box_of(polys)
	if box.is_empty() {
		return
	}
	cff2_fill_into(cff2_flatten_edges(polys), -box.left, -box.top, out, w, h)
}
