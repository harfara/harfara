module harfara

import harfara.font

// GPOS cursive application tests (deferred shaping feature).
//
// The reader is already pinned in gpos_cursive_test.v; this file pins what the
// engine does with the anchors it read. The fixture GPOS bytes are the
// fontTools 4.66.1 output for a synthetic font whose `curs` feature carries
// three two-ended glyphs: A entry (0,0) exit (100,10), B entry (20,5) exit
// (110,20), C entry (30,40) exit (-50,-20). Only the script tag was folded to
// lowercase, which is the spelling the engine's resolver and its own writer
// use. No Python is called at test time; the HB rows below are the measurement.
//
// HB applies the join by moving the pen: its x_offset is -entry.x and its
// y_offset accumulates exit.y - entry.y, with x_advance of the previous glyph
// set to its own offset plus its exit.x. The invariant those numbers satisfy —
// and the one this test checks — is that the current glyph's entry anchor
// lands exactly on the previous glyph's exit anchor. That is the cursive
// convention, and it is what apply_cursive places directly.

const cur_gpos_hex = '00010000000e0016000a00010014000164666c7400180001637572730014000300000001001a000a00000000000100000000ffff0001000000010036000300120018001e0024002a003000010000000000010064000a0001001400050001006e00140001001e00280001ffceffec00010003000100020003'

struct CurHbRow {
	gid   u16
	adv_x int
	off_x int
	off_y int
}

fn cur_nib(c u8) u8 {
	if c >= `0` && c <= `9` {
		return c - `0`
	}
	return c - `a` + 10
}

fn cur_bytes(hex string) []u8 {
	mut out := []u8{len: hex.len / 2}
	for i in 0 .. out.len {
		out[i] = cur_nib(hex[i * 2]) * 16 + cur_nib(hex[i * 2 + 1])
	}
	return out
}

fn cur_gpos(data []u8) &font.Gpos {
	return font.new_gpos(data) or { panic('the fixture GPOS did not parse') }
}

fn cur_entry_x(gid u16) int {
	return match gid {
		1 { 0 }
		2 { 20 }
		3 { 30 }
		else { panic('no fixture entry for gid ${gid}') }
	}
}

fn cur_entry_y(gid u16) int {
	return match gid {
		1 { 0 }
		2 { 5 }
		3 { 40 }
		else { panic('no fixture entry for gid ${gid}') }
	}
}

fn cur_exit_x(gid u16) int {
	return match gid {
		1 { 100 }
		2 { 110 }
		3 { -50 }
		else { panic('no fixture exit for gid ${gid}') }
	}
}

fn cur_exit_y(gid u16) int {
	return match gid {
		1 { 10 }
		2 { 20 }
		3 { -20 }
		else { panic('no fixture exit for gid ${gid}') }
	}
}

fn cur_hb_rows(run string) []CurHbRow {
	return match run {
		'AB' {
			[CurHbRow{ gid: 1, adv_x: 100, off_x: 0, off_y: 0 },
				CurHbRow{ gid: 2, adv_x: 480, off_x: -20, off_y: 5 }]
		}
		'BA' {
			[CurHbRow{ gid: 2, adv_x: 110, off_x: 0, off_y: 0 },
				CurHbRow{ gid: 1, adv_x: 500, off_x: 0, off_y: 20 }]
		}
		'AC' {
			[CurHbRow{ gid: 1, adv_x: 100, off_x: 0, off_y: 0 },
				CurHbRow{ gid: 3, adv_x: 470, off_x: -30, off_y: -30 }]
		}
		'CA' {
			[CurHbRow{ gid: 3, adv_x: -50, off_x: 0, off_y: 0 },
				CurHbRow{ gid: 1, adv_x: 500, off_x: 0, off_y: -20 }]
		}
		'ABC' {
			[
				CurHbRow{ gid: 1, adv_x: 100, off_x: 0, off_y: 0 },
				CurHbRow{ gid: 2, adv_x: 90, off_x: -20, off_y: 5 },
				CurHbRow{ gid: 3, adv_x: 470, off_x: -30, off_y: -15 },
			]
		}
		else { panic('no HB row for ${run}') }
	}
}

// The fixture is independent of the reader: its bytes were written by
// fontTools, and the numbers below are the anchors fontTools wrote.
fn test_cur_fixture_reads_fonttools_anchors() {
	g := cur_gpos(cur_bytes(cur_gpos_hex))
	assert g.script_tags() == ['dflt'], 'script tag is ${g.script_tags()}'
	assert g.lookups_for_lang('DFLT', '', 'curs') == [u16(0)], 'curs did not resolve to lookup 0'
	assert g.lookups.len == 1 && g.lookups[0].kind == font.gpos_lookup_cursive, 'lookup is not cursive'
	assert g.lookups[0].cursives.len == 1, 'the fixture lookup lost its rule'
	rule := g.lookups[0].cursives[0]
	assert rule.marks.len == 3, 'the rule covered ${rule.marks.len} glyphs, want 3'
	want_x := [0, 20, 30]
	want_y := [0, 5, 40]
	want_ex := [100, 110, -50]
	want_ey := [10, 20, -20]
	for i, gid in [u16(1), 2, 3] {
		m := rule.offset_for(gid) or { panic('gid ${gid} lost its record') }
		assert [m.entry.x, m.entry.y, m.exit.x, m.exit.y] == [
			want_x[i],
			want_y[i],
			want_ex[i],
			want_ey[i],
		], 'gid ${gid} anchors moved'
	}
}

// The join is exit of the previous glyph to entry of the current one, and the
// HB rows say the same thing geometrically once their pen is walked.
fn test_cur_steps_match_hb_coincidence() {
	g := cur_gpos(cur_bytes(cur_gpos_hex))
	for run in ['AB', 'BA', 'AC', 'CA', 'ABC'] {
		rows := cur_hb_rows(run)
		mut gids := []u16{cap: rows.len}
		for row in rows {
			gids << row.gid
		}
		steps := g.cursive_steps(gids, 'DFLT', '')
		assert steps.len == rows.len - 1, '${run}: ${steps.len} joins, want ${rows.len - 1}'
		mut pen := 0
		for i, row in rows {
			if i > 0 {
				prev := rows[i - 1]
				step := steps[i - 1]
				assert step.at == i && step.prev == prev.gid && step.cur == row.gid, '${run}: join ${i} named the wrong glyphs'
				assert step.dx == cur_exit_x(prev.gid) - cur_entry_x(row.gid), '${run}: dx is not exit-prev minus entry-cur'
				assert step.dy == cur_exit_y(prev.gid) - cur_entry_y(row.gid), '${run}: dy is not exit-prev minus entry-cur'
				// HB's pen and offsets, read back: the two anchor points agree.
				exit_x := pen + prev.off_x + cur_exit_x(prev.gid)
				entry_x := pen + prev.adv_x + row.off_x + cur_entry_x(row.gid)
				assert exit_x == entry_x, '${run}: HB x anchors do not coincide at ${i}'
				exit_y := prev.off_y + cur_exit_y(prev.gid)
				entry_y := row.off_y + cur_entry_y(row.gid)
				assert exit_y == entry_y, '${run}: HB y anchors do not coincide at ${i}'
			}
			pen += row.adv_x
		}
	}
}

// apply_cursive is the mark-to-base-shaped application: place from the glyph
// before, not from the pen, and flip the font's upward y on the way down.
fn test_cur_apply_places_entry_on_exit() {
	g := cur_gpos(cur_bytes(cur_gpos_hex))
	mut glyphs := [
		font.CursiveGlyph{ gid: 1, x: 0.0, y: 0.0 },
		font.CursiveGlyph{ gid: 2, x: 500.0, y: 0.0 },
		font.CursiveGlyph{ gid: 3, x: 1000.0, y: 0.0 },
	]
	assert font.apply_cursive(g, mut glyphs, 'DFLT', '', 1.0) == 2, 'two joins were asked for'
	// A.exit.x - B.entry.x = 80, then B.exit.x - C.entry.x = 80.
	assert [glyphs[0].x, glyphs[1].x, glyphs[2].x] == [0.0, 80.0, 160.0], 'x did not place entry on exit'
	// A.exit.y - B.entry.y = 5, then B.exit.y - C.entry.y = -20.
	assert [glyphs[0].y, glyphs[1].y, glyphs[2].y] == [0.0, -5.0, 15.0], 'y did not place entry on exit'
	// The placed points coincide in line coordinates, which flip the font's y.
	assert glyphs[1].x + cur_entry_x(2) == glyphs[0].x + cur_exit_x(1), 'A exit and B entry differ in x'
	assert glyphs[1].y - f64(cur_entry_y(2)) == glyphs[0].y - f64(cur_exit_y(1)), 'A exit and B entry differ in y'
	assert glyphs[2].y - f64(cur_entry_y(3)) == glyphs[1].y - f64(cur_exit_y(2)), 'B exit and C entry differ in y'

	mut scaled := [
		font.CursiveGlyph{ gid: 1, x: 0.0, y: 0.0 },
		font.CursiveGlyph{ gid: 2, x: 500.0, y: 0.0 },
	]
	assert font.apply_cursive(g, mut scaled, 'DFLT', '', 2.0) == 1, 'the scaled run lost its join'
	assert scaled[1].x == 160.0 && scaled[1].y == -10.0, 'the design-unit join was not scaled'
}

// No pair, no feature and a one-sided end all answer no work rather than a
// join at the origin.
fn test_cur_nothing_to_attach() {
	g := cur_gpos(cur_bytes(cur_gpos_hex))
	assert g.cursive_steps([u16(1)], 'DFLT', '').len == 0, 'a lone glyph closed a join'
	assert g.cursive_steps([u16(1), 2], 'latn', '').len == 0, 'a script with no curs feature fired'
	mut glyphs := [font.CursiveGlyph{ gid: 1, x: 12.0, y: 7.0 }]
	assert font.apply_cursive(g, mut glyphs, 'DFLT', '', 1.0) == 0, 'a lone glyph was moved'
	assert [glyphs[0].x, glyphs[0].y] == [12.0, 7.0], 'a run with no join moved'
}

// Break-fix: moving B's entry anchor changes the join by exactly the amount
// moved; deleting the feature's lookup removes the join without touching the
// anchors. Both edits are made on clones after the baseline is checked.
fn test_cur_break_fix() {
	base := cur_bytes(cur_gpos_hex)
	g := cur_gpos(base)
	before := g.cursive_steps([u16(1), 2], 'DFLT', '')
	assert before.len == 1 && [before[0].dx, before[0].dy] == [80, 5], 'baseline A to B moved'

	mut edited := base.clone()
	edited[91] = 15 // B entry y low byte (anchor at 86: format 86, x 88, y 90) 5 -> 15
	eg := cur_gpos(edited)
	after := eg.cursive_steps([u16(1), 2], 'DFLT', '')
	assert after.len == 1 && [after[0].dx, after[0].dy] == [80, -5], 'the y anchor edit did not change the join'
	assert eg.cursive_steps([u16(1), 3], 'DFLT', '').len == 1, 'editing B broke the unrelated A to C join'

	mut deleted := base.clone()
	deleted[47] = 9 // the curs feature's one lookup index 0 -> out of range
	dg := cur_gpos(deleted)
	refs := dg.lookups_for_lang('DFLT', '', 'curs')
	assert refs.len == 1 && refs[0] >= dg.lookups.len, 'the deleted feature still names a live lookup: ${refs}'
	assert dg.cursive_steps([u16(1), 2], 'DFLT', '').len == 0, 'a deleted feature still joined A to B'
	assert dg.lookups.len == 1 && dg.lookups[0].cursives.len == 1, 'deleting the feature edit changed the lookup body'
}
