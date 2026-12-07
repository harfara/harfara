# Color fonts

A color glyph is painted, not covered: layered outlines tinted from palettes
(COLR v0), paint graphs with gradients and transforms (COLR v1), bitmap
strikes (CBDT/EBDT, sbix), or an SVG document (refused with its reason — no
SVG decoder lives in this tree). `render_color` answers one RGBA bitmap per
glyph, and a glyph with no layers answers its outline tinted: a mixed line
renders through one call.

```v
import harfara.raster
import harfara.shape

fn main() {
	f := shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or { panic(err) }
	println('has COLR table: ${f.has_table('COLR')}')
	bm := f.face.render_color(f.glyph_index(`A`), 32.0, 0, 0, 0, raster.Rgba{255, 255, 255, 255})
	println('box ${bm.width}x${bm.height} at (${bm.left},${bm.top})')
}
```

Expected output (Amiri carries no color tables, so the answer is the
tinted outline):

```text
has COLR table: false
box ... at (......)
```

No corpus font carries color tables — color is pinned against synthetic
fixtures instead (`raster_color_test.v`, with a twin-Python composite
check) — so this page shows the discovery half (which tables a font has,
what a render answers without them) rather than a palette it cannot open.
Palette 0 is the default; `fg` tints layers that name `0xFFFF`. PNG-wrapped
pixels refuse: there is no decoder in tree.
