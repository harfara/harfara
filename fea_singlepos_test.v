module harfara

import harfara.font
import harfara.layout
import harfara.shape

// GPOS single-positioning emission tests for `font/fea.v` (slice 14.3e).
// Self-contained like `fea_single_test.v`: every helper has a fesp_ prefix, so
// `v test fea_singlepos_test.v` compiles this file alone. The big-endian
// readers duplicate the arithmetic on purpose — the pins prove the bytes the
// compiler emits, not the helpers that read them.
//
// The byte pins and shaping answers are recorded from the scoping pass's
// fontTools 4.66.1 / uharfbuzz 0.56.2 run: glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500, every source preceded by `languagesystem DFLT dflt;`. No
// Python is called at test time; the constants are the measurement.
//
// A SinglePos f1 carries one value format and one record before its coverage.
// The plain integer writes xAdvance (vf 0x4); the four-slot angle form writes
// only the nonzero fields (vf 0x3 for <-5 10 0 0>), in placement/advance bit
// order. feaLib 4.66.1 rejects `pos A <10 20>;`: all four slots are required.

const fesp_src_kern = 'languagesystem DFLT dflt;\nfeature kern { pos A 30; } kern;\n'
const fesp_src_mark = 'languagesystem DFLT dflt;\nfeature mark { pos A <-5 10 0 0>; } mark;\n'
const fesp_src_sorted = 'languagesystem DFLT dflt;\nfeature kern { pos C 30; pos A 30; } kern;\n'
const fesp_src_named = 'languagesystem DFLT dflt;\nlookup K { pos A 30; } K;\nfeature kern { lookup K; } kern;\n'

// fesp_hex_kern is the whole 70-byte GPOS for fesp_src_kern: f1, coverage at
// +8, valueFormat 0x4, xAdvance +30, coverage [gid 1]. The GSUB half stays the
// 68-byte no-op scaffold of the earlier slices.
const fesp_hex_kern = '00010000000e0016000a00010014000164666c74002600016b65726e002a0001000000010008000100080004001e000100010001000400000000ffff00010000000000010000'
const fesp_hex_mark = '00010000000e0016000a00010014000164666c74002800016d61726b002c00010000000100080001000a0003fffb000a000100010001000400000000ffff00010000000000010000'

fn fesp_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn fesp_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn fesp_i16(data []u8, off int) int {
	v := fesp_be16(data, off)
	return if v >= 0x8000 { v - 0x10000 } else { v }
}

fn fesp_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn fesp_compile(src string) font.FeaResult {
	return font.compile_fea(src, fesp_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn fesp_refusal(src string, reason string) {
	if _ := font.compile_fea(src, fesp_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn fesp_cov_index(ranges []font.CoverageRange, gid u16) int {
	return font.coverage_index(ranges, gid) or { -1 }
}

fn test_fesp_byte_pins() {
	kern := fesp_compile(fesp_src_kern)
	gpos := kern.gpos or { panic('compile_fea returned no GPOS') }
	assert fesp_hex_kern.len == 140, 'the kern pin is not 70 bytes of hex'
	assert gpos.len == 70, 'kern GPOS is ${gpos.len} bytes, want 70'
	assert fesp_hex(gpos) == fesp_hex_kern, 'kern GPOS bytes moved:\n${fesp_hex(gpos)}'
	assert [fesp_be16(gpos, 4), fesp_be16(gpos, 6), fesp_be16(gpos, 8)] == [
		14,
		22,
		10,
	], 'SL/FL/LL offsets moved'
	assert [fesp_be16(gpos, 30), fesp_be16(gpos, 32), fesp_be16(gpos, 34), fesp_be16(gpos, 36)] == [
		1,
		0,
		1,
		8,
	], 'lookup header (type, flag, count, subtable offset) moved'
	assert [fesp_be16(gpos, 38), fesp_be16(gpos, 40), fesp_be16(gpos, 42)] == [
		1,
		8,
		4,
	], 'SinglePos f1 header (format, coverage offset, valueFormat) moved'
	assert fesp_i16(gpos, 44) == 30, 'xAdvance is not +30'
	assert [fesp_be16(gpos, 46), fesp_be16(gpos, 48), fesp_be16(gpos, 50)] == [
		1,
		1,
		1,
	], 'coverage format 1 / one gid 1 moved'
	fl := fesp_be16(gpos, 6)
	feature_at := fl + fesp_be16(gpos, fl + 2 + 4)
	assert gpos[fl + 2..fl + 6].bytestr() == 'kern', 'feature tag is not kern'
	assert [fesp_be16(gpos, feature_at + 2), fesp_be16(gpos, feature_at + 4)] == [
		1,
		0,
	], 'feature kern no longer names lookup 0'

	// GSUB is still the no-op scaffold on a pos-only source: same lookup count,
	// zero delta and coverage of gid 0.
	gsub := kern.gsub or { panic('compile_fea returned no GSUB') }
	assert gsub.len == 68, 'kern GSUB is ${gsub.len} bytes, want 68'
	assert [fesp_be16(gsub, 38), fesp_be16(gsub, 40), fesp_be16(gsub, 42)] == [
		1,
		6,
		0,
	], 'GSUB scaffold moved with a pos rule'
	assert [fesp_be16(gsub, 44), fesp_be16(gsub, 46), fesp_be16(gsub, 48)] == [
		1,
		1,
		0,
	], 'GSUB scaffold coverage moved'

	mark := fesp_compile(fesp_src_mark)
	mg := mark.gpos or { panic('mark compile returned no GPOS') }
	assert fesp_hex_mark.len == 144, 'the mark pin is not 72 bytes of hex'
	assert mg.len == 72, 'mark GPOS is ${mg.len} bytes, want 72'
	assert fesp_hex(mg) == fesp_hex_mark, 'mark GPOS bytes moved:\n${fesp_hex(mg)}'
	assert [fesp_be16(mg, 38), fesp_be16(mg, 40), fesp_be16(mg, 42)] == [
		1,
		10,
		3,
	], 'mark record header (format, coverage offset, valueFormat) moved'
	assert [fesp_i16(mg, 44), fesp_i16(mg, 46)] == [-5, 10], 'placement record is not (-5, 10)'
	assert [fesp_be16(mg, 48), fesp_be16(mg, 50), fesp_be16(mg, 52)] == [
		1,
		1,
		1,
	], 'mark coverage moved with the wider record'

	// Equal records fold into one sorted coverage, even when the source writes
	// the higher glyph first.
	sorted := fesp_compile(fesp_src_sorted)
	sg := sorted.gpos or { panic('sorted compile returned no GPOS') }
	assert [fesp_be16(sg, 42), fesp_i16(sg, 44)] == [4, 30], 'sorted rule lost its xAdvance'
	assert [fesp_be16(sg, 46), fesp_be16(sg, 48), fesp_be16(sg, 50), fesp_be16(sg, 52)] == [
		1,
		2,
		1,
		3,
	], 'coverage is not the sorted [A,C]'
}

fn test_fesp_engine_pins() {
	res := fesp_compile(fesp_src_kern)
	bytes := res.gpos or { panic('no GPOS for engine read') }
	gp := font.new_gpos(bytes) or { panic('new_gpos refused a compiled table') }
	assert gp.feature_tags() == ['kern'], 'GPOS reports tags ${gp.feature_tags()}'
	assert gp.script_tags() == ['dflt'], 'GPOS reports scripts ${gp.script_tags()}'
	assert gp.lookups_for_lang('DFLT', '', 'kern') == [u16(0)], 'kern resolved to the wrong lookup'
	assert gp.lookups.len == 1, 'engine read ${gp.lookups.len} lookups, want 1'
	assert gp.lookups[0].kind == font.gpos_lookup_single_position, 'lookup kind is not SinglePos'
	assert gp.lookups[0].singles.len == 1, 'engine read ${gp.lookups[0].singles.len} subtables, want 1'
	rule := gp.lookups[0].singles[0]
	assert rule.format == u16(0x0004), 'valueFormat is ${rule.format}, want 0x4'
	assert fesp_cov_index(rule.ranges, 1) == 0, 'A is not coverage index 0'
	v := rule.value_for(1) or { panic('value_for did not find A') }
	assert [v.x_placement, v.y_placement, v.x_advance, v.y_advance, v.format] == [
		0,
		0,
		30,
		0,
		4,
	], 'value record is not the measured (+30 xAdvance)'
	// An advance-only record is invisible to placement_of but visible to
	// value_for — the distinction that keeps a kern from moving the glyph.
	if _ := font.placement_of(v) {
		assert false, 'placement_of answered an advance-only record'
	}
	if _ := rule.offset_for(1) {
		assert false, 'offset_for answered an advance-only record'
	}
	if _ := rule.value_for(2) {
		assert false, 'value_for answered uncovered B'
	}

	f := shape.load_font_bytes(fesp_scratch(bytes)) or { panic('scratch font would not load: ${err}') }
	adj := f.single_adjustment(1, 'DFLT', '', [], false) or {
		panic('single_adjustment did not find A')
	}
	assert [adj.x_advance, adj.x_placement, adj.format] == [30, 0, 4], 'single_adjustment gave a different record'
	if _ := f.kern_offset(1, 1, 'DFLT', '') {
		assert false, 'kern_offset found a PairPos rule in a SinglePos-only font'
	}
	if _ := f.single_adjustment(2, 'DFLT', '', [], false) {
		assert false, 'single_adjustment answered uncovered B'
	}

	mark_res := fesp_compile(fesp_src_mark)
	mb := mark_res.gpos or { panic('mark compile returned no GPOS') }
	mf := shape.load_font_bytes(fesp_scratch(mb)) or { panic('mark scratch font would not load: ${err}') }
	if _ := mf.single_adjustment(1, 'DFLT', '', [], false) {
		assert false, 'the mark feature fired without being asked'
	}
	madj := mf.single_adjustment(1, 'DFLT', '', ['mark'], false) or {
		panic('single_adjustment did not find A under mark')
	}
	assert [madj.x_placement, madj.y_placement, madj.x_advance, madj.format] == [
		-5,
		10,
		0,
		3,
	], 'mark record is not the measured (-5, 10)'
	placement := font.placement_of(madj) or { panic('placement_of refused a placement record') }
	assert [placement.x, placement.y] == [-5, 10], 'placement_of lost the mark shift'

	named_res := fesp_compile(fesp_src_named)
	nb := named_res.gpos or { panic('named compile returned no GPOS') }
	ng := font.new_gpos(nb) or { panic('new_gpos refused the named table') }
	assert ng.lookups_for_lang('DFLT', '', 'kern') == [u16(0)], 'feature kern did not name lookup K'
	nf := shape.load_font_bytes(fesp_scratch(nb)) or { panic('named scratch font would not load: ${err}') }
	na := nf.single_adjustment(1, 'DFLT', '', [], false) or {
		panic('the named lookup did not fire')
	}
	assert na.x_advance == 30, 'named lookup lost its +30 xAdvance'
}

fn test_fesp_shape_pins() {
	kern := fesp_compile(fesp_src_kern)
	kb := kern.gpos or { panic('no GPOS for scratch font') }
	f := shape.load_font_bytes(fesp_scratch(kb)) or { panic('scratch font would not load: ${err}') }
	assert f.glyph_index(rune(0x41)) == 1, 'cmap lost A'
	assert f.face.glyph_advance_units(1) == 500, 'advance is not the measured 500'
	ctx := shape.new_context()
	mut fs := shape.new_font_set()
	fs.add(f)
	opt := &layout.LayoutOptions{ script: 'DFLT' }
	line := layout.layout_paragraph_with(ctx, 'AA'.runes(), .ltr, fs, 1000.0, opt)
	assert line.glyphs.len == 2, 'kern run has ${line.glyphs.len} glyphs, want 2'
	assert [line.glyphs[0].gid, line.glyphs[1].gid] == [u16(1), u16(1)], 'HB pin: AA draws gid 1 twice'
	assert [line.glyphs[0].advance, line.glyphs[1].advance] == [
		530.0,
		530.0,
	], 'HB pin: both advances are 530'
	assert [line.glyphs[0].x, line.glyphs[1].x] == [0.0, 530.0], 'xAdvance did not move the pen'

	mark := fesp_compile(fesp_src_mark)
	mb := mark.gpos or { panic('no mark GPOS for scratch font') }
	mf := shape.load_font_bytes(fesp_scratch(mb)) or { panic('mark scratch font would not load: ${err}') }
	mut mfs := shape.new_font_set()
	mfs.add(mf)
	mopt := &layout.LayoutOptions{
		script:   'DFLT'
		features: ['mark']
	}
	mark_line := layout.layout_paragraph_with(ctx, 'A'.runes(), .ltr, mfs, 1000.0, mopt)
	assert mark_line.glyphs.len == 1, 'mark run has ${mark_line.glyphs.len} glyphs, want 1'
	g := mark_line.glyphs[0]
	assert g.gid == 1, 'HB pin: A draws gid 1'
	assert g.advance == 500.0, 'vf=3 carries no advance, so hmtx stays 500'
	assert g.x == -5.0, 'HB pin: xoff is -5'
	assert g.y == -10.0, 'HB pin: yoff is +10, flipped to -10 on the line'
}

fn test_fesp_refusals() {
	// feaLib needs all four slots in an angle-bracket record.
	fesp_refusal('feature mark { pos A <10 20>; } mark;', 'four slots')
	fesp_refusal('feature mark { pos A <10 20 0>; } mark;', 'four slots')
	// A narrowing cast would silently wrap these into another adjustment.
	fesp_refusal('feature kern { pos A 40000; } kern;', 'i16 range')
	fesp_refusal('feature kern { pos A <-5 10 0 40000>; } kern;', 'i16 range')
	fesp_refusal('feature kern { pos Z 30; } kern;', 'unknown glyph')
	// Contextual positioning belongs to a later slice; the two-glyph pair form
	// now has its own test, but a third glyph operand is still refused here.
	fesp_refusal('feature kern { pos A B C 10; } kern;', 'unsupported pos rule form')
	fesp_refusal('feature kern { pos A 10 20; } kern;', 'unsupported pos rule form')
	fesp_refusal("lookup K { } K;\nfeature kern { pos A' lookup K B; } kern;\n", 'unsupported pos rule form')
	// One f1 value over one coverage: disagreeing records cannot be folded
	// into a single value record, so the source is refused rather than dropped.
	fesp_refusal('feature kern { pos A 10; pos B 20; } kern;', 'conflicting single positioning')
	// The two halves still need different lookup types.
	fesp_refusal('feature liga { sub A by B; } liga;\nfeature kern { pos A 30; } kern;\n', 'mixed GSUB/GPOS')
}

// fesp_scratch assembles the measured fixture font: eight empty-outline
// glyphs, cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and the
// compiled GPOS installed under its own tag.
fn fesp_scratch(gpos []u8) []u8 {
	advances := [u16(500), 500, 500, 500, 500, 500, 500, 500]
	lsbs := [i16(0), 0, 0, 0, 0, 0, 0, 0]
	head := font.build_head(1000, [0, 0, 0, 0]!, false) or { panic('head: ${err}') }
	maxp := font.build_maxp(8) or { panic('maxp: ${err}') }
	hhea := font.build_hhea(800, -200, 0, 8) or { panic('hhea: ${err}') }
	hmtx := font.build_hmtx(advances, lsbs, 8) or { panic('hmtx: ${err}') }
	glyf, loca := font.build_empty_glyf_loca(8, false) or { panic('glyf/loca: ${err}') }
	cmap := font.build_cmap4([
		font.CmapMapping{ cp: 0x41, gid: 1 },
		font.CmapMapping{ cp: 0x42, gid: 2 },
		font.CmapMapping{ cp: 0x43, gid: 3 },
		font.CmapMapping{ cp: 0x44, gid: 4 },
		font.CmapMapping{ cp: 0x46, gid: 5 },
		font.CmapMapping{ cp: 0x69, gid: 6 },
	]) or { panic('cmap: ${err}') }
	name := font.build_name_minimal('FEA SinglePos', 'Regular') or { panic('name: ${err}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('head set: ${err}') }
	b.set('maxp', maxp) or { panic('maxp set: ${err}') }
	b.set('hhea', hhea) or { panic('hhea set: ${err}') }
	b.set('hmtx', hmtx) or { panic('hmtx set: ${err}') }
	b.set('glyf', glyf) or { panic('glyf set: ${err}') }
	b.set('loca', loca) or { panic('loca set: ${err}') }
	b.set('cmap', cmap) or { panic('cmap set: ${err}') }
	b.set('name', name) or { panic('name set: ${err}') }
	b.set('GPOS', gpos) or { panic('GPOS set: ${err}') }
	return b.build() or { panic('scratch assembly: ${err}') }
}

// fesp_break_fix edits clones of the measured table. Turning valueFormat from
// 4 into 1 makes the same two bytes read as xPlacement: the advance stops but
// the glyph moves. Raising xAdvance by one moves the pen to 531.
fn test_fesp_break_fix() {
	res := fesp_compile(fesp_src_kern)
	base := res.gpos or { panic('no baseline GPOS') }
	control := shape.load_font_bytes(fesp_scratch(base)) or { panic('baseline would not load: ${err}') }
	before := control.single_adjustment(1, 'DFLT', '', [], false) or {
		panic('baseline has no single adjustment')
	}
	assert before.x_advance == 30 && before.x_placement == 0, 'baseline record moved'

	mut vf_edit := base.clone()
	vf_edit[43] = 1 // low byte of valueFormat 0x0004 -> 0x0001
	vf_font := shape.load_font_bytes(fesp_scratch(vf_edit)) or { panic('vf edit would not load: ${err}') }
	changed := vf_font.single_adjustment(1, 'DFLT', '', [], false) or {
		panic('vf edit lost the rule')
	}
	assert changed.format == 1, 'valueFormat edit did not take'
	assert [changed.x_placement, changed.x_advance] == [30, 0], 'vf 4->1 did not turn advance into placement'
	ctx := shape.new_context()
	mut fs := shape.new_font_set()
	fs.add(vf_font)
	opt := &layout.LayoutOptions{ script: 'DFLT' }
	line := layout.layout_paragraph_with(ctx, 'A'.runes(), .ltr, fs, 1000.0, opt)
	assert line.glyphs.len == 1, 'vf edit changed the run length'
	assert line.glyphs[0].advance == 500.0, 'vf edit still advanced by 530'
	assert line.glyphs[0].x == 30.0, 'vf edit did not place the glyph at +30'

	mut adv_edit := base.clone()
	adv_edit[45] = 31 // low byte of xAdvance +30 -> +31
	adv_font := shape.load_font_bytes(fesp_scratch(adv_edit)) or { panic('advance edit would not load: ${err}') }
	raised := adv_font.single_adjustment(1, 'DFLT', '', [], false) or {
		panic('advance edit lost the rule')
	}
	assert raised.x_advance == 31, 'xAdvance 30->31 did not take'
	mut fs2 := shape.new_font_set()
	fs2.add(adv_font)
	line2 := layout.layout_paragraph_with(ctx, 'A'.runes(), .ltr, fs2, 1000.0, opt)
	assert line2.glyphs.len == 1, 'advance edit changed the run length'
	assert line2.glyphs[0].advance == 531.0, 'xAdvance 30->31 did not yield 531'
}
