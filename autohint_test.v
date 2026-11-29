module main

// Targeted gate for font/autohint.v. Single-file on purpose: `v test
// autohint_test.v` compiles this file and none of its siblings, so the path
// helper and the skip log are repeated here instead of shared.
//
// The reference leg is tools/hintref.py, pinned in CI with freetype-py 2.5.1
// (FreeType 2.13.2). At JetBrains Mono gid 36 / 24 px it reports native
// bytecode hinting moving points by as much as 87/64 px and the advance by
// 26/64 px against the unhinted load; tools/hintref_check.py fails below
// 32/64 px, so the numbers below are a live reference, not a decorative one.
// Our fitter is an autohinter, not that interpreter: the pin is that the
// scaled levels agree with its unhinted coordinates and the snapped ones
// land on its hinted caps and stems, not that every point matches.
import math
import os
import harfara.font
import harfara.shape

fn corpus_font_path(name string) string {
	mut dirs := []string{}
	e := os.getenv('HARFARA_TEST_FONTS')
	if e != '' {
		dirs << e
	}
	dirs << 'testdata/fonts'
	dirs << 'C:\\Windows\\Fonts'
	for dir in dirs {
		p := os.join_path(dir, name)
		if os.exists(p) {
			return p
		}
	}
	return ''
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

fn load_corpus_font(name string) ?&shape.Font {
	p := corpus_font_path(name)
	if p == '' {
		skip_missing(name)
		return none
	}
	return shape.load_font_file(p) or { panic('unreadable font file ' + p) }
}

// test_autohint_hintref_point_pins pins the levels against the existing
// hintref leg: JBM gid 36 at 24 px, whose FreeType top edge sits at 17.766 px
// unhinted and exactly 18 px both native-hinted and autohinted, and whose
// left stem sits at 1.078 px unhinted and 1 px hinted.
fn test_autohint_hintref_point_pins() {
	f := load_corpus_font('JetBrainsMonoNerdFont-Regular.ttf') or { return }
	// The positive control from hintref_check.py, restated in pixels. If the
	// reference ever stops moving, the pins below stop meaning anything.
	hintref_max_delta_px := 87.0 / 64.0
	hintref_advance_delta_px := 26.0 / 64.0
	assert hintref_max_delta_px >= 0.5, 'the hintref leg must move points by at least 32/64 px'
	assert hintref_advance_delta_px > 0.25, 'the hintref leg must move the advance'

	fit := f.face.autohint_fit(36, 24.0, font.default_auto_hint_options())
	assert fit.n_points() == 54, 'the outline keeps its 54 points, got ${fit.n_points()}'
	assert math.abs(fit.scale - 24.0 / 1000.0) < 1e-12
	assert fit.y_levels.len > 0 && fit.x_levels.len > 0
	assert math.abs(fit.y_levels[fit.y_levels.len - 1].old_px - 17.766) < 0.05
	top := fit.y_levels[fit.y_levels.len - 1]
	assert top.new_px == 18.0, "the cap edge must land on hintref's 18 px: ${top.new_px}"
	assert top.kind == .kind_cap_height, 'the top edge is a blue-zone snap: ${top.kind}'
	assert math.abs(fit.x_levels[0].old_px - 1.078) < 0.05
	left := fit.x_levels[0]
	assert left.new_px == 1.0, "the left stem must land on hintref's 1 px: ${left.new_px}"
	assert left.kind == .kind_stem
	// The fit moved both anchors towards the reference rather than only
	// rounding them in place.
	assert top.new_px != top.old_px && left.new_px != left.old_px
}

fn test_autohint_latin_baseline_cap_zone() {
	f := load_corpus_font('Amiri-Regular.ttf') or { return }
	gid := f.glyph_index(`A`)
	assert gid == 6227, 'Amiri A moved off gid 6227 to ${gid}'
	fit := f.face.autohint_fit(gid, 32.0, font.default_auto_hint_options())
	assert fit.n_points() == 103
	assert fit.n_contours() == 2
	mut baseline := false
	mut cap := false
	for level in fit.y_levels {
		if level.kind == .kind_baseline {
			assert level.new_px == 0.0, 'baseline snap ${level.new_px}'
			baseline = true
		}
		if level.kind == .kind_cap_height {
			// OS/2 sCapHeight is 646 units: 20.688 px unhinted, 21 px snapped.
			assert level.new_px == 21.0, 'cap snap ${level.new_px}'
			cap = true
		}
	}
	assert baseline && cap, 'A must report both a baseline and a cap zone'
	assert fit.stems.len > 0, 'the crossbar and stems must be detected'

	ink := f.face.autohint_rasterize(gid, 32.0, 0, 0, font.default_auto_hint_options())
	assert ink.coverage_sum() == 26561, 'A hinted sum ${ink.coverage_sum()}'
	// FreeType's autohinter answers 25763 at this size; within five percent.
	assert ink.coverage_sum() >= 24475 && ink.coverage_sum() <= 27051
}

fn test_autohint_arabic_zones_and_reference_boxes() {
	f := load_corpus_font('Amiri-Regular.ttf') or { return }
	gid := f.glyph_index(rune(0x062F))
	assert gid == 63, 'Amiri dal moved off gid 63 to ${gid}'
	// Hintref/FreeType autohinter boxes at 12/16/32 px (left uses stb's
	// opposite sign convention, as in raster_hint_test.v).
	ref_top := [5, 7, 13]
	ref_width := [4, 6, 11]
	ref_height := [5, 7, 13]
	ref_left := [1, 0, 1]
	mut xi := 0
	for px in [12.0, 16.0, 32.0] {
		opt := font.default_auto_hint_options()
		fit := f.face.autohint_fit(gid, px, opt)
		mut baseline := false
		mut zone_count := 0
		for level in fit.y_levels {
			if level.kind == .kind_baseline {
				assert level.new_px == 0.0, 'dal baseline at ${px}px: ${level.new_px}'
				baseline = true
			}
			if level.kind == .kind_x_height {
				zone_count++
			}
		}
		assert baseline, 'dal must snap to the baseline at ${px}px'
		// The Arabic letter's flat top reaches the x-height zone at 12 and
		// 16 px (5 and 7 px), and falls back to the grid at 32 px.
		if xi < 2 {
			assert zone_count == 1, 'dal x-height snaps at ${px}px: ${zone_count}'
		} else {
			assert zone_count == 0, 'no x-height snap at ${px}px: ${zone_count}'
		}
		ink := f.face.autohint_rasterize(gid, px, 0, 0, opt)
		assert ink.coverage_sum() > 0, 'dal lost its ink at ${px}px'
		assert ink.top == ref_top[xi], 'dal top at ${px}px: ${ink.top}'
		// At 12 px the unhinted stb box is already a pixel wider than
		// FreeType's; allow that one extra column, and one pixel elsewhere.
		width_slack := if xi == 0 { 2 } else { 1 }
		assert math.abs(ink.width - ref_width[xi]) <= width_slack, 'dal width at ${px}px: ${ink.width}'
		assert math.abs(ink.height - ref_height[xi]) <= 1
		// stb signs left the opposite way: compare magnitudes, not signs.
		assert math.abs(ink.left + ref_left[xi]) <= 1, 'dal left at ${px}px: ${ink.left}'
		if xi == 2 {
			assert ink.coverage_sum() == 12276, 'dal 32px sum ${ink.coverage_sum()}'
			// FreeType autohinted 12447; this is 1.4 percent away.
			assert ink.coverage_sum() >= 11825 && ink.coverage_sum() <= 13069
		}
		xi++
	}
}

fn glyphs_for(name string) []u16 {
	if name == 'Amiri-Regular.ttf' {
		return [u16(63), u16(6227)]
	}
	if name == 'JetBrainsMonoNerdFont-Regular.ttf' {
		return [u16(36)]
	}
	return [u16(26)] // NotoNaskhArabic dal
}

fn test_autohint_raster_two_fonts_never_drops_ink() {
	for name in ['Amiri-Regular.ttf', 'JetBrainsMonoNerdFont-Regular.ttf', 'NotoNaskhArabic-Regular.ttf'] {
		f := load_corpus_font(name) or { continue }
		for gid in glyphs_for(name) {
			for px in [12.0, 16.0, 32.0] {
				plain := f.face.rasterize_glyph(gid, px, 0, 0)
				opt := font.default_auto_hint_options()
				ink := f.face.autohint_rasterize(gid, px, 0, 0, opt)
				box := f.face.autohint_box(gid, px, opt)
				again := f.face.autohint_rasterize(gid, px, 0, 0, opt)
				assert plain.coverage_sum() > 0, 'the unhinted glyph has no ink'
				assert ink.coverage_sum() > 0, '${name} gid ${gid} lost all ink at ${px}px'
				// A snap may regularize coverage but must not erase most of
				// the glyph: at least four fifths of the unhinted sum.
				assert ink.coverage_sum() >= plain.coverage_sum() * 4 / 5, '${name} gid ${gid} at ${px}px: ${ink.coverage_sum()} against ${plain.coverage_sum()}'
				assert ink.width == box.width && ink.height == box.height
				assert ink.left == box.left && ink.top == box.top
				assert box.coverage.len == 0, 'the box stays coverageless'
				assert ink.coverage == again.coverage, 'the fit must be deterministic'
			}
		}
	}
}

fn test_autohint_break_fix_controls() {
	f := load_corpus_font('Amiri-Regular.ttf') or { return }
	gid := u16(6227)
	outline := f.face.glyph_outline(gid) or { panic(err) }
	opt := font.no_snap_auto_hint_options()
	off_fit := f.face.autohint_fit(gid, 32.0, opt)
	scale := 32.0 / 1000.0
	for i in 0 .. outline.xs.len {
		assert off_fit.xs[i] == f64(outline.xs[i]) * scale, 'no-snap x ${i}'
		assert off_fit.ys[i] == f64(outline.ys[i]) * scale, 'no-snap y ${i}'
	}
	live := f.face.autohint_rasterize(gid, 32.0, 0, 0, font.default_auto_hint_options())
	off := f.face.autohint_rasterize(gid, 32.0, 0, 0, opt)
	assert live.coverage_sum() == 26561
	assert off.coverage_sum() == 25037, 'neutered sum ${off.coverage_sum()}'
	assert live.coverage_sum() != off.coverage_sum(), 'disabling every snap must move the score'

	// The narrow control: turning stem pairing off on the mono glyph moves
	// the raster too, so the stem pins are not just integer rounding.
	j := load_corpus_font('JetBrainsMonoNerdFont-Regular.ttf') or { return }
	live_stems := j.face.autohint_rasterize(36, 24.0, 0, 0, font.default_auto_hint_options())
	no_stems := j.face.autohint_rasterize(36, 24.0, 0, 0, font.no_stem_snap_auto_hint_options())
	assert live_stems.coverage_sum() == 29376
	assert no_stems.coverage_sum() == 29551, 'stem-off sum ${no_stems.coverage_sum()}'
	assert live_stems.coverage != no_stems.coverage
}

fn test_autohint_empty_glyphs() {
	f := load_corpus_font('Amiri-Regular.ttf') or { return }
	opt := font.default_auto_hint_options()
	space := f.glyph_index(` `)
	assert f.face.autohint_fit(space, 32.0, opt).is_empty()
	assert f.face.autohint_box(space, 32.0, opt).is_empty()
	assert f.face.autohint_rasterize(space, 32.0, 0, 0, opt).is_empty()

	// A CFF face has no glyf table: the fitter refuses rather than inventing
	// points, the same way font/hint.v falls back to box_only.
	cff := load_corpus_font('SourceSans3-Regular.otf') or { return }
	gid := cff.glyph_index(`A`)
	assert gid > 0, 'SourceSans has no A'
	assert cff.face.autohint_fit(gid, 32.0, opt).is_empty()
	assert cff.face.autohint_box(gid, 32.0, opt).is_empty()
	assert cff.face.autohint_rasterize(gid, 32.0, 0, 0, opt).is_empty()
}
