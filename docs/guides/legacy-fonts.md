# Legacy fonts

Old fonts kern through a `kern` table — ordered `(left, right, value)`
triples in glyph ids — instead of GPOS pair adjustments. The engine reads
its tables from the directory but applies no `kern` table: a font with only
a `kern` table draws unkerned. No corpus font carries one, so this page
shows how to tell, not how to kern.

```v
import harfara.shape

fn main() {
	f := shape.load_font_file('testdata/fonts/Amiri-Regular.ttf') or { panic(err) }
	for t in f.tables() {
		if t.tag == 'kern' {
			println('kern table: ${t.length} bytes (read, never applied)')
		}
	}
	if f.kerns('latn', '') {
		println('GPOS kerns latin here')
	}
	println('done')
}
```

Expected output (Amiri has GPOS kerning and no `kern` table):

```text
GPOS kerns latin here
done
```

`font.kerns` asks whether the font kerns; `font.kern_offset` asks what it
does to a pair — both read GPOS only. A legacy table, when a font carries
one, is visible in `tables()` and nowhere else: the shaping pass never
consults it, so the only honest answer for a kern-only font today is the
unkerned line. Format-0 ordered pairs (the Microsoft variant) are the ones
old fonts actually kern with; vertical subtables, the class-based format 2
and Apple's override bit would not apply either way. Table reading itself
is pinned by `font_test.v`; an opt-in is tracked as future work.
