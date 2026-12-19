# module raster


## Contents
- [Constants](#Constants)
- [affine_identity](#affine_identity)
- [affine_rotate](#affine_rotate)
- [affine_scale](#affine_scale)
- [affine_translate](#affine_translate)
- [apply_lut](#apply_lut)
- [apply_synth](#apply_synth)
- [blur_bitmap](#blur_bitmap)
- [color_union_box](#color_union_box)
- [composite_layers](#composite_layers)
- [composite_over](#composite_over)
- [default_embolden_strength_px](#default_embolden_strength_px)
- [default_grid_fit_options](#default_grid_fit_options)
- [default_stroke_options](#default_stroke_options)
- [embolden_bitmap](#embolden_bitmap)
- [fit_bitmap_to_box](#fit_bitmap_to_box)
- [flatten_alpha](#flatten_alpha)
- [gamma_lut](#gamma_lut)
- [grid_fit_bitmap](#grid_fit_bitmap)
- [grid_fit_bitmap_opt](#grid_fit_bitmap_opt)
- [new_pack_atlas](#new_pack_atlas)
- [oblique_bitmap](#oblique_bitmap)
- [passthrough_grid_fit_options](#passthrough_grid_fit_options)
- [qround](#qround)
- [quantize_gray2](#quantize_gray2)
- [quantize_gray4](#quantize_gray4)
- [quantize_mono](#quantize_mono)
- [render_with_options](#render_with_options)
- [scale_bitmap_nearest](#scale_bitmap_nearest)
- [stroke_open_polyline](#stroke_open_polyline)
- [stroke_outline](#stroke_outline)
- [tint_bitmap](#tint_bitmap)
- [to_lcd](#to_lcd)
- [trim_empty_border](#trim_empty_border)
- [StrokeLineCap.from](#StrokeLineCap.from)
- [StrokeLineJoin.from](#StrokeLineJoin.from)
- [StrokeLineCap](#StrokeLineCap)
- [StrokeLineJoin](#StrokeLineJoin)
- [Affine](#Affine)
  - [point](#point)
  - [compose](#compose)
  - [is_identity](#is_identity)
- [ColorBitmap](#ColorBitmap)
  - [is_empty](#is_empty)
  - [alpha_sum](#alpha_sum)
  - [pixel](#pixel)
- [GlyphBitmap](#GlyphBitmap)
  - [coverage_sum](#coverage_sum)
  - [is_empty](#is_empty)
  - [ink](#ink)
- [GridFitOptions](#GridFitOptions)
- [LcdBitmap](#LcdBitmap)
  - [is_empty](#is_empty)
  - [sub](#sub)
  - [channel](#channel)
  - [channel_sum](#channel_sum)
  - [ink_sum](#ink_sum)
- [PackAtlas](#PackAtlas)
  - [is_empty](#is_empty)
  - [insert](#insert)
  - [reset](#reset)
- [PackNode](#PackNode)
- [RenderOptions](#RenderOptions)
- [RenderedGlyph](#RenderedGlyph)
- [Rgba](#Rgba)
- [StrokeOptions](#StrokeOptions)
- [StrokedOutline](#StrokedOutline)
  - [n_points](#n_points)
  - [n_contours](#n_contours)
  - [bbox](#bbox)
  - [area](#area)
- [SynthOptions](#SynthOptions)
  - [effective_strength](#effective_strength)
  - [effective_slant](#effective_slant)

## Constants
```v
const stroke_default_miter_limit = 4.0
```

stroke_default_miter_limit is the FT_Stroker_Set default: a miter longer than four radii falls back to bevel.

[[Return to contents]](#Contents)

```v
const stroke_default_tolerance = 1.0
```

stroke_default_tolerance caps the flatten error at one design unit, the same order as the reader's own integer rounding.

[[Return to contents]](#Contents)

```v
const default_oblique_slant = 0.2126
```

[[Return to contents]](#Contents)

## affine_identity
```v
fn affine_identity() Affine
```

affine_identity answers the transform that changes nothing.

[[Return to contents]](#Contents)

## affine_rotate
```v
fn affine_rotate(degrees f64) Affine
```

affine_rotate answers a rotation by degrees about the origin. The space is y-down, so a positive angle turns clockwise on screen: a point on +x moves toward +y.

[[Return to contents]](#Contents)

## affine_scale
```v
fn affine_scale(sx f64, sy f64) Affine
```

affine_scale answers a scale about the origin. Negative factors mirror.

[[Return to contents]](#Contents)

## affine_translate
```v
fn affine_translate(tx f64, ty f64) Affine
```

affine_translate answers a move by tx/tx pixels: right and down are positive, matching the y-down space.

[[Return to contents]](#Contents)

## apply_lut
```v
fn apply_lut(src GlyphBitmap, table []u8) GlyphBitmap
```

apply_lut remaps coverage through a 256-entry table.

[[Return to contents]](#Contents)

## apply_synth
```v
fn apply_synth(src GlyphBitmap, opt SynthOptions) GlyphBitmap
```

apply_synth styles a bitmap, embolden first then oblique. With both flags off it answers src unchanged, so callers that never set options keep the buffer they always got.

[[Return to contents]](#Contents)

## blur_bitmap
```v
fn blur_bitmap(src GlyphBitmap, radius int) GlyphBitmap
```

blur_bitmap runs a 3x3 box blur radius times over coverage. Radius at or below zero answers src unchanged; it is the generic form of the fontstash exponential blur without any atlas or error-callback machinery.

[[Return to contents]](#Contents)

## color_union_box
```v
fn color_union_box(parts []GlyphBitmap) GlyphBitmap
```

color_union_box answers the union box of gray coverages with no pixels, the color form of what box_only reports. Coverageless and empty parts are skipped; with no inked parts the answer is empty.

[[Return to contents]](#Contents)

## composite_layers
```v
fn composite_layers(layers []ColorBitmap) ColorBitmap
```

composite_layers paints layers bottom to top over a transparent canvas and answers the union box. An empty or pixelless layer is skipped; with no inked layers the answer is empty.

[[Return to contents]](#Contents)

## composite_over
```v
fn composite_over(dst ColorBitmap, src ColorBitmap) ColorBitmap
```

composite_over paints src over dst where they overlap and answers the union: outside src the answer is dst, outside dst it is src, and where both ink the answer is source-over. Either side empty answers the other side unchanged.

[[Return to contents]](#Contents)

## default_embolden_strength_px
```v
fn default_embolden_strength_px(em_px f64) f64
```

default_embolden_strength_px answers the FreeType embolden strength for an em size: the units per em times the scale over twenty-four, which is the em over twenty-four pixels. At 32 px that is 1.333 px.

[[Return to contents]](#Contents)

## default_grid_fit_options
```v
fn default_grid_fit_options() GridFitOptions
```

default_grid_fit_options answers the measured stem stretch: drop at 16, saturate at 240, trim the emptied border.

[[Return to contents]](#Contents)

## default_stroke_options
```v
fn default_stroke_options(radius f64) StrokeOptions
```

default_stroke_options answers a mitered butt-capped stroke of half-width radius with the default limit and tolerance.

[[Return to contents]](#Contents)

## embolden_bitmap
```v
fn embolden_bitmap(src GlyphBitmap, strength_px f64) GlyphBitmap
```

embolden_bitmap thickens ink by max-filter dilation of radius round(strength_px): every output pixel takes the strongest coverage in a square window around it, which is the bitmap form of OR-ing the shifted copies FreeType ORs. The box grows by the radius on every side, the way the FreeType outline embolden pushes every edge outward. Strength at or below zero, an empty bitmap, or a coverageless box answers src unchanged.

The window is [x-2r, x] x [y-2r, y] — asymmetric, because the old radius arithmetic reached back two radii and stopped at the pixel. Max is associative and idempotent, so the square filter is separable: a horizontal max over each source row followed by a vertical max over the result gives byte-identical coverage for a fraction of the neighbour visits. Out-of-range neighbours are skipped (zero is the identity for max), exactly as before.

[[Return to contents]](#Contents)

## fit_bitmap_to_box
```v
fn fit_bitmap_to_box(src GlyphBitmap, box GlyphBitmap) GlyphBitmap
```

fit_bitmap_to_box reboxes src onto box: same ink, box's left/top/width/ height, clipped where the fill overshoots and zero-padded where it falls short. The copy is pen-relative: column x of src sits at pen offset x - src.left, which lands at x - src.left + box.left in the destination, and likewise down the rows from top. Either side empty answers empty; a coverageless box is reboxed by geometry alone (zeros throughout).

[[Return to contents]](#Contents)

## flatten_alpha
```v
fn flatten_alpha(src ColorBitmap) GlyphBitmap
```

flatten_alpha answers a color bitmap's alpha channel as gray coverage in the same box: the color form of reading a gray bitmap back, and what the monochrome-fallback pin compares against the outline render.

[[Return to contents]](#Contents)

## gamma_lut
```v
fn gamma_lut(contrast f32, gamma f32) []u8
```

gamma_lut builds a 256-entry preblend table from contrast (0..1) and gamma (>0). Contrast 0.5 and gamma 1 answer the identity table.

[[Return to contents]](#Contents)

## grid_fit_bitmap
```v
fn grid_fit_bitmap(src GlyphBitmap) GlyphBitmap
```

grid_fit_bitmap snaps src through the default stem stretch. With defaults it is the raster half of hinting; for the identity see passthrough_grid_fit_options.

[[Return to contents]](#Contents)

## grid_fit_bitmap_opt
```v
fn grid_fit_bitmap_opt(src GlyphBitmap, opt GridFitOptions) GlyphBitmap
```

grid_fit_bitmap_opt snaps src through opt: the stem curve first, the trim after. An empty bitmap, a coverageless box, or an inverted snap window answers src unchanged, because there is no ink to regularize and no sane curve to apply. The passthrough options answer src byte for byte.

[[Return to contents]](#Contents)

## new_pack_atlas
```v
fn new_pack_atlas(w int, h int) PackAtlas
```

new_pack_atlas answers an empty atlas of w*h with a single root node.

[[Return to contents]](#Contents)

## oblique_bitmap
```v
fn oblique_bitmap(src GlyphBitmap, slant f64) GlyphBitmap
```

oblique_bitmap shears ink about the baseline: row y shifts right by slant * (top - y) pixels, so caps lean right while parts below the baseline lean left, the way the FreeType matrix leans the outline. Coverage resamples linearly, samples past the row edges fade to zero rather than smearing the edge, the canvas grows to hold every shifted row, and the box trims back to the ink, which is why the box barely moves on glyphs whose extremes sit near the baseline. Slant of zero, an empty bitmap, or a coverageless box answers src unchanged.

[[Return to contents]](#Contents)

## passthrough_grid_fit_options
```v
fn passthrough_grid_fit_options() GridFitOptions
```

passthrough_grid_fit_options answers the identity: every byte maps to itself and no border is cut. It is the neutered hinter the break-fix control runs: grid_fit_bitmap_opt with these options must answer its input unchanged, and any pin that still passes under them proves nothing.

[[Return to contents]](#Contents)

## qround
```v
fn qround(x f64) int
```

qround rounds half up, the shared rule for scaling boxes: 2.5 becomes 3, never 2, so a strike scaled by an exact integer lands on exact pixels.

[[Return to contents]](#Contents)

## quantize_gray2
```v
fn quantize_gray2(src GlyphBitmap) GlyphBitmap
```

quantize_gray2 maps coverage to 0/85/170/255 (like FT_PIXEL_MODE_GRAY2).

[[Return to contents]](#Contents)

## quantize_gray4
```v
fn quantize_gray4(src GlyphBitmap) GlyphBitmap
```

quantize_gray4 maps coverage to 16 gray levels (like FT_PIXEL_MODE_GRAY4).

[[Return to contents]](#Contents)

## quantize_mono
```v
fn quantize_mono(src GlyphBitmap) GlyphBitmap
```

quantize_mono thresholds coverage at 127: ink or empty.

[[Return to contents]](#Contents)

## render_with_options
```v
fn render_with_options(src GlyphBitmap, opt RenderOptions) RenderedGlyph
```

render_with_options styles src and converts to LCD on request.

[[Return to contents]](#Contents)

## scale_bitmap_nearest
```v
fn scale_bitmap_nearest(src GlyphBitmap, scale f64) GlyphBitmap
```

scale_bitmap_nearest scales a coverage by an exact-ratio nearest neighbour: output pixel (x, y) samples input (x/scale, y/scale), floored. Strike pixels are authored pixels, so filtering them would invent ink the strike never drew; the caller that wants filtered scaling resamples itself. Non-positive scale, an empty bitmap, or a coverageless box answers empty.

[[Return to contents]](#Contents)

## stroke_open_polyline
```v
fn stroke_open_polyline(xs []f64, ys []f64, opt StrokeOptions) StrokedOutline
```

stroke_open_polyline strokes one open polyline to a single loop closed by opt's caps. xs and ys are the spine in order; joins style its interior corners the way stroke_outline styles closed ones.

[[Return to contents]](#Contents)

## stroke_outline
```v
fn stroke_outline(xs []int, ys []int, on_curve []bool, end_pts []int, opt StrokeOptions) StrokedOutline
```

stroke_outline strokes closed glyph contours: xs, ys, on_curve and end_pts are the slices Face.glyph_outline answers, opt selects the stroke. Every input contour answers its two offset loops; empty and degenerate inputs answer no loops rather than an error.

[[Return to contents]](#Contents)

## tint_bitmap
```v
fn tint_bitmap(src GlyphBitmap, c Rgba) ColorBitmap
```

tint_bitmap paints a coverage with a solid color: rgb rides the paint and alpha is coverage times paint alpha over 255. An empty or coverageless bitmap answers an empty color bitmap.

[[Return to contents]](#Contents)

## to_lcd
```v
fn to_lcd(src GlyphBitmap) LcdBitmap
```

to_lcd splits gray coverage into subpixels. Green rides the pixel center and repeats the gray exactly; red and blue sample a third of a pixel to either side by linear interpolation between neighbours, edges replicated. The weights telescope, so the total is three times the gray total up to rounding, the way the measured FreeType LCD total tracks three times its gray total. A coverageless box answers an empty bitmap.

[[Return to contents]](#Contents)

## trim_empty_border
```v
fn trim_empty_border(src GlyphBitmap) GlyphBitmap
```

trim_empty_border cuts all-zero outer rows and columns and moves left/top with the cut, so the trimmed bitmap sits where the ink was. A bitmap that is all zero answers empty; a bitmap with no empty border answers itself with the same box.

[[Return to contents]](#Contents)

## StrokeLineCap.from
```v
fn StrokeLineCap.from[W](input W) !StrokeLineCap
```

from returns the `StrokeLineCap` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## StrokeLineJoin.from
```v
fn StrokeLineJoin.from[W](input W) !StrokeLineJoin
```

from returns the `StrokeLineJoin` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## StrokeLineCap
```v
enum StrokeLineCap {
	butt
	round
	square
}
```

StrokeLineCap closes an open path: butt cuts flush at the endpoint, round draws the semicircle, square extends past the endpoint by the radius.

[[Return to contents]](#Contents)

## StrokeLineJoin
```v
enum StrokeLineJoin {
	miter
	bevel
	round
}
```

StrokeLineJoin resolves the outer side of a corner: miter runs the offset edges to their intersection, bevel cuts the corner off, round draws the arc.

[[Return to contents]](#Contents)

## Affine
```v
struct Affine {
pub:
	a f64
	b f64
	c f64
	d f64
	e f64
	f f64
}
```

Affine is a 2x3 affine transform in bitmap space: x runs right, y runs down, the pen sits at the origin. It maps a point as

x' = a*x + c*y + e y' = b*x + d*y + f

which is the layout of OpenType's Affine2x3, so a matrix read from a font or written by a UI toolkit drops in without a transpose.

[[Return to contents]](#Contents)

## point
```v
fn (m Affine) point(x f64, y f64) (f64, f64)
```

point answers where the transform sends (x, y).

[[Return to contents]](#Contents)

## compose
```v
fn (m Affine) compose(n Affine) Affine
```

compose answers the transform that applies m first, then n. Read it as "m, and then n", so chained calls read in application order: affine_translate(..).compose(affine_rotate(..)) rotates about the moved origin rather than the other way round.

[[Return to contents]](#Contents)

## is_identity
```v
fn (m Affine) is_identity() bool
```

is_identity reports whether the transform changes nothing, so a caller can take the existing axis-aligned path rather than the general one.

[[Return to contents]](#Contents)

## ColorBitmap
```v
struct ColorBitmap {
pub mut:
	pixels []u8
	width  int
	height int
	left   int
	top    int
}
```

ColorBitmap is one composited color glyph in straight RGBA, row-major width*height*4 bytes, in the same left/top convention GlyphBitmap uses: left is how far the ink reaches left of the pen, top how far above the baseline.

[[Return to contents]](#Contents)

## is_empty
```v
fn (b &ColorBitmap) is_empty() bool
```

is_empty reports whether the bitmap has no ink box at all.

[[Return to contents]](#Contents)

## alpha_sum
```v
fn (b &ColorBitmap) alpha_sum() u64
```

alpha_sum totals the alpha channel: the color form of summing a gray bitmap's coverage, and the number the monochrome-fallback pin compares.

[[Return to contents]](#Contents)

## pixel
```v
fn (b &ColorBitmap) pixel(x int, y int) Rgba
```

pixel answers the RGBA at x/y, or zeros outside the box.

[[Return to contents]](#Contents)

## GlyphBitmap
```v
struct GlyphBitmap {
pub mut:
	// coverage is row-major, width*height bytes: 0 is empty, 255 is solid ink.
	coverage []u8
	width    int
	height   int
	// left is how far the ink box reaches left of the pen.
	left int
	// top is how far the ink box reaches above the baseline, positive upwards.
	top int
}
```

GlyphBitmap is a rasterised glyph in 8-bit coverage, with the ink box placed relative to the pen position on the baseline.

[[Return to contents]](#Contents)

## coverage_sum
```v
fn (b &GlyphBitmap) coverage_sum() u64
```

coverage_sum totals the coverage bytes of a bitmap. Zeros outside the box contribute nothing, so a reboxed bitmap's sum is directly comparable to the sum before the rebox.

[[Return to contents]](#Contents)

## is_empty
```v
fn (b &GlyphBitmap) is_empty() bool
```

is_empty reports whether the glyph has no ink at all.

[[Return to contents]](#Contents)

## ink
```v
fn (b &GlyphBitmap) ink(x int, y int) u8
```

ink returns the coverage at a pixel, 0 outside the box.

[[Return to contents]](#Contents)

## GridFitOptions
```v
struct GridFitOptions {
pub:
	snap_lo u8
	snap_hi u8
	trim    bool
}
```

GridFitOptions selects the stem snap. snap_lo drops faint pixels, snap_hi saturates strong ones, trim cuts the emptied border. The zero value is the identity through the inverted-window guard; use passthrough_grid_fit_options to state it explicitly.

[[Return to contents]](#Contents)

## LcdBitmap
```v
struct LcdBitmap {
pub mut:
	data   []u8
	width  int
	height int
	left   int
	top    int
}
```

[[Return to contents]](#Contents)

## is_empty
```v
fn (b &LcdBitmap) is_empty() bool
```

is_empty reports whether the bitmap has no ink.

[[Return to contents]](#Contents)

## sub
```v
fn (b &LcdBitmap) sub(x int, y int) u8
```

sub answers the subpixel at column x, 0 outside the box.

[[Return to contents]](#Contents)

## channel
```v
fn (b &LcdBitmap) channel(x int, y int, ch int) u8
```

channel answers one LCD third of pixel x: 0 red, 1 green, 2 blue.

[[Return to contents]](#Contents)

## channel_sum
```v
fn (b &LcdBitmap) channel_sum(ch int) u64
```

channel_sum totals one channel over the bitmap.

[[Return to contents]](#Contents)

## ink_sum
```v
fn (b &LcdBitmap) ink_sum() u64
```

ink_sum totals every subpixel in the bitmap.

[[Return to contents]](#Contents)

## PackAtlas
```v
struct PackAtlas {
pub mut:
	width  int
	height int
	nodes  []PackNode
}
```

PackAtlas is the caller's shelf: the atlas size it chose and the node list the packer maintains. The engine never sees it; the caller fills its own texture from the placements the packer answers.

[[Return to contents]](#Contents)

## is_empty
```v
fn (a &PackAtlas) is_empty() bool
```

is_empty reports whether the atlas can hold anything.

[[Return to contents]](#Contents)

## insert
```v
fn (mut a PackAtlas) insert(w int, h int) ?(int, int)
```

insert packs a w*h rect bottom-left, answering its x/y or none.

[[Return to contents]](#Contents)

## reset
```v
fn (mut a PackAtlas) reset(w int, h int)
```

reset clears placements without freeing the node storage.

[[Return to contents]](#Contents)

## PackNode
```v
struct PackNode {
pub mut:
	x     int
	y     int
	width int
}
```

[[Return to contents]](#Contents)

## RenderOptions
```v
struct RenderOptions {
pub:
	lcd   bool
	synth SynthOptions
}
```

RenderOptions selects the raster output beside the default gray fill. The zero value asks for exactly the input: apply_synth answers its input and no LCD buffer is built, so every existing path that never sets options keeps the buffer it always got.

[[Return to contents]](#Contents)

## RenderedGlyph
```v
struct RenderedGlyph {
pub:
	gray    GlyphBitmap
	lcd     LcdBitmap
	has_lcd bool
}
```

RenderedGlyph is one glyph in every requested form: gray always, LCD only when RenderOptions.lcd is set.

[[Return to contents]](#Contents)

## Rgba
```v
struct Rgba {
pub:
	r u8
	g u8
	b u8
	a u8
}
```

Rgba is one straight-alpha color pixel: red, green, blue, then alpha, each 0..255.

[[Return to contents]](#Contents)

## StrokeOptions
```v
struct StrokeOptions {
pub:
	radius      f64
	line_cap    StrokeLineCap
	line_join   StrokeLineJoin
	miter_limit f64
	tolerance   f64
}
```

StrokeOptions selects the stroke. radius is half the stroke width in the outline's own units; miter_limit caps the miter length as a multiple of the radius (FreeType's 4.0 default); tolerance caps the flatten error per quadratic segment in the same units. Non-positive radius answers empty; non-positive miter_limit and tolerance take their defaults.

[[Return to contents]](#Contents)

## StrokedOutline
```v
struct StrokedOutline {
pub mut:
	xs       []f64
	ys       []f64
	on_curve []bool
	end_pts  []int
}
```

StrokedOutline is one stroked outline: polygon loops back to back, end_pts marking each loop's last point index. on_curve is always true; loops carry no curves because every curve flattens before offsetting.

[[Return to contents]](#Contents)

## n_points
```v
fn (o &StrokedOutline) n_points() int
```

n_points answers how many points the stroked loops hold.

[[Return to contents]](#Contents)

## n_contours
```v
fn (o &StrokedOutline) n_contours() int
```

n_contours answers how many loops the stroke holds: two per closed input contour, one per open polyline.

[[Return to contents]](#Contents)

## bbox
```v
fn (o &StrokedOutline) bbox() (f64, f64, f64, f64)
```

bbox answers the stroked loops' bounding box, or zeros when empty.

[[Return to contents]](#Contents)

## area
```v
fn (o &StrokedOutline) area() f64
```

area answers the stroked ink: the absolute of the summed signed loop areas. The closed-contour loops ship with opposite orientations, so the inner loop cancels the outer the way a nonzero fill would and the answer is the ring's area rather than two stacked disks.

[[Return to contents]](#Contents)

## SynthOptions
```v
struct SynthOptions {
pub:
	embolden    bool
	oblique     bool
	strength_px f64
	slant       f64
	em_px       f64
}
```

SynthOptions selects synthetic styling for apply_synth. The zero value is the identity: no embolden, no oblique, and apply_synth answers its input unchanged. strength_px at or below zero asks for the em over twenty-four default derived from em_px; slant of zero asks for default_oblique_slant.

[[Return to contents]](#Contents)

## effective_strength
```v
fn (o SynthOptions) effective_strength() f64
```

effective_strength resolves the embolden radius in pixels.

[[Return to contents]](#Contents)

## effective_slant
```v
fn (o SynthOptions) effective_slant() f64
```

effective_slant resolves the oblique shear.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 18 Dec 2026 13:32:14
