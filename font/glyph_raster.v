module font

import harfara.raster

// Default raster backend: glyf and CFF1 outlines, flattened and filled
// in-tree. stb_truetype used to serve these two formats; this file is the
// path render_into, rasterize_glyph and box_only take for them now. CFF2
// and instanced outlines keep their own backends.
//
// The box is the floor/ceil of the flattened polygons and the fill is the
// same 4x4-supersampled even-odd rule the CFF2 backend uses, shared through
// cff2_box_of, cff2_flatten_edges, cff2_fill_bitmap and cff2_fill_into, so
// measuring and drawing agree the way the box-agreement sweep asserts.
// Charstring space is design units in both CFF revisions (the standard
// 0.001 FontMatrix on a 1000-upm face), so the scale is em_px over the
// face's units exactly the way the CFF2 backend scales.

// glyf_outline_polys flattens gid's TrueType outline into pixel-space
// polygons: y down, pen at the origin, the caller's quarter-pixel shift
// applied. Off-curves subdivide at one design unit, the order the reader's
// own integer rounding uses, the way the instanced path flattens. Contours
// resolve through glyph_outline, so composites arrive already flattened
// with their transforms applied. Empty when the glyph has no ink.
fn (f &Face) glyf_outline_polys(gid u16, scale f64, fx f64, fy f64) ![][]Cff2Point {
	o := f.glyph_outline(gid) or { return err }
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

// cff1_outline_polys interprets gid's CFF charstring and answers its
// contours in pixel space, the same shape as the CFF2 backend's outline
// walk: scaled by em_px over the face's units, y flipped to point down,
// shifted by the caller's quarter-pixel bins. Curves flatten through the
// shared cubic; lines pass through. Every contour the interpreter closes
// is one polygon.
fn cff1_outline_polys(c &Cff, gid int, scale f64, fx f64, fy f64) ![][]Cff2Point {
	o := c.outline(gid) or { return err }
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

// glyf_box answers gid's ink box without rendering, through the TrueType
// outline and the flattener. Coverageless, like box_only.
pub fn (f &Face) glyf_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	polys := f.glyf_outline_polys(gid, scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		return raster.GlyphBitmap{}
	}
	return cff2_box_of(polys)
}

// cff1_box answers gid's ink box without rendering, through the CFF
// interpreter and the flattener. Coverageless, like box_only.
pub fn (f &Face) cff1_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	c := f.cff or { return raster.GlyphBitmap{} }
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	polys := cff1_outline_polys(c, int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		return raster.GlyphBitmap{}
	}
	return cff2_box_of(polys)
}

// glyf_bitmap renders gid's TrueType outline at em_px and the caller's
// shift: the box from glyf_box with coverage from the same polygons, so
// measuring and drawing agree.
pub fn (f &Face) glyf_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	polys := f.glyf_outline_polys(gid, scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		return raster.GlyphBitmap{}
	}
	return cff2_fill_bitmap(cff2_box_of(polys), cff2_flatten_edges(polys))
}

// cff1_bitmap renders gid's CFF outline at em_px and the caller's shift:
// the box from cff1_box with coverage from the same polygons, so measuring
// and drawing agree.
pub fn (f &Face) cff1_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap {
	c := f.cff or { return raster.GlyphBitmap{} }
	if em_px <= 0 || f.units_per_em_f <= 0 {
		return raster.GlyphBitmap{}
	}
	scale := em_px / f.units_per_em_f
	polys := cff1_outline_polys(c, int(gid), scale, f64(sub_x) * 0.25, f64(sub_y) * 0.25) or {
		return raster.GlyphBitmap{}
	}
	return cff2_fill_bitmap(cff2_box_of(polys), cff2_flatten_edges(polys))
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
		return
	}
	box := cff2_box_of(polys)
	if box.is_empty() {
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
		return
	}
	box := cff2_box_of(polys)
	if box.is_empty() {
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
