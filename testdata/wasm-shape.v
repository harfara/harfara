module main

// wasm-shape is the smallest program that exercises the whole claim the WASM
// spike cares about: read a committed font, shape an Arabic word, print the
// resulting glyph ids. tools/wasm_check.v compiles this file to wasm and tries
// to run the artifact; wasm_test.v asserts whatever that check measured.
//
// Usage (from the module root):
//	v -b wasm -o <out>.wasm testdata/wasm-shape.v

import harfara.shape
import harfara.layout

const font_path = 'testdata/fonts/Amiri-Regular.ttf'

fn main() {
	font := shape.load_font_file(font_path) or { panic('cannot open ${font_path}') }
	fs := shape.new_font_set_of(font)
	ctx := shape.new_context()
	// salam, as codepoints so no shell has to carry right-to-left text.
	cps := [rune(0x0633), rune(0x0644), rune(0x0627), rune(0x0645)]
	line := layout.layout_paragraph(ctx, cps, shape.Direction.rtl, fs, 32.0)
	for glyph in line.glyphs {
		println(glyph.gid)
	}
}
