module harfara

import os
import harfara.font

// Graphite slice tests.
//
// Structural facts below are pinned against the committed
// AwamiNastaliq-Regular.ttf: they were measured from those bytes, not guessed.
// Silf and Glat in that font are LZ4-compressed (schemes and sizes are
// asserted), so the reader's decompression is pinned too.
//
// ORACLE LIMITATION. CI has no graphite2-class engine ("grengine"). The
// shaped output asserted in test_graphite_substitution_from_font is therefore
// self-consistent evidence only: it follows the published opcode semantics,
// but cannot be compared with graphite2's own trace or output. No claim is
// made that the whole font shapes identically without that oracle. What is
// asserted is the structural parsing, one simple real substitution pass, a
// documented attachment sample through the same interpreter, and explicit
// refusals with named reasons for everything the narrow pass cannot run.

fn graphite_font_path() string {
	for dir in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts'] {
		if dir == '' {
			continue
		}
		p := os.join_path(dir, 'AwamiNastaliq-Regular.ttf')
		if os.exists(p) {
			return p
		}
	}
	panic('AwamiNastaliq-Regular.ttf is not in testdata/fonts')
}

fn graphite_face_data() []u8 {
	return os.read_bytes(graphite_font_path()) or { panic('cannot read committed font') }
}

fn graphite_font() font.GraphiteFont {
	return font.parse_graphite(graphite_face_data()) or { panic('no graphite tables') }
}

// test_graphite_structure_pinned pins every parsed header field of the
// committed font. These numbers are measurements, not expectations derived
// from the shaper.
fn test_graphite_structure_pinned() {
	data := graphite_face_data()
	sfnt := font.parse_sfnt(data) or { panic('font is not sfnt') }
	assert sfnt.has(font.tag_silf)
	assert sfnt.has(font.tag_glat)
	assert sfnt.has(font.tag_gloc)
	assert sfnt.has(font.tag_feat)
	assert sfnt.has(font.tag_sill)
	g := font.parse_graphite_tables(sfnt) or { panic('graphite tables do not parse') }
	assert g.has_graphite()

	silf := g.silf or { panic('no Silf') }
	assert silf.version == 0x00050001
	assert silf.compiler_version == 0x00050000
	assert silf.max_glyph == 1671
	assert silf.num_passes == 21
	assert silf.s_pass == 0
	assert silf.p_pass == 7
	assert silf.j_pass == 7
	assert silf.b_pass == 255
	assert silf.flags == 0x38
	assert silf.a_user == 6
	assert silf.max_comp == 0
	assert silf.direction == 2
	assert silf.a_collision == 4
	assert silf.end_line_glyph == 0xffff
	assert silf.pseudos.len == 1
	assert silf.classes.n_class == 471
	assert silf.classes.n_linear == 370
	assert silf.classes.data.len == 4857
	assert silf.passes.len == 21

	// Class 0 is linear with two glyphs; class 400 is a lookup class whose
	// first pair is gid 1445 -> index 0.
	assert silf.classes.glyph(0, 0) or { u16(0) } == u16(1590)
	assert silf.classes.glyph(0, 1) or { u16(0) } == u16(1591)
	assert silf.classes.index(0, 1591) or { -1 } == 1
	assert silf.classes.index(400, 1449) or { -1 } == 1
	assert silf.classes.glyph(400, 1) or { u16(0) } == u16(1449)

	// Pass 1 is the simple substitution pass used by the shaping test.
	pass1 := silf.passes[1]
	assert pass1.num_rules == 16
	assert pass1.num_states == 57
	assert pass1.num_transitions == 33
	assert pass1.num_success == 40
	assert pass1.num_columns == 10
	assert pass1.num_ranges == 67
	assert pass1.min_pre == 0 && pass1.max_pre == 0
	assert pass1.pass_constraint.len == 0
	assert pass1.rules.len == 16
	assert pass1.success_rules.len == 40

	glat := g.glat or { panic('no Glat') }
	assert glat.version == 0x00030000
	assert glat.has_boxes
	// The compressed table is 81528 bytes; the LZ4 payload expands to this.
	assert glat.data.len == 134934

	gloc := g.gloc or { panic('no Gloc') }
	assert gloc.version == 0x00010000
	assert gloc.flags == 1
	assert gloc.num_attrs == 214
	assert gloc.starts.len == 1727
	assert gloc.ends.len == 1727
	assert gloc.starts[0] == 8 && gloc.ends[0] == 24
	assert gloc.starts[gloc.starts.len - 1] == 134918
	assert gloc.ends[gloc.ends.len - 1] == 134934

	feat := g.feat or { panic('no Feat') }
	assert feat.version == 0x00020000
	assert feat.features.len == 12
	assert feat.features[0].id == 0x6865686b // 'hehk'
	assert feat.features[0].default_value == 1
	assert feat.features[8].id == 0x77647370 // 'wdsp'
	assert feat.features[8].default_value == 2
	assert feat.features[11].id == 1
	assert feat.features[11].num_settings == 0

	sill := g.sill or { panic('no Sill') }
	assert sill.version == 0x00010000
	assert sill.languages.len == 5
	assert sill.languages[0].id == 0x676a7500 // 'gju\0'
	assert sill.languages[4].id == 0x6d736100 // 'msa\0'
	assert sill.languages[4].settings.len == 2
}

// test_graphite_substitution_from_font shapes a documented sample with pass
// 1 of the committed font. Input glyphs are the ones that map into that
// pass's ten columns; the expected output is this interpreter's result, not
// an oracle value (see the limitation note at the top).
fn test_graphite_substitution_from_font() {
	g := graphite_font()
	mut shaper := font.new_shaper(g)
	input := [u16(64), 332, 366, 379, 381]
	out := shaper.shape_pass(1, input) or { panic('pass 1 refused: ' + err.msg()) }
	assert out.len == input.len
	expected := [u16(64), 1686, 367, 379, 381]
	for i, gid in expected {
		assert out[i].gid == gid, 'slot ${i}: got ${out[i].gid}, expected ${gid}'
		assert out[i].attached_to == -1
	}
}

// attachment_sample_font builds a minimal GraphiteSilf in memory: one
// linear output class, one rule, one column and one success state. The rule's
// bytecode is hand-assembled from the published opcodes:
//
//   PUT_GLYPH_8BIT_OBS class 0
//   PUSH_BYTE 1; ATTR_SET gr_slatAttTo     (attach to next slot)
//   PUSH_BYTE 42; ATTR_SET gr_slatAttX
//   PUSH_BYTE 7; ATTR_SET gr_slatAttY
//   RET_ZERO
//
// Slot 10 (the only mapped glyph) is replaced by glyph 700 and attached to
// slot 11. This is the documented attachment sample; it exercises the same
// reader structs and VM as the real font pass.
fn attachment_sample_font() font.GraphiteFont {
	mut classes := font.GraphiteClassMap{
		n_class:  1
		n_linear: 1
		offsets:  [0, 1]
		data:     [u16(700)]
	}
	_ = &classes
	action := [u8(28), 0, 1, 1, 35, u8(font.slat_att_to), 1, 42, 35, u8(font.slat_att_x), 1, 7,
		35, u8(font.slat_att_y), 49]
	mut pass := font.GraphitePass{
		index:           0
		max_loop:        5
		num_rules:       1
		num_states:      2
		num_transitions: 1
		num_success:     1
		num_columns:     1
		num_ranges:      1
		min_pre:         0
		max_pre:         0
		start_states:    [0]
		transitions:     [1]
		success_rules:   [[0]]
		columns:         []int{len: 12, init: -1}
	}
	pass.columns[10] = 0
	pass.rules << font.GraphiteRule{
		index:       0
		sort:        1
		pre_context: 0
		action:      action
	}
	mut silf := font.GraphiteSilf{
		num_passes: 1
		classes:    classes
	}
	silf.passes << pass
	return font.GraphiteFont{ silf: silf }
}

fn test_graphite_attachment_sample() {
	mut shaper := font.new_shaper(attachment_sample_font())
	out := shaper.shape_pass(0, [u16(10), 11]) or { panic('attachment sample refused: ' + err.msg()) }
	assert out.len == 2
	assert out[0].gid == u16(700)
	assert out[0].attr(font.slat_att_to) == 1
	assert out[0].attr(font.slat_att_x) == 42
	assert out[0].attr(font.slat_att_y) == 7
	assert out[0].attached_to == 1
	assert out[1].gid == u16(11)
	assert out[1].attached_to == -1
}

// refusal_font builds a one-rule pass around an arbitrary action bytecode.
fn refusal_font(action []u8, flags u8, num_rules int) font.GraphiteFont {
	mut pass := font.GraphitePass{
		index:           0
		flags:           flags
		max_loop:        5
		num_rules:       num_rules
		num_states:      2
		num_transitions: 1
		num_success:     1
		num_columns:     1
		num_ranges:      1
		start_states:    [0]
		transitions:     [1]
		success_rules:   [[0]]
		columns:         []int{len: 12, init: -1}
	}
	pass.columns[10] = 0
	if num_rules > 0 {
		pass.rules << font.GraphiteRule{ index: 0, sort: 1, pre_context: 0, action: action }
	}
	mut silf := font.GraphiteSilf{ num_passes: 1 }
	silf.passes << pass
	return font.GraphiteFont{ silf: silf }
}

fn test_graphite_refusals() {
	// INSERT changes the slot list; the narrow pass does not model slot
	// surgery, so it refuses with the opcode's published name.
	mut shaper := font.new_shaper(refusal_font([u8(31)], 0, 1))
	_ = shaper.shape_pass(0, [u16(10)]) or {
		assert err.msg().contains('INSERT')
		return
	}
	panic('INSERT rule was not refused')

	// Collision passes need glyph boxes, which are outside the narrow pass.
	mut collision := font.new_shaper(refusal_font([u8(49)], 1, 1))
	_ = collision.shape_pass(0, [u16(10)]) or {
		assert err.msg().contains('collision')
		return
	}
	panic('collision pass was not refused')

	// An empty pass has no rule to run and is refused rather than guessed at.
	mut empty := font.new_shaper(refusal_font([], 0, 0))
	_ = empty.shape_pass(0, [u16(10)]) or {
		assert err.msg().contains('no rules')
		return
	}
	panic('empty pass was not refused')
}

fn test_graphite_features_and_language() {
	g := graphite_font()
	mut shaper := font.new_shaper(g)
	assert shaper.features.len == 12
	assert shaper.features[8] == 2 // wdsp default
	assert shaper.features[0] == 1 // hehk default
	shaper.set_feature(0x77647370, 4)
	assert shaper.features[8] == 4
	shaper.apply_language(0x6d736100)
	// 'msa' overrides hamz and hihm to 1; wdsp is untouched by this language.
	assert shaper.features[6] == 1 // hamz
	assert shaper.features[7] == 1 // hihm
	assert shaper.features[8] == 4 // wdsp still the caller's value
	assert font.opcode_name(30) == 'PUT_COPY'
	assert font.opcode_name(67) == 'TEMP_COPY'
	assert font.opcode_name(200) == 'UNKNOWN'
}
