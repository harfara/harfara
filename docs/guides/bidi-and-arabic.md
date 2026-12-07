# Bidi and Arabic

Text arrives in logical order and draws in visual order. `resolve_paragraph`
runs UAX #9 over the runes: paragraph level, per-character levels, which
characters are visible, and the visual-order permutation. Joining
(`shape/joining.v`, UAX #53) then picks each Arabic letter's isolated,
initial, medial or final shape before GSUB and GPOS run.

```v
import harfara.shape

fn main() {
	ctx := shape.new_context()
	b := shape.resolve_paragraph(ctx.properties, 'Hello سلام 123'.runes(), .auto)
	println('paragraph level ${b.paragraph_level}')
	println('visual order ${b.visual_order}')
	println('levels ${b.levels}')
}
```

Expected output (`.auto` reads the direction from the first strong
character, so this paragraph is left to right):

```text
paragraph level ...
visual order [...]
levels [...]
```

`visual_order[0]` is the leftmost character; walk it and skip the entries
`visible` marks false (formatting controls removed by rule X9). A mark
takes its base's script rather than answering inherited, which is what
routes it to the right font in a mixed line. The joining forms, the
presentation-form cmap answers, and the lam-alef fusion are pinned by
`joining_test.v`; GSUB joining by `joining_gsub_test.v`; direction and
mirroring by `bidi_test.v`.
