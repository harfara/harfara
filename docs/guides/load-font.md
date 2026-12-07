# Load a font

A font file becomes a `shape.Font`: metrics, glyph lookup, rasterization.
All the engines below start here, and a program that cannot open its font
fails loudly instead of drawing `.notdef` boxes.

```v
import harfara.shape

fn main() {
	f := shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or {
		panic('cannot load font: ${err}')
	}
	println('units/em: ${f.units_per_em()} glyphs: ${f.num_glyphs()}')
	gid := f.glyph_index(`س`)
	println('seen is gid ${gid}, advance ${f.glyph_advance(gid, 32.0)} px at 32px')
	for t in f.tables() {
		println('${t.tag} ${t.length} bytes')
	}
	println('has GPOS: ${f.has_table('GPOS')}')
}
```

Expected output (Amiri-Regular.ttf, upem 1000):

```text
units/em: 1000 glyphs: 6710
seen is gid 1937, advance ... px at 32px
... (one line per table: cmap, head, hhea, ...; has GPOS: true)
```

`glyph_index` maps a character to a glyph (`u16`, zero is `.notdef`);
`codepoint_for` maps it back, answering the lowest of several characters
that share one glyph. A font the chain does not cover is a miss the
`FontSet` fallback answers, not a zero the caller draws — see
[load order and fallback](../README.md#using-it), and the table-directory
pins in `font_test.v`.
