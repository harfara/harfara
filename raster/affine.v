module raster

import math

// Affine is a 2x3 affine transform in bitmap space: x runs right, y runs down,
// the pen sits at the origin. It maps a point as
//
//	x' = a*x + c*y + e
//	y' = b*x + d*y + f
//
// which is the layout of OpenType's Affine2x3, so a matrix read from a font or
// written by a UI toolkit drops in without a transpose.
pub struct Affine {
pub:
	a f64
	b f64
	c f64
	d f64
	e f64
	f f64
}

// affine_identity answers the transform that changes nothing.
pub fn affine_identity() Affine {
	return Affine{
		a: 1.0
		d: 1.0
	}
}

// affine_translate answers a move by tx/tx pixels: right and down are
// positive, matching the y-down space.
pub fn affine_translate(tx f64, ty f64) Affine {
	return Affine{
		a: 1.0
		d: 1.0
		e: tx
		f: ty
	}
}

// affine_scale answers a scale about the origin. Negative factors mirror.
pub fn affine_scale(sx f64, sy f64) Affine {
	return Affine{
		a: sx
		d: sy
	}
}

// affine_rotate answers a rotation by degrees about the origin. The space is
// y-down, so a positive angle turns clockwise on screen: a point on +x moves
// toward +y.
pub fn affine_rotate(degrees f64) Affine {
	rad := degrees * math.pi / 180.0
	cos := math.cos(rad)
	sin := math.sin(rad)
	return Affine{
		a: cos
		b: sin
		c: -sin
		d: cos
	}
}

// point answers where the transform sends (x, y).
pub fn (m Affine) point(x f64, y f64) (f64, f64) {
	return m.a * x + m.c * y + m.e, m.b * x + m.d * y + m.f
}

// compose answers the transform that applies m first, then n. Read it as
// "m, and then n", so chained calls read in application order:
// affine_translate(..).compose(affine_rotate(..)) rotates about the moved
// origin rather than the other way round.
pub fn (m Affine) compose(n Affine) Affine {
	return Affine{
		a: n.a * m.a + n.c * m.b
		b: n.b * m.a + n.d * m.b
		c: n.a * m.c + n.c * m.d
		d: n.b * m.c + n.d * m.d
		e: n.a * m.e + n.c * m.f + n.e
		f: n.b * m.e + n.d * m.f + n.f
	}
}

// is_identity reports whether the transform changes nothing, so a caller can
// take the existing axis-aligned path rather than the general one.
pub fn (m Affine) is_identity() bool {
	return m.a == 1.0 && m.b == 0.0 && m.c == 0.0 && m.d == 1.0 && m.e == 0.0 && m.f == 0.0
}
