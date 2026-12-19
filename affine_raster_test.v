module harfara

import os
import harfara.raster
import harfara.shape

// Arbitrary-matrix rasterization: raster.Affine plus Face.rasterize_affine,
// the capability rotated and sheared text runs need.
//
// The claims are geometric, so they are asserted geometrically rather than by
// pinning pixels: the identity must reproduce rasterize exactly, a pure
// translation must move the box by exactly the translation and leave every
// coverage byte alone, a half turn must reverse the bitmap, a quarter turn
// must swap width and height while keeping the ink roughly, and compose must
// apply left to right. A rasterizer that dropped the transform, applied it to
// the box but not the outline or the other way round fails at least one.
//
// The ink-total bound on rotations is a band rather than a pin: a rotated
// outline covers different pixel centers than the upright one, so the total
// moves by the resampling error (measured under one percent) and not by a
// fixed number.

fn ar_font_path(name string) ?string {
	for dir in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts'] {
		if dir == '' {
			continue
		}
		p := os.join_path(dir, name)
		if os.exists(p) {
			return p
		}
	}
	return none
}

fn ar_load(name string) ?&shape.Font {
	p := ar_font_path(name) or { return none }
	return shape.load_font_file(p) or { panic('${p} is not a readable font: ${err}') }
}

fn ar_ink(b raster.GlyphBitmap) u64 {
	mut total := u64(0)
	for c in b.coverage {
		total += c
	}
	return total
}

fn ar_near(a u64, b u64, percent u64) bool {
	d := if a > b { a - b } else { b - a }
	return d * 100 <= b * percent
}

fn test_ar_affine_point_and_compose() {
	m := affine_rotate_ar()
	x, y := m.point(1, 0)
	assert ar_close(x, 0) && ar_close(y, 1), 'a quarter turn sends +x to +y (y down): ${x}, ${y}'
	// compose applies m first, then n.
	first := raster.affine_translate(10, 0).compose(raster.affine_scale(2, 2))
	x1, y1 := first.point(0, 0)
	assert ar_close(x1, 20) && ar_close(y1, 0), 'translate then scale: ${x1}, ${y1}'
	second := raster.affine_scale(2, 2).compose(raster.affine_translate(10, 0))
	x2, y2 := second.point(0, 0)
	assert ar_close(x2, 10) && ar_close(y2, 0), 'scale then translate: ${x2}, ${y2}'
	assert raster.affine_identity().is_identity()
	assert !m.is_identity()
}

fn ar_close(a f64, b f64) bool {
	d := if a > b { a - b } else { b - a }
	return d < 1e-9
}

fn affine_rotate_ar() raster.Affine {
	return raster.affine_rotate(90)
}

fn test_ar_identity_is_the_existing_raster_exactly() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	for gid in [u16(0), u16(6227), u16(63)] {
		plain := f.rasterize(gid, 32.0, 0, 0)
		ident := f.rasterize_affine(gid, 32.0, raster.affine_identity())
		assert ident.width == plain.width && ident.height == plain.height
		assert ident.left == plain.left && ident.top == plain.top
		assert ident.coverage == plain.coverage, 'gid ${gid}: identity moved pixels'
		box := f.face.affine_box(gid, 32.0, raster.affine_identity())
		assert [box.width, box.height, box.left, box.top] == [plain.width, plain.height, plain.left,
			plain.top]
	}
}

fn test_ar_translation_moves_the_box_and_not_the_ink() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	plain := f.rasterize(gid, 32.0, 0, 0)
	moved := f.rasterize_affine(gid, 32.0, raster.affine_translate(5, 7))
	assert moved.width == plain.width && moved.height == plain.height
	assert moved.left == plain.left - 5, 'left ${moved.left} against ${plain.left} - 5'
	assert moved.top == plain.top - 7, 'top ${moved.top} against ${plain.top} - 7'
	assert moved.coverage == plain.coverage, 'a translation must not touch a coverage byte'
}

fn test_ar_half_turn_reverses_the_bitmap() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	plain := f.rasterize(gid, 32.0, 0, 0)
	// scale(-1, -1) is the half turn exactly; affine_rotate(180) goes through
	// cos/sin and leaves a 1e-16 residue that can flip a floor() on a boundary.
	half := f.rasterize_affine(gid, 32.0, raster.affine_scale(-1, -1))
	assert half.width == plain.width && half.height == plain.height, 'a half turn keeps the box'
	for y in 0 .. plain.height {
		for x in 0 .. plain.width {
			want := plain.coverage[(plain.height - 1 - y) * plain.width + (plain.width - 1 - x)]
			assert half.coverage[y * plain.width + x] == want, 'half turn at ${x},${y}'
		}
	}
}

fn test_ar_quarter_turn_swaps_the_box_and_keeps_the_ink() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	plain := f.rasterize(gid, 32.0, 0, 0)
	m := raster.affine_rotate(90)
	rot := f.rasterize_affine(gid, 32.0, m)
	assert !rot.is_empty()
	// A quarter turn swaps the spans, up to a pixel of rounding.
	assert rot.width >= plain.height - 1 && rot.width <= plain.height + 1, 'rot ${rot.width} against ${plain.height}'
	assert rot.height >= plain.width - 1 && rot.height <= plain.width + 1, 'rot ${rot.height} against ${plain.width}'
	assert ar_near(ar_ink(rot), ar_ink(plain), 2), 'ink ${ar_ink(rot)} against ${ar_ink(plain)}'
	// The box query and the bitmap agree under the matrix too.
	box := f.face.affine_box(gid, 32.0, m)
	assert [box.width, box.height, box.left, box.top] == [rot.width, rot.height, rot.left, rot.top]
	assert box.coverage.len == 0
}

fn test_ar_double_quarter_turn_is_a_half_turn() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	m := raster.affine_rotate(90).compose(raster.affine_rotate(90))
	composed := f.rasterize_affine(gid, 32.0, m)
	half := f.rasterize_affine(gid, 32.0, raster.affine_scale(-1, -1))
	assert composed.width == half.width && composed.height == half.height
	assert composed.left == half.left && composed.top == half.top
	// Radian cos/sin leave a residue, so the fills may differ on an edge
	// pixel; the ink total must agree.
	assert ar_near(ar_ink(composed), ar_ink(half), 1), '${ar_ink(composed)} against ${ar_ink(half)}'
}

fn test_ar_scale_doubles_the_box() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	plain := f.rasterize(gid, 32.0, 0, 0)
	big := f.rasterize_affine(gid, 32.0, raster.affine_scale(2, 2))
	assert big.width >= plain.width * 2 - 2 && big.width <= plain.width * 2 + 2, 'w ${big.width}'
	assert big.height >= plain.height * 2 - 2 && big.height <= plain.height * 2 + 2, 'h ${big.height}'
	assert ar_ink(big) > ar_ink(plain), 'scaling up must add ink: ${ar_ink(big)} against ${ar_ink(plain)}'
}

fn test_ar_render_into_agrees_with_rasterize_affine() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	m := raster.affine_rotate(30)
	bm := f.rasterize_affine(gid, 32.0, m)
	if bm.is_empty() {
		return
	}
	mut buf := []u8{len: bm.width * bm.height}
	unsafe {
		f.face.affine_render_into(gid, 32.0, m, buf.data, bm.width, bm.height)
	}
	assert buf == bm.coverage, 'the buffer-owning form must agree with the bitmap'
}

fn test_ar_cff1_face_rotates_too() {
	f := ar_load('SourceSans3-Regular.otf') or { return }
	gid := f.glyph_index(`A`)
	assert gid != 0
	plain := f.rasterize(gid, 32.0, 0, 0)
	rot := f.rasterize_affine(gid, 32.0, raster.affine_rotate(90))
	assert !plain.is_empty() && !rot.is_empty(), 'both the upright and rotated CFF1 glyph ink'
	assert ar_near(ar_ink(rot), ar_ink(plain), 2), 'ink ${ar_ink(rot)} against ${ar_ink(plain)}'
}

fn test_ar_cff2_face_rotates_too() {
	f := ar_load('SourceSans3VF-Upright.otf') or { return }
	gid := f.glyph_index(`A`)
	assert gid != 0
	plain := f.rasterize(gid, 32.0, 0, 0)
	rot := f.rasterize_affine(gid, 32.0, raster.affine_rotate(90))
	assert !plain.is_empty() && !rot.is_empty(), 'both the upright and rotated CFF2 glyph ink'
	assert ar_near(ar_ink(rot), ar_ink(plain), 2), 'ink ${ar_ink(rot)} against ${ar_ink(plain)}'
}

fn test_ar_empty_glyph_stays_empty_under_a_matrix() {
	f := ar_load('Amiri-Regular.ttf') or { return }
	space := f.glyph_index(` `)
	assert f.rasterize_affine(space, 32.0, raster.affine_rotate(45)).is_empty()
}
