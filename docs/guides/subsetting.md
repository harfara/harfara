# Subset a font

Subsetting rebuilds a font around the glyphs one run needs: shape the text
through the engine, keep the ids it names (plus `.notdef`, always), and
write the file back out. The subsetter verifies by reloading: a subset that
shapes differently is an error, not a small success.

```v
import harfara.layout
import harfara.shape
import harfara.subset
import os

fn main() {
	data := os.read_bytes('testdata/fonts/Amiri-Regular.ttf') or { panic(err) }
	f := shape.load_font_bytes(data) or { panic(err) }
	ctx := shape.new_context()
	fs := shape.new_font_set_of(f)
	line := layout.layout_paragraph(ctx, 'AV'.runes(), .ltr, fs, 32.0)
	mut gids := []u16{}
	for g in line.glyphs {
		if g.gid !in gids {
			gids << g.gid
		}
	}
	sub := subset.subset_font(f, gids) or { panic(err) }
	os.write_file('subset.ttf', sub.bytes.bytestr()) or { panic(err) }
	back := shape.load_font_bytes(sub.bytes) or { panic(err) }
	bfs := shape.new_font_set_of(back)
	again := layout.layout_paragraph(ctx, 'AV'.runes(), .ltr, bfs, 32.0)
	println('kept ${gids.len} of ${f.num_glyphs()} glyphs; ${data.len} -> ${sub.bytes.len} bytes')
	println('reshaped: ${again.glyphs.map(it.gid)} vs original ${line.glyphs.map(it.gid)}')
}
```

Expected output (counts depend on the run's ligatures and mark compositions,
not on the alphabet):

```text
kept ... of ... glyphs; ... -> ... bytes; reloads with ... glyphs
```

The closure keeps more than the seed: composites name their components, a
lam-alef names its letters, a COLR base names its layers — dropping any of
them draws a rule the subset can no longer fire. CFF rebuilds land verbatim
(glyph outlines are kept, not re-encoded); CFF2 and CID-keyed faces have
their own entry points, and what cannot be rebuilt is refused with its
reason. Pinned by `subset_test.v` (plus `subset_cff_test.v` and
`subset_color_test.v`), which reload every subset and re-shape through it.
