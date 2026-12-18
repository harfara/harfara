# Rasterize glyphs

Rasterization turns one glyph at one size into an 8-bit coverage bitmap,
positioned by the line: the bitmap's own (0, 0) belongs at pen minus `left`
on the baseline minus `top`, with `top` positive upwards. Subpixel offsets
snap the position to quarter-pixel bins (four is one whole pixel).

```v
import harfara.shape

fn main() {
	f := shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or { panic(err) }
	gid := f.glyph_index(`A`)
	bm := f.rasterize(gid, 32.0, 0, 0)
	mut ink := u64(0)
	for v in bm.coverage {
		ink += u64(v)
	}
	println('box ${bm.width}x${bm.height} at (${bm.left},${bm.top}) ink ${ink}')
}
```

Expected output:

```text
box ... ink ...
```

An empty glyph reports an empty box and no coverage rather than an error;
`is_empty` tells the two apart before compositing. The ink is coverage,
not alpha over a background — compositing stays the caller's, usually a
max() over the destination the way the differential harness reads it.
`render_text` in `harfara.easy` does the whole line: layout, one rasterize
per glyph, and the placement math above. Pinned by `box_agreement_test.v` beside
FreeType and Pillow.
