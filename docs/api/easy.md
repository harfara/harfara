# module easy


## Contents
- [layout_text](#layout_text)
- [render_text](#render_text)
- [shape_text](#shape_text)
- [Bitmap](#Bitmap)
  - [ink_sum](#ink_sum)
- [PositionedGlyph](#PositionedGlyph)
- [RenderOptions](#RenderOptions)
- [ShapedGlyph](#ShapedGlyph)

## layout_text
```v
fn layout_text(opts RenderOptions) ![]PositionedGlyph
```

layout_text lays the text out on one unwrapped line: every glyph with its position, left to right, ready to draw back to front. Wrapping needs the full API (layout.wrap_paragraph*), which is the line this function stops at by design.

[[Return to contents]](#Contents)

## render_text
```v
fn render_text(opts RenderOptions) !Bitmap
```

render_text lays the text out and rasterizes it into one image: the line's ink box (ascent above the baseline, descent below), composited with the same max() rule the difftest harness reads, so overlapping ink — a mark on its base — keeps whichever covers more rather than whichever drew last.

[[Return to contents]](#Contents)

## shape_text
```v
fn shape_text(opts RenderOptions) ![]ShapedGlyph
```

shape_text shapes without laying out: glyphs, clusters and advances, but no positions. The advances are final — kerning and single positioning are already folded in — so measuring needs no second pass.

[[Return to contents]](#Contents)

## Bitmap
```v
struct Bitmap {
pub:
	width    int
	height   int
	coverage []u8
}
```

Bitmap is one rendered text image: row-major 8-bit coverage, width times height bytes, 0 empty and 255 solid ink. It is ink on nothing rather than ink on a background: compositing onto a page stays the caller's, the way raster.GlyphBitmap leaves it to its caller.

[[Return to contents]](#Contents)

## ink_sum
```v
fn (b &Bitmap) ink_sum() u64
```

ink_sum answers how much ink a bitmap holds: the sum of its coverage bytes. Zero means nothing drew, which is what a test that renders text asserts against — visible output is a positive sum.

[[Return to contents]](#Contents)

## PositionedGlyph
```v
struct PositionedGlyph {
pub:
	// gid is the glyph index within font. Zero is .notdef.
	gid u16
	// cluster is the index of the input character this glyph came from.
	cluster int
	// advance is how far the pen moves past this glyph, in pixels.
	advance f64
	// x is the left edge of the glyph, in pixels from the start of the line.
	x f64
	// y is the baseline offset, in pixels from the line's baseline.
	y f64
	// is_mark reports a combining mark.
	is_mark bool
	// font is the font this glyph was found in.
	font ?&shape.Font
}
```

PositionedGlyph is one drawable glyph: a ShapedGlyph plus where its left edge sits from the line's start and how far its baseline sits below the line's own, both in pixels. Marks share their base's position.

font is the font the glyph was found in, borrowed from the caller's set: a glyph without its font is not rasterizable. It is none only when the chain was empty, which is a wiring mistake rather than a missing character.

[[Return to contents]](#Contents)

## RenderOptions
```v
struct RenderOptions {
pub:
	// font_path names one font file to shape and rasterize with.
	font_path string
	// text is the string to shape, in logical order.
	text string
	// size is the em square in points. Zero or negative is an error.
	size f32 = 16.0
	// dpi is the resolution the points are rendered at. Zero or negative
	// is an error.
	dpi f32 = 96.0
}
```

RenderOptions are the only choices Easy Mode asks for: which font file, which text, and how big. Everything else is the default the full API shapes with (first-strong-character direction, discretionary ligatures on).

[[Return to contents]](#Contents)

## ShapedGlyph
```v
struct ShapedGlyph {
pub:
	// gid is the glyph index within the font. Zero is .notdef.
	gid u16
	// cluster is the index of the input character this glyph came from.
	cluster int
	// advance is how far the pen moves past this glyph, in pixels. Zero
	// for a mark.
	advance f64
	// is_mark reports a combining mark: drawn at its base's position.
	is_mark bool
}
```

ShapedGlyph is one shaped character: its glyph, the input character it came from, and how far the pen moves past it. There are no positions: placing is the layout pass's job, which layout_text does.

This is not shape.ShapedGlyph under another spelling: that names one letter after joining (a codepoint plus its joining form, before GSUB), and this names one drawable glyph after substitution. The qualification tells them apart.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:42
