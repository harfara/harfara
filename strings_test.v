module harfara

import os
import harfara.shape
import harfara.layout

// String entry points and UTF-8 byte mapping.
//
// layout/strings.v is a thin wrapper over the rune-indexed pipeline: these
// tests pin that the wrappers pass everything through unchanged, and that
// byte_offset_of_rune walks bytes exactly the way text.runes() decodes
// them — one rune per valid sequence, one U+FFFD per invalid byte, past
// U+10FFFF refused the way the language refuses it.
//
// This copy of the helpers lives here because `v test <single_file>`
// compiles that file and not its siblings, so a helper in another test file
// is one this file cannot see.

fn corpus_font_path(name string) ?string {
	mut dirs := []string{}
	for d in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts', windows_font_dir()] {
		if d != '' && d !in dirs {
			dirs << d
		}
	}
	for dir in dirs {
		p := os.join_path(dir, name)
		if os.exists(p) {
			return p
		}
	}
	return none
}

fn corpus_font_bytes(name string) ?[]u8 {
	p := corpus_font_path(name) or { return none }
	return os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
}

$if windows {
	fn windows_font_dir() string {
		return 'C:\\Windows\\Fonts'
	}
} $else {
	fn windows_font_dir() string {
		return ''
	}
}

fn skip_missing(name string) {
	line := 'SKIP ${name} is in neither testdata/fonts nor the platform font directory'
	path := os.getenv('HARFARA_SKIP_LOG')
	if path != '' {
		mut f := os.open_append(path) or { return }
		f.writeln(line) or { return }
		f.close()
		return
	}
	println(line)
}

fn str_amiri() ?&shape.Font {
	data := corpus_font_bytes('Amiri-Regular.ttf') or {
		skip_missing('Amiri-Regular.ttf')
		return none
	}
	return shape.load_font_bytes(data) or { panic('Amiri-Regular.ttf: ${err}') }
}

fn assert_same_line(a layout.Line, b layout.Line, what string) {
	assert a.glyphs.len == b.glyphs.len, '${what}: ${a.glyphs.len} vs ${b.glyphs.len} glyphs'
	for i, g in a.glyphs {
		h := b.glyphs[i]
		assert g.gid == h.gid && g.cluster == h.cluster, '${what} glyph ${i}: ${g.gid}/${g.cluster} vs ${h.gid}/${h.cluster}'
		assert g.x == h.x && g.y == h.y && g.advance == h.advance, '${what} glyph ${i} moved'
	}
	assert a.width == b.width, '${what} width ${a.width} vs ${b.width}'
}

fn test_strings_layout_equivalence() {
	f := str_amiri() or { return }
	ctx := shape.new_context()
	mut fs := shape.new_font_set()
	fs.add(f)
	for text in ['Hello', 'سلام', 'Hello سلام', 'a\xffb', ''] {
		r := layout.layout_paragraph(ctx, text.runes(), .auto, fs, 32.0)
		s := layout.layout_paragraph_str(ctx, text, .auto, fs, 32.0)
		assert_same_line(r, s, 'layout_paragraph ${text}')
		m := layout.measure_paragraph(ctx, text.runes(), .auto, fs, 32.0)
		ms := layout.measure_paragraph_str(ctx, text, .auto, fs, 32.0)
		assert m == ms, 'measure_paragraph ${text}: ${m} vs ${ms}'
		rb := layout.break_opportunities(ctx, text.runes(), true)
		sb := layout.break_opportunities_str(ctx, text, true)
		assert rb.len == sb.len, 'breaks ${text}: ${rb.len} vs ${sb.len}'
		for i in 0 .. rb.len {
			assert rb[i] == sb[i], 'break ${i} of ${text}'
		}
	}
	// The option-bearing forms agree too.
	mut opts := layout.LayoutOptions{
		letter_spacing: 1.5
		features:       ['-calt']
	}
	r := layout.layout_paragraph_with(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0, &opts)
	s := layout.layout_paragraph_str_with(ctx, 'Hello سلام', .auto, fs, 32.0, &opts)
	assert_same_line(r, s, 'layout_paragraph_with')
	w := layout.wrap_paragraph_with(ctx, 'Hello world سلام دنیا'.runes(), .auto, fs, 32.0,
		200.0, &opts)
	ws := layout.wrap_paragraph_str_with(ctx, 'Hello world سلام دنیا', .auto, fs, 32.0,
		200.0, &opts)
	assert w.len == ws.len, 'wrap count ${w.len} vs ${ws.len}'
	for i in 0 .. w.len {
		assert w[i].from == ws[i].from && w[i].to == ws[i].to, 'wrap ${i} range'
		assert_same_line(w[i].line, ws[i].line, 'wrap ${i}')
	}
}

fn test_strings_byte_offsets() {
	// Hand-pinned cases: (text, index, want byte offset).
	ascii := 'Hello'
	assert layout.byte_offset_of_rune(ascii, 0) == 0
	assert layout.byte_offset_of_rune(ascii, 4) == 4
	assert layout.byte_offset_of_rune(ascii, 5) == 5, 'one past the end is the length'
	assert layout.byte_offset_of_rune(ascii, 6) == -1, 'past the end is -1, not clamped'
	assert layout.byte_offset_of_rune(ascii, -1) == -1, 'negative is -1'
	two := 'é'
	assert layout.byte_offset_of_rune(two, 0) == 0
	assert layout.byte_offset_of_rune(two, 1) == 2
	assert layout.byte_offset_of_rune(two, 2) == -1
	cjk := '日本'
	assert layout.byte_offset_of_rune(cjk, 0) == 0
	assert layout.byte_offset_of_rune(cjk, 1) == 3
	assert layout.byte_offset_of_rune(cjk, 2) == 6
	emoji := '😀'
	assert layout.byte_offset_of_rune(emoji, 0) == 0
	assert layout.byte_offset_of_rune(emoji, 1) == 4
	assert layout.byte_offset_of_rune('', 0) == 0, 'empty text, index 0 is offset 0'
	assert layout.byte_offset_of_rune('', 1) == -1, 'empty text, index 1 is -1'
	// Invalid bytes decode to one U+FFFD each, the way runes() decodes
	// them, so each one owns exactly one index and one byte.
	bad := 'a\xffb'
	assert bad.runes().len == 3, 'a, FFFD, b'
	assert layout.byte_offset_of_rune(bad, 0) == 0
	assert layout.byte_offset_of_rune(bad, 1) == 1
	assert layout.byte_offset_of_rune(bad, 2) == 2
	assert layout.byte_offset_of_rune(bad, 3) == 3
	assert layout.byte_offset_of_rune(bad, 4) == -1
}

fn test_strings_byte_offsets_adversarial() {
	// Every input decodes to exactly runes().len indices, each offset
	// starts the rune runes()[i], and index count answers text.len.
	mut cases := []string{}
	cases << 'Hello'
	cases << 'é'
	cases << '日本語'
	cases << '😀😃'
	cases << 'aéb日本😀z'
	cases << 'a\xffb'
	cases << '\xff\xfe'
	cases << '\xC3'
	cases << '\xE2\x82'
	cases << '\xC0\xAF'
	cases << '\xED\xA0\x80'
	cases << '\x80'
	cases << '\xF5'
	cases << '\xF4\x90\x80\x80'
	cases << '\xF4\x8F\xBF\xBF'
	cases << '\xC3\x28'
	cases << 'a\xff日\xfe😀\xC3'
	for text in cases {
		runes := text.runes()
		for i in 0 .. runes.len + 1 {
			off := layout.byte_offset_of_rune(text, i)
			if i <= runes.len {
				assert off >= 0, '${i} of ${runes.len} in ${text.bytes()} must map'
				if i < runes.len {
					// The slice from this offset to the next decodes to
					// exactly rune i.
					next := layout.byte_offset_of_rune(text, i + 1)
					part := text[off..next].runes()
					assert part.len == 1 && part[0] == runes[i], 'offset ${i} of ${text.bytes()} slices rune ${runes[i]}'
				} else {
					assert off == text.len, 'index count answers the length for ${text.bytes()}'
				}
			} else {
				assert off == -1, 'past the end is -1 for ${text.bytes()}'
			}
		}
	}
}

fn test_strings_malformed_layout() {
	f := str_amiri() or { return }
	ctx := shape.new_context()
	mut fs := shape.new_font_set()
	fs.add(f)
	// Invalid bytes never panic the pipeline: they shape as U+FFFD, one
	// glyph per byte, with clusters naming the decoded indices.
	text := '\xff\xfe'
	line := layout.layout_paragraph_str(ctx, text, .ltr, fs, 32.0)
	assert line.glyphs.len == 2, 'two FFFD glyphs, got ${line.glyphs.len}'
	assert line.glyphs[0].cluster == 0 && line.glyphs[1].cluster == 1, 'clusters name decoded indices'
}
