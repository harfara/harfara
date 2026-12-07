# Shape text

Shaping turns characters into positioned glyphs: joining forms, GSUB
substitutions, then advances and placements from GPOS. `easy.shape_text`
answers the shaping half — glyphs, clusters and advances, no positions — so
measuring needs no second layout. (`easy.layout_text` adds the positions;
`layout.layout_paragraph` is the same call with every option.)

```v
import harfara.easy

fn main() {
	gs := easy.shape_text(easy.RenderOptions{
		font_path: 'testdata/fonts/Amiri-Regular.ttf'
		text:      'AV'
	}) or {
		panic(err)
	}
	for g in gs {
		println('gid ${g.gid} cluster ${g.cluster} advance ${g.advance}')
	}
}
```

Expected output (Amiri, default 16 pt at 96 dpi):

```text
gid ... cluster 0 advance ...
gid ... cluster 1 advance ...
```

The advances already include kerning: Amiri kerns Latin `AV` by −62 design
units through GPOS, folded in before anything is placed. A ligature reports
the first character it covers in `cluster`, so a caller can map any glyph
back to the text; a mark shares its base's `cluster` and carries no advance
of its own. What the run can reach is decided per script and language system
(`script_lang_test.v`); the joining forms and substitutions themselves are
pinned by `joining_test.v` and `gsub_test.v`, the advances by
`easy_test.v`.
