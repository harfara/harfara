module harfara

import os
import fontstash
import harfara.shape

// gg / stb_truetype coexistence: HarfAra and gg's text backend in one binary.
//
// Both sides vendor stb_truetype: gg through vlib fontstash, HarfAra through
// font/stbtt.c.v. Each includes the implementation with STBTT_STATIC, so the
// two copies have internal linkage and link side by side instead of
// colliding as duplicate symbols. This file proves it beyond compiling:
// one program initializes both rasterizers from the same font bytes and
// draws with each.
//
// fontstash is imported rather than gg itself because the text backend is
// where the shared header lives; gg renders text through this same
// Context, so a binary proving fontstash + HarfAra coexist proves the gg
// configuration the conflict was reported against. fontstash needs no
// window and no GPU state — create_internal owns its atlas — which is what
// keeps this test headless on every CI runner.
//
// This copy of the helpers lives here because `v test <single_file>`
// compiles that file and not its siblings, so a helper in another test file
// is one this file cannot see.

fn coexit_corpus_bytes(name string) ?[]u8 {
	for dir in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts', coexit_windows_fonts()] {
		if dir == '' {
			continue
		}
		p := os.join_path(dir, name)
		if os.exists(p) {
			return os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
		}
	}
	line := 'SKIP ${name} is in neither testdata/fonts nor the platform font directory'
	path := os.getenv('HARFARA_SKIP_LOG')
	if path != '' {
		mut f := os.open_append(path) or { return none }
		f.writeln(line) or { return none }
		f.close()
		return none
	}
	println(line)
	return none
}

$if windows {
	fn coexit_windows_fonts() string {
		return 'C:\\Windows\\Fonts'
	}
} $else {
	fn coexit_windows_fonts() string {
		return ''
	}
}

// ink_sum totals a harfara coverage bitmap: positive means the rasterizer
// ran and the glyph has ink.
fn ink_sum(bits []u8) u64 {
	mut total := u64(0)
	for c in bits {
		total += c
	}
	return total
}

fn test_gg_fontstash_coexistence() {
	data := coexit_corpus_bytes('Amiri-Regular.ttf') or { return }
	// HarfAra's own copy, straight from the same bytes.
	hf := shape.load_font_bytes(data) or { panic('Amiri-Regular.ttf: ${err}') }
	gid := hf.glyph_index(`H`)
	assert gid != 0, 'Amiri has a Latin H'
	adv := hf.glyph_advance(gid, 32.0)
	assert adv > 0, 'H advances the pen: ${adv}'
	bmp := hf.rasterize(gid, 32.0, 0, 0)
	assert !bmp.is_empty(), 'H rasterizes to a box'
	assert ink_sum(bmp.coverage) > 0, 'H has ink through the HarfAra copy'
	// gg's copy, through fontstash: same bytes, separate decoder state.
	mut fons := fontstash.create_internal(&C.FONSparams{
		width:  i32(512)
		height: i32(512)
		flags:  0
	})
	assert fons != unsafe { nil }, 'fontstash context creates'
	font_id := fons.add_font_mem('amiri-coexist', data.clone(), true)
	assert font_id != fontstash.invalid, 'fontstash parses the same bytes'
	fons.set_font(font_id)
	fons.set_size(32)
	mut bounds := [f32(0), 0, 0, 0]!
	advance := fons.text_bounds(0, 0, 'H', &bounds[0])
	assert advance > 0, 'H advances through the fontstash copy: ${advance}'
	fontstash.delete_internal(fons)
}
