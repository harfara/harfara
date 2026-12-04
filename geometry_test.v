module harfara

import os
import harfara.shape
import harfara.layout

// Text geometry: hit testing, caret positions and selection rectangles.
//
// This file pins the rules in layout/geometry.v: caret stops at glyph
// boundaries only (never inside a ligature), bidi-correct logical mapping
// with paragraph-side preference at seams, hit/caret agreement, and
// selection rects. Absolute pins name exact coordinates measured on the
// corpus fonts; the self-consistency helper below holds without an oracle:
// every boundary hit names a caret drawn at that boundary.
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

fn geo_amiri() ?&shape.Font {
	data := corpus_font_bytes('Amiri-Regular.ttf') or {
		skip_missing('Amiri-Regular.ttf')
		return none
	}
	return shape.load_font_bytes(data) or { panic('Amiri-Regular.ttf: ${err}') }
}

fn geo_noto_sc() ?&shape.Font {
	data := corpus_font_bytes('NotoSansSC-Variable.ttf') or {
		skip_missing('NotoSansSC-Variable.ttf')
		return none
	}
	return shape.load_font_bytes(data) or { panic('NotoSansSC-Variable.ttf: ${err}') }
}

fn geo_ctx_fs(f &shape.Font) (&shape.Context, &shape.FontSet) {
	ctx := shape.new_context()
	mut fs := shape.new_font_set()
	fs.add(f)
	return ctx, fs
}

// line_stops answers the boundary coordinates straight from the glyph
// boxes: slot i at glyph i's edge, slot n past the last glyph. The geometry
// module must agree with this independent walk.
fn line_stops(line layout.Line) []f64 {
	mut out := []f64{cap: line.glyphs.len + 1}
	for i in 0 .. line.glyphs.len {
		g := line.glyphs[i]
		out << if line.vertical { g.y } else { g.x }
	}
	if line.glyphs.len > 0 {
		g := line.glyphs[line.glyphs.len - 1]
		out << if line.vertical { g.y + g.advance } else { g.x + g.advance }
	} else {
		out << 0.0
	}
	return out
}

// assert_hit_consistent pins the contract between hit_test and caret_xy:
// hitting the caret drawn for p names a caret drawn at that same place.
// Weak duplicates share one caret across two coordinates (a seam's far
// edge, a fusion's snapped caret), so the round trip goes through whatever
// caret the hit names — and that caret must draw where the point was.
fn assert_hit_consistent(line layout.Line, n int) {
	for p in 0 .. n + 1 {
		cx, cy := line.caret_xy(p)
		h := if line.vertical { line.hit_test(0, cy) } else { line.hit_test(cx, 0) }
		q := caret_pos(h)
		qx, qy := line.caret_xy(q)
		want := if line.vertical { cy } else { cx }
		got := if line.vertical { qy } else { qx }
		assert got == want, 'caret ${p} at ${want} hits caret ${q} drawn at ${got}'
	}
}

fn approx(a f64, b f64) bool {
	d := a - b
	return d < 0.001 && d > -0.001
}

fn assert_stops(line layout.Line, want []f64) {
	stops := line_stops(line)
	assert stops.len == want.len, 'need one stop per slot, got ${stops}'
	for i, w in want {
		assert approx(stops[i], w), 'stop ${i} at ${stops[i]}, want ${w}'
	}
}

fn caret_pos(h layout.Hit) int {
	return h.index + if h.trailing { 1 } else { 0 }
}

fn test_geometry_ltr_carets() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	line := layout.layout_paragraph(ctx, 'Hello'.runes(), .ltr, fs, 32.0)
	assert !line.vertical, 'horizontal line must read horizontal'
	assert line.glyphs.len == 5, 'Hello is five glyphs, got ${line.glyphs.len}'
	assert_stops(line, [0.0, 22.016, 35.424, 43.392, 51.36, 67.264])
	for p in 0 .. 6 {
		cx, cy := line.caret_xy(p)
		assert cy == 0, 'horizontal caret has no y, got ${cy}'
		assert cx == line_stops(line)[p], 'caret ${p} at ${cx}'
	}
	cx0, _ := line.caret_xy(0)
	cx5, _ := line.caret_xy(5)
	assert cx0 == 0, 'caret 0 at the left edge, got ${cx0}'
	assert cx5 == line.width, 'caret 5 at the right edge ${line.width}, got ${cx5}'
	// Both halves of every boundary name its own caret.
	for p in 0 .. 6 {
		cx, _ := line.caret_xy(p)
		hb := line.hit_test(cx - 0.01, 0)
		ha := line.hit_test(cx + 0.01, 0)
		assert caret_pos(hb) == p, 'hit before caret ${p} names ${caret_pos(hb)}'
		assert caret_pos(ha) == p, 'hit after caret ${p} names ${caret_pos(ha)}'
	}
	// Outside the line clamps to the edge carets.
	assert caret_pos(line.hit_test(-4, 0)) == 0, 'hit left of the line names caret 0'
	assert caret_pos(line.hit_test(line.width + 4, 0)) == 5, 'hit past the line names caret 5'
	// The cross axis is ignored: a click far below still names the caret.
	assert line.hit_test(23, 500) == line.hit_test(23, 0), 'y must not move a horizontal hit'
	assert_hit_consistent(line, 5)
}

fn test_geometry_rtl_carets() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	text := 'سلام'.runes()
	line := layout.layout_paragraph(ctx, text, .rtl, fs, 32.0)
	assert !line.vertical, 'horizontal line must read horizontal'
	assert line.glyphs.len == 3, 'lam-alef fuses: 3 glyphs, got ${line.glyphs.len}'
	// Caret 0 at the right edge, caret 4 at the left; caret 2 sits inside
	// the lam-alef fusion and snaps to its edge, which caret 3 also names.
	stops := line_stops(line)
	assert_stops(line, [0.0, 14.464, 36.576, 54.752])
	cx0r, cyr := line.caret_xy(0)
	assert approx(cx0r, 54.752) && cyr == 0, 'RTL caret 0 at the right edge'
	cx1r, _ := line.caret_xy(1)
	assert approx(cx1r, 36.576), 'caret 1 before lam'
	cx2r, _ := line.caret_xy(2)
	assert approx(cx2r, 14.464), 'caret 2 snaps to the fusion edge'
	cx3r, _ := line.caret_xy(3)
	assert approx(cx3r, 14.464), 'caret 3 after the fusion'
	cx4r, _ := line.caret_xy(4)
	assert cx4r == 0, 'RTL caret 4 at the left edge'
	assert_hit_consistent(line, text.len)
}

fn test_geometry_mixed_bidi() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	text := 'Hello سلام'.runes()
	line := layout.layout_paragraph(ctx, text, .auto, fs, 32.0)
	// The seam between the runs ends both: caret 6 (after the space) and
	// caret 10 (after the final meem) share the space/meem edge, strong
	// side first; caret 9 (before the meem) sits at the fusion edge.
	cx6m, _ := line.caret_xy(6)
	assert approx(cx6m, 76.608), 'seam caret 6 at the space edge'
	cx10m, _ := line.caret_xy(10)
	assert approx(cx10m, 76.608), 'seam caret 10 at the meem edge'
	cx9m, _ := line.caret_xy(9)
	assert approx(cx9m, 91.072), 'caret 9 at the fusion edge'
	cx7m, _ := line.caret_xy(7)
	assert approx(cx7m, 113.184), 'caret 7 after the fusion'
	assert_hit_consistent(line, text.len)
}

fn test_geometry_fused_ligature() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	// Amiri renders fi as one glyph (gid 6630): two characters, one stop
	// each side, nothing inside.
	line := layout.layout_paragraph(ctx, 'fi'.runes(), .ltr, fs, 32.0)
	assert line.glyphs.len == 1, 'fi fuses on Amiri, got ${line.glyphs.len} glyphs'
	assert line.glyphs[0].cluster == 0, 'fused glyph reports its first char'
	cx0, _ := line.caret_xy(0)
	cx1, _ := line.caret_xy(1)
	cx2, _ := line.caret_xy(2)
	assert cx0 == 0 && cx1 == line.width, 'no caret inside the fusion'
	assert cx2 == line.width, 'past-end clamps to the fusion end, got ${cx2}'
	assert caret_pos(line.hit_test(line.width / 4, 0)) == 0, 'first quarter names caret 0'
	assert caret_pos(line.hit_test(line.width / 2, 0)) == 1, 'mid-fusion click snaps to caret 1'
	assert_hit_consistent(line, 2)
}

fn test_geometry_rtl_fusion() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	// Lam-alef alone: one fused glyph, caret 0 at the right, caret 1 at
	// the left, caret 2 clamped to the end.
	line := layout.layout_paragraph(ctx, 'لا'.runes(), .rtl, fs, 32.0)
	assert line.glyphs.len == 1, 'lam-alef fuses, got ${line.glyphs.len} glyphs'
	cx0la, _ := line.caret_xy(0)
	assert cx0la == line.width, 'RTL start at the right edge'
	cx1la, _ := line.caret_xy(1)
	assert cx1la == 0, 'RTL end at the left edge'
	cx2la, _ := line.caret_xy(2)
	assert cx2la == 0, 'past-end clamps to the text end'
	assert_hit_consistent(line, 2)
}

fn test_geometry_empty_line() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	line := layout.layout_paragraph(ctx, ''.runes(), .ltr, fs, 32.0)
	assert line.glyphs.len == 0, 'empty text lays out no glyphs'
	h := line.hit_test(10, 5)
	assert h.index == 0 && !h.trailing, 'empty line hits caret 0, got ${h}'
	cx, cy := line.caret_xy(0)
	assert cx == 0 && cy == 0, 'empty caret at origin, got (${cx}, ${cy})'
	assert line.selection_rects(0, 0).len == 0, 'empty range selects nothing'
}

fn test_geometry_selection_ltr() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	line := layout.layout_paragraph(ctx, 'Hello'.runes(), .ltr, fs, 32.0)
	rects := line.selection_rects(1, 3)
	assert rects.len == 1, '[1,3) is one visual run, got ${rects.len}'
	cx1, _ := line.caret_xy(1)
	cx3, _ := line.caret_xy(3)
	assert rects[0].x == cx1, 'rect starts at caret 1 (${cx1}), got ${rects[0].x}'
	assert rects[0].w == cx3 - cx1, 'rect spans carets 1..3, got w=${rects[0].w}'
	assert rects[0].y == -line.ascent && rects[0].h == line.ascent + line.descent, 'rect spans the ink height, got ${rects[0]}'
	// A reversed range normalizes to the same rect.
	rev := line.selection_rects(3, 1)
	assert rev.len == 1 && rev[0] == rects[0], 'reversed range names the same box'
	assert line.selection_rects(2, 2).len == 0, 'empty range selects nothing'
}

fn test_geometry_selection_rtl() {
	f := geo_amiri() or { return }
	ctx, fs := geo_ctx_fs(f)
	text := 'سلام'.runes()
	line := layout.layout_paragraph(ctx, text, .rtl, fs, 32.0)
	rects := line.selection_rects(0, text.len)
	assert rects.len == 1, 'whole RTL line is one visual run, got ${rects.len}'
	assert rects[0].x == 0 && rects[0].w == line.width, 'whole-line rect spans the line, got ${rects[0]}'
	// The RTL run of a mixed line highlights as one run at its own edge.
	mixed := layout.layout_paragraph(ctx, 'Hello سلام'.runes(), .auto, fs, 32.0)
	run := mixed.selection_rects(6, 10)
	assert run.len == 1, 'mixed RTL run is one visual run, got ${run.len}'
	assert approx(run[0].x, 76.608) && approx(run[0].w, 131.36 - 76.608), 'run rect spans the RTL glyphs, got ${run[0]}'
}

fn test_geometry_selection_groups_runs() {
	// The grouping rule, straight off synthetic glyphs: selected glyphs
	// adjacent in visual order merge, a gap between them splits.
	line := layout.Line{
		glyphs:          [
			shape.Glyph{
				cluster: 0
				x:       0
				advance: 10
			},
			shape.Glyph{
				cluster: 5
				x:       10
				advance: 10
			},
			shape.Glyph{
				cluster: 1
				x:       20
				advance: 10
			},
		]
		width:           30
		ascent:          8
		descent:         2
		paragraph_level: 0
	}
	rects := line.selection_rects(0, 2)
	assert rects.len == 2, 'gap at cluster 5 splits the range, got ${rects.len}: ${rects}'
	assert rects[0].x == 0 && rects[0].w == 10, 'first run boxes glyph 0, got ${rects[0]}'
	assert rects[1].x == 20 && rects[1].w == 10, 'second run boxes glyph 1, got ${rects[1]}'
}

fn test_geometry_selection_interior_boundary() {
	// Two glyphs of one cluster — a split substitution's pieces — share
	// one boundary that is not a caret: the caret snaps to the nearer
	// real edge, and the whole span highlights as one run.
	line := layout.Line{
		glyphs:          [
			shape.Glyph{
				cluster: 0
				x:       0
				advance: 10
			},
			shape.Glyph{
				cluster: 0
				x:       10
				advance: 10
			},
		]
		width:           20
		ascent:          8
		descent:         2
		paragraph_level: 0
	}
	sx0, sy0 := line.caret_xy(0)
	assert sx0 == 0 && sy0 == 0, 'caret 0 at the span start'
	sx1, sy1 := line.caret_xy(1)
	assert sx1 == 20 && sy1 == 0, 'caret 1 at the span end'
	h := line.hit_test(10, 0)
	assert caret_pos(h) == 0, 'hit on the interior boundary falls to caret 0, got ${caret_pos(h)}'
	rects := line.selection_rects(0, 1)
	assert rects.len == 1 && rects[0].w == 20, 'one cluster highlights whole, got ${rects}'
}

fn test_geometry_vertical() {
	f := geo_noto_sc() or { return }
	ctx, fs := geo_ctx_fs(f)
	text := '日本'.runes()
	mut opts := layout.LayoutOptions{
		vertical: true
	}
	line := layout.layout_paragraph_with(ctx, text, .auto, fs, 32.0, &opts)
	assert line.vertical, 'vertical option must flag the line'
	assert line.glyphs.len == 2, 'two CJK glyphs down one column, got ${line.glyphs.len}'
	cx, cy := line.caret_xy(0)
	assert cx == 0 && cy == -16.0, 'column top at (${cx}, ${cy})'
	_, cy2 := line.caret_xy(text.len)
	assert cy2 == line.height, 'column end at the column length ${line.height}, got ${cy2}'
	assert_hit_consistent(line, text.len)
	rects := line.selection_rects(0, 1)
	assert rects.len == 1 && rects[0].w == line.width, 'column selection spans the column width, got ${rects}'
	// Wrapped columns keep the flag: every line still reads down.
	wrapped := layout.wrap_paragraph_with(ctx, text, .auto, fs, 32.0, 40.0, &opts)
	assert wrapped.len > 0, 'narrow column still wraps'
	for w in wrapped {
		assert w.line.vertical, 'wrapped column must stay flagged'
	}
}
