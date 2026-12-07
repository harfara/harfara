module harfara

import harfara.easy
import harfara.shape
import harfara.layout
import math
import os

// Tests for Easy Mode: the three-call surface over the full API.
//
// Every expectation below is also expressible through the full API, which is
// the point — Easy Mode adds no shaping decisions, so a test that shapes the
// same text both ways must agree. The break-fix control is the error paths:
// empty text, an unreadable font and a nonsense size must fail rather than
// draw nothing, because silent empty output is how a broken easy path would
// look like a working one.
//
// Numeric assertions run at em == upem (size 750, dpi 96 on this 1000-upm
// face), where advances are whole design units and need no epsilon.

fn easy_font_path() string {
	return os.join_path('testdata', 'fonts', 'Amiri-Regular.ttf')
}

fn easy_upem_opts(text string) easy.RenderOptions {
	return easy.RenderOptions{
		font_path: easy_font_path()
		text:      text
		size:      750
		dpi:       96
	}
}

fn test_easy_shape_text_answers_gids_clusters_advances() {
	got := easy.shape_text(easy_upem_opts('AV')) or { panic('shape_text failed: ${err}') }
	assert got.len == 2, 'AV shapes to two glyphs, got ${got.len}'
	f := shape.load_font_file(easy_font_path()) or { panic(err) }
	assert f.units_per_em() == 1000, 'Amiri is a 1000-upm face'
	assert got[0].gid == f.glyph_index(`A`), 'first gid is A'
	assert got[1].gid == f.glyph_index(`V`), 'second gid is V'
	assert got[0].cluster == 0 && got[1].cluster == 1, 'clusters name the input'
	// Amiri kerns Latin AV by -62 design units (pinned by gpos_kern_test.v);
	// at em == upem the advance reads back whole.
	nat := f64(f.face.glyph_advance_units(got[0].gid))
	assert got[0].advance == nat - 62.0, 'GPOS kern is folded in, got ${got[0].advance}'
	assert !got[0].is_mark && !got[1].is_mark, 'letters are not marks'
}

fn test_easy_layout_text_places_glyphs() {
	got := easy.layout_text(easy_upem_opts('AV')) or { panic('layout_text failed: ${err}') }
	assert got.len == 2, 'two positioned glyphs, got ${got.len}'
	assert got[0].x == 0.0, 'the first glyph starts at the pen'
	assert got[1].x == got[0].advance, 'the second starts where the first ends'
	assert got[0].y == 0.0 && got[1].y == 0.0, 'a Latin line sits on the baseline'
	assert got[0].font != none, 'a positioned glyph names its font, so it stays drawable'
	// Same text through the full API agrees glyph for glyph: Easy Mode adds
	// no decisions of its own.
	ctx := shape.new_context()
	f := shape.load_font_file(easy_font_path()) or { panic(err) }
	fs := shape.new_font_set_of(f)
	line := layout.layout_paragraph(ctx, 'AV'.runes(), .ltr, fs, 1000.0)
	assert line.glyphs.len == got.len, 'same glyph count'
	for i in 0 .. got.len {
		assert got[i].gid == line.glyphs[i].gid, 'gid ${i}'
		assert got[i].advance == line.glyphs[i].advance, 'advance ${i}'
		assert got[i].x == line.glyphs[i].x, 'x ${i}'
	}
}

fn test_easy_render_text_draws_visible_ink() {
	bm := easy.render_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'AV'
	}) or { panic('render_text failed: ${err}') }
	assert bm.width > 0 && bm.height > 0, 'the ink box has size'
	assert bm.coverage.len == bm.width * bm.height, 'coverage fills the box'
	assert bm.ink_sum() > 1000, 'visible output is positive ink, got ${bm.ink_sum()}'
	// The bitmap is the line's ink box, and its width is the pen travel:
	// shaping the same text and summing advances must agree exactly.
	got := easy.layout_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'AV'
	}) or { panic(err) }
	mut total := 0.0
	for g in got {
		total += g.advance
	}
	// ceil() of the pen travel is the bitmap width; int() of a whole f64 is exact.
	assert bm.width == int(math.ceil(total)), 'width is the pen travel, got ${bm.width} vs ${total}'
}

fn test_easy_renders_rtl() {
	bm := easy.render_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'سلام'
	}) or { panic('render_text failed: ${err}') }
	assert bm.ink_sum() > 1000, 'Arabic draws visible ink, got ${bm.ink_sum()}'
	got := easy.layout_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'سلام'
	}) or { panic(err) }
	assert got.len > 0, 'shaped glyphs exist'
}

fn test_easy_scales_with_size_and_dpi() {
	small := easy.render_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'A'
		size:      16.0
		dpi:       96.0
	}) or { panic(err) }
	big := easy.render_text(easy.RenderOptions{
		font_path: easy_font_path()
		text:      'A'
		size:      32.0
		dpi:       96.0
	}) or { panic(err) }
	// Doubling the points doubles the pixels, up to the ceil() both sides
	// round through: a one-pixel band either way.
	assert big.width >= small.width * 2 - 1 && big.width <= small.width * 2 + 1, 'width doubles, got ${small.width} vs ${big.width}'
	assert big.height >= small.height * 2 - 1 && big.height <= small.height * 2 + 1, 'height doubles, got ${small.height} vs ${big.height}'
	assert big.ink_sum() > small.ink_sum(), 'and more pixels carry ink'
}

fn test_easy_refuses_nothing_to_draw() {
	empty := easy.RenderOptions{
		font_path: easy_font_path()
		text:      ''
	}
	easy.shape_text(empty) or {
		// expected: empty text must fail, not shape nothing
		return
	}
	assert false, 'empty text must fail, not shape nothing'
}

fn test_easy_refuses_nothing_to_lay_out() {
	empty := easy.RenderOptions{
		font_path: easy_font_path()
		text:      ''
	}
	easy.layout_text(empty) or {
		// expected: empty text must fail, not lay out nothing
		return
	}
	assert false, 'empty text must fail, not lay out nothing'
}

fn test_easy_refuses_nothing_to_render() {
	empty := easy.RenderOptions{
		font_path: easy_font_path()
		text:      ''
	}
	easy.render_text(empty) or {
		// expected: empty text must fail, not render nothing
		return
	}
	assert false, 'empty text must fail, not render nothing'
}

fn test_easy_refuses_an_unreadable_font() {
	missing := easy.RenderOptions{
		font_path: 'no-such-font.ttf'
		text:      'AV'
	}
	easy.render_text(missing) or {
		// expected: an unreadable font must fail
		return
	}
	assert false, 'an unreadable font must fail, not render nothing'
}

fn test_easy_refuses_a_zero_size() {
	tiny := easy.RenderOptions{
		font_path: easy_font_path()
		text:      'AV'
		size:      0
		dpi:       96.0
	}
	easy.render_text(tiny) or {
		// expected: a zero size must fail
		return
	}
	assert false, 'a zero size must fail, not render nothing'
}
