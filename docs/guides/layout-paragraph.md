# Lay out a paragraph

Layout turns a shaped run into positioned glyphs: advances accumulated into
`x` left to right, `y` holding single-positioning shifts, marks sharing
their bases. Wrap the same run to a width, or measure it before drawing.

```v
import harfara.layout
import harfara.shape

fn main() {
	ctx := shape.new_context()
	f := shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or { panic(err) }
	fs := shape.new_font_set_of(f)
	line := layout.layout_paragraph(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0)
	println('width ${line.width:.2f} glyphs ${line.glyphs.len} ascent ${line.ascent:.2f}')
	for g in line.glyphs {
		println('gid ${g.gid} x ${g.x:.2f} adv ${g.advance:.2f} cluster ${g.cluster}')
	}
	for w in layout.wrap_paragraph(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0, 200.0) {
		println('wrap [${w.from}, ${w.to}): width ${w.line.width:.2f}')
	}
	m := layout.measure_paragraph(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0)
	println('min ${m.min_content_width:.2f} max ${m.max_content_width:.2f}')
}
```

Expected output (first lines; the full run is deterministic):

```text
width ... glyphs ... ascent ...
gid ... x ... adv ... cluster ...
...
wrap [0, ...): width ...
min ... max ...
```

`g.cluster` is the input character index, so a caret position survives
reordering; a ligature reports its first character. `from`/`to` are
half-open input ranges, which is how wrapped lines map back to the text.
Line spacing, letter and word spacing, alignment and wrap modes live in
`LayoutOptions` and its `_with` forms — the box and the line must be sized
with the same options or they disagree about the width of the same text.
Pinned by `layout_test.v` (with `wrap_paragraph`, `measure_paragraph` and
the align/justify/hyphen suites beside it).
