module main

import harfara.font
import harfara.shape
import harfara.examples.gallery.glyph_edit

// Glyph editor pins, headless: the pure edit/rebuild lives in
// examples/gallery/glyph_edit/ and is called here exactly as the gallery
// page calls it, with no window and no ui2 model.
//
// The checksum helper deliberately duplicates the sfnt arithmetic instead of
// calling glyph_edit.whole_file_sum: the pin is the bytes the builder emitted,
// not a helper the edit module supplied.

fn editor_font() &shape.Font {
	return shape.load_font_file('testdata/fonts/FiraCode-Variable.ttf') or {
		panic('no corpus font: ${err}')
	}
}

// editor_sum sums a file as big-endian words. A self-consistent sfnt sums to
// 0xB1B0AFBA once head.checkSumAdjustment is patched.
fn editor_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		word := u64(data[i]) << 24 | u64(data[i + 1]) << 16 | u64(data[i + 2]) << 8 | u64(data[i + 3])
		sum += word
		i += 4
	}
	return sum & 0xffffffff
}

fn editor_rebuild(source []u8, out glyph_edit.Outline) []u8 {
	return glyph_edit.rebuild(source, out) or { panic('rebuild refused: ${err}') }
}

fn editor_open(f &shape.Font, gid u16) glyph_edit.Outline {
	return glyph_edit.open(f, gid) or { panic('open refused: ${err}') }
}

fn editor_same_points(a glyph_edit.Outline, b glyph_edit.Outline, except int) bool {
	if a.points.len != b.points.len {
		return false
	}
	for i in 0 .. a.points.len {
		if i == except {
			continue
		}
		if a.points[i].x != b.points[i].x || a.points[i].y != b.points[i].y
			|| a.points[i].on_curve != b.points[i].on_curve {
			return false
		}
	}
	return true
}

fn test_glyph_editor_move_one_point() {
	f := editor_font()
	gid := f.face.glyph_index(`A`)
	before := editor_open(f, gid)
	assert before.points.len > 3, 'the A glyph has too few points to edit'
	point := 3
	dx := 11
	dy := -7
	edited := glyph_edit.moved(before, point, dx, dy) or { panic('move refused: ${err}') }
	built := editor_rebuild(f.data(), edited)
	loaded := shape.load_font_bytes(built) or { panic('rebuilt font does not load: ${err}') }
	assert loaded.num_glyphs() == f.num_glyphs(), 'rebuild changed the glyph count'
	after := editor_open(loaded, gid)
	assert after.points.len == before.points.len, 'rebuild changed the point count'
	assert after.points[point].x == before.points[point].x + dx, 'moved x did not reach the rebuilt glyf'
	assert after.points[point].y == before.points[point].y + dy, 'moved y did not reach the rebuilt glyf'
	assert editor_same_points(before, after, point), 'moving one point changed other points'
	assert after.end_pts == before.end_pts, 'rebuild changed the contour ends'
	// An untouched glyph stays byte-identical at the outline level: the loca
	// rewrite shifted later records, not their contents.
	other_gid := f.face.glyph_index(`B`)
	other_before := editor_open(f, other_gid)
	other_after := editor_open(loaded, other_gid)
	assert editor_same_points(other_before, other_after, -1), 'an untouched glyph changed'
	assert editor_sum(built) == u64(0xB1B0AFBA), 'rebuilt font fails the whole-file checksum'
}

fn test_glyph_editor_toggle_on_curve() {
	f := editor_font()
	gid := f.face.glyph_index(`A`)
	before := editor_open(f, gid)
	point := 0
	edited := glyph_edit.toggled(before, point) or { panic('toggle refused: ${err}') }
	built := editor_rebuild(f.data(), edited)
	loaded := shape.load_font_bytes(built) or { panic('toggled font does not load: ${err}') }
	after := editor_open(loaded, gid)
	assert after.points[point].on_curve != before.points[point].on_curve, 'on-curve flag did not flip'
	assert after.points[point].x == before.points[point].x && after.points[point].y == before.points[point].y, 'toggling the flag moved the point'
	assert editor_same_points(before, after, point), 'toggling one flag changed other points'
	assert editor_sum(built) == u64(0xB1B0AFBA), 'toggled font fails the whole-file checksum'
}

fn test_glyph_editor_textfont_crosscheck() {
	f := editor_font()
	gid := f.face.glyph_index(`A`)
	edited := glyph_edit.moved(editor_open(f, gid), 1, 5, 9) or { panic('move refused: ${err}') }
	built := editor_rebuild(f.data(), edited)
	text := font.textfont_dump(built) or { panic('rebuilt font would not dump: ${err}') }
	reloaded := font.textfont_load(text) or { panic('rebuilt dump would not load: ${err}') }
	assert reloaded == built, 'textfont round-trip of an edited font is not byte-symmetric'
	assert editor_sum(reloaded) == u64(0xB1B0AFBA), 'round-tripped font fails the checksum'
	loaded := shape.load_font_bytes(reloaded) or { panic('round-tripped font does not load: ${err}') }
	after := editor_open(loaded, gid)
	assert after.points[1].x == edited.points[1].x && after.points[1].y == edited.points[1].y, 'round-trip lost the edited coordinate'
}

// test_glyph_editor_break_fix is the control: rebuilding the *unedited* outline
// is the broken path (as if the page dropped the drag). It must keep the
// original point and produce different bytes from the edited rebuild, so the
// coordinate pin above would fail without the edit actually reaching glyf.
fn test_glyph_editor_break_fix() {
	f := editor_font()
	gid := f.face.glyph_index(`A`)
	before := editor_open(f, gid)
	mut source := f.data()
	no_edit := editor_rebuild(source, before)
	no_edit_font := shape.load_font_bytes(no_edit) or { panic('no-edit font does not load: ${err}') }
	no_edit_after := editor_open(no_edit_font, gid)
	assert no_edit_after.points[3].x == before.points[3].x, 'no-edit rebuild moved the point'
	edited := glyph_edit.moved(before, 3, 11, -7) or { panic('move refused: ${err}') }
	with_edit := editor_rebuild(source, edited)
	assert no_edit != with_edit, 'dropping the edit rebuilt identical bytes'
	edited_font := shape.load_font_bytes(with_edit) or { panic('edited font does not load: ${err}') }
	edited_after := editor_open(edited_font, gid)
	assert edited_after.points[3].x == before.points[3].x + 11, 'break-fix: edit did not move the point'
	assert editor_sum(no_edit) == u64(0xB1B0AFBA) && editor_sum(with_edit) == u64(0xB1B0AFBA), 'break-fix: a rebuilt file lost its checksum'
}
