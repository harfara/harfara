# Getting started

Install the toolchain, render one line the easy way, and know where the
full API takes over. Every program below runs from the repository root.

## Install

HarfAra is a V module. The build needs V built from source, the way CI
installs it (shallow `vlang/v` clone plus `make` / `makev.bat`). Point
`VMODULES` at the checkout's parent, then import it:

```sh
# PowerShell
$env:VMODULES='C:\Users\MR\Projects'
# sh
export VMODULES=$HOME/Projects
```

```v
import harfara.easy

fn main() {
	bm := easy.render_text(easy.RenderOptions{
		font_path: 'testdata/fonts/Amiri-Regular.ttf'
		text:      'Hello سلام'
	}) or {
		panic(err)
	}
	println('bitmap ${bm.width}x${bm.height} ink=${bm.ink_sum()}')
}
```

## First program, the easy way

`RenderOptions` names a font file and a string; `size` (points, default
16.0) and `dpi` (default 96.0) size the em square as `size * dpi / 72`.
Direction is read from the text. Anything that cannot shape is an error,
never silent empty output:

```v
import harfara.easy

fn main() {
	shaped := easy.shape_text(easy.RenderOptions{
		font_path: 'testdata/fonts/Amiri-Regular.ttf'
		text:      'AV'
	}) or {
		panic(err)
	}
	for g in shaped {
		println('gid ${g.gid} cluster ${g.cluster} advance ${g.advance}')
	}
	laid := easy.layout_text(easy.RenderOptions{
		font_path: 'testdata/fonts/Amiri-Regular.ttf'
		text:      'AV'
	}) or {
		panic(err)
	}
	for g in laid {
		println('gid ${g.gid} at ${g.x},${g.y}')
	}
}
```

`shape_text` answers glyphs, clusters and advances with no positions;
`layout_text` answers the same glyphs positioned left to right, each naming
the font that drew it. See [the Easy Mode tests](../easy_test.v) for the
pinned numbers.

## The full API, for advanced use

Easy Mode covers one font, default features and one unwrapped line. When
you need a fallback chain, per-run script or language overrides,
discretionary features, wrapping, measuring, vertical text or per-stage
control, reach for the same calls Easy Mode is built on
([USAGE.md](../USAGE.md) is the five-minute path):

```v
import harfara.layout
import harfara.shape

fn main() {
	ctx := shape.new_context()
	fs := shape.new_font_set()
	fs.add(shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or { panic(err) })
	line := layout.layout_paragraph(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0)
	println('width: ${line.width:.2f} glyphs: ${line.glyphs.len}')
}
```

## Where next

One task per guide, each with a complete runnable program, its expected
output, and the test that pins it: [loading a font](guides/load-font.md),
[shaping](guides/shape-text.md), [laying out](guides/layout-paragraph.md),
[rasterizing](guides/rasterize-glyphs.md), [bidi and Arabic](guides/bidi-and-arabic.md),
[variable fonts](guides/variable-fonts.md), [color fonts](guides/color-fonts.md),
[subsetting](guides/subsetting.md), [legacy fonts](guides/legacy-fonts.md).
[API.md](../API.md) is the full reference; [architecture](architecture.md)
explains how a paragraph flows through the pipeline.
