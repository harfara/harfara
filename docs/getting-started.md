# Getting started

The fastest path from zero to rendered text is Easy Mode: one font file,
one string, one bitmap. When you outgrow it — fallback chains, script
overrides, wrapping, measurement, vertical text — the full API is underneath,
unchanged.

## Install

V built from source, the way [CI](../.github/workflows/ci.yml) installs it
(shallow `vlang/v` clone plus `make` / `makev.bat`). Point `VMODULES` at the
checkout's parent, then import:

```sh
$env:VMODULES='C:\Users\MR\Projects'   # PowerShell
export VMODULES=$HOME/Projects          # sh
```

```v
import harfara.easy

fn main() {
	bm := easy.render_text(easy.RenderOptions{
		font_path: 'testdata/fonts/Amiri-Regular.ttf'
		text:      'Hello سلام'
	}) or { panic(err) }
	println('bitmap ${bm.width}x${bm.height} ink=${bm.ink_sum()}')
}
```

Sizes are points at a resolution (`size: 16.0, dpi: 96.0` by default, so
`em_px = size * dpi / 72`). Direction is read from the text. A font file
that does not load, empty text, or a non-positive size is an error, never
silent empty output.

## The three calls

- `shape_text(opts)` — glyphs, clusters and advances, no positions. Measure
  without drawing: advances are final (kerning folded in).
- `layout_text(opts)` — the same line positioned, left to right, each glyph
  naming the font that drew it so it stays rasterizable.
- `render_text(opts)` — the line rasterized into one 8-bit coverage bitmap,
  composited with max() so a mark on its base keeps whichever covers more.

## When to use the full API

Easy Mode shapes one font file with defaults. Reach for the full API when
you need: a fallback chain across fonts (`shape.new_font_set`), per-run
script or language overrides, discretionary features beyond the defaults,
wrapping and measuring (`layout.wrap_paragraph*`, `measure_paragraph*`),
vertical text, or per-stage control. [USAGE.md](../USAGE.md) is the
five-minute path for all of that; [API.md](../API.md) is the full
reference. Guides with runnable examples for each area land in `guides/`
next.
