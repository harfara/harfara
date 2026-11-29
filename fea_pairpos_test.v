module harfara

import harfara.font
import harfara.layout
import harfara.shape

// GPOS pair-positioning emission tests for `font/fea.v` (slice 14.3f).
// Self-contained like `fea_singlepos_test.v`: every helper has an fpp_ prefix,
// so `v test fea_pairpos_test.v` compiles this file alone. The big-endian
// readers duplicate the arithmetic on purpose — the pins prove the bytes the
// compiler emits, not the helpers that read them.
//
// The byte pins and shaping answers are recorded from the scoping pass's
// fontTools 4.66.1 / uharfbuzz 0.56.2 run: glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500, every source preceded by `languagesystem DFLT dflt;`. No
// Python is called at test time; the constants are the measurement.
//
// A PairPos f1 has one valueFormat shared by every record. Its PairSet records
// are INTERLEAVED (secondGlyph, Value1, Value2) — not two arrays — and vf2=0
// means the second value is zero bytes wide. feaLib writes PairPos f2 for
// class operands; this slice writes f1 only and refuses classes explicitly.

const fpp_src_kern = 'languagesystem DFLT dflt;\nfeature kern { pos A B -40; } kern;\n'
const fpp_src_sorted = 'languagesystem DFLT dflt;\nfeature kern { pos C B -40; pos A D -40; pos A B -40; } kern;\n'
const fpp_src_named = 'languagesystem DFLT dflt;\nlookup K { pos A B -40; } K;\nfeature kern { lookup K; } kern;\n'

// fpp_hex_kern is the whole 80-byte GPOS for fpp_src_kern: lookup type 2,
// subtable at 38, coverage at +18, vf1=4/vf2=0, one PairSet at +12 holding
// (secondGlyph=B, Value1=-40). The GSUB half stays the no-op scaffold.
const fpp_hex_kern = '00010000000e0016000a00010014000164666c74003000016b65726e0034000200000001000800010012000400000001000c00010002ffd8000100010001000400000000ffff00010000000000010000'

fn fpp_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn fpp_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn fpp_i16(data []u8, off int) int {
	v := fpp_be16(data, off)
	return if v >= 0x8000 { v - 0x10000 } else { v }
}

fn fpp_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn fpp_compile(src string) font.FeaResult {
	return font.compile_fea(src, fpp_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn fpp_refusal(src string, reason string) {
	if _ := font.compile_fea(src, fpp_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn fpp_line(gpos []u8, text string) layout.Line {
	f := shape.load_font_bytes(fpp_scratch(gpos)) or { panic('scratch font would not load: ${err}') }
	mut fs := shape.new_font_set()
	fs.add(f)
	opt := &layout.LayoutOptions{ script: 'DFLT' }
	return layout.layout_paragraph_with(shape.new_context(), text.runes(), .ltr, fs, 1000.0, opt)
}

fn test_fpp_byte_pins() {
	res := fpp_compile(fpp_src_kern)
	gpos := res.gpos or { panic('compile_fea returned no GPOS') }
	assert fpp_hex_kern.len == 160, 'the kern pin is not 80 bytes of hex'
	assert gpos.len == 80, 'kern GPOS is ${gpos.len} bytes, want 80'
	assert fpp_hex(gpos) == fpp_hex_kern, 'kern GPOS bytes moved:\n${fpp_hex(gpos)}'
	assert [fpp_be16(gpos, 4), fpp_be16(gpos, 6), fpp_be16(gpos, 8)] == [
		14,
		22,
		10,
	], 'SL/FL/LL offsets moved'
	// Lookup 0 is GPOS type 2, with one subtable at +8 from the lookup header.
	assert [fpp_be16(gpos, 30), fpp_be16(gpos, 32), fpp_be16(gpos, 34), fpp_be16(gpos, 36)] == [
		font.gpos_lookup_pair,
		0,
		1,
		8,
	], 'PairPos lookup header moved'
	// PairPos f1: format, coverage offset, vf1, vf2, pairSetCount, set offset.
	assert [fpp_be16(gpos, 38), fpp_be16(gpos, 40), fpp_be16(gpos, 42), fpp_be16(gpos, 44)] == [
		1,
		18,
		4,
		0,
	], 'PairPos f1 header / value formats moved'
	assert [fpp_be16(gpos, 46), fpp_be16(gpos, 48)] == [1, 12], 'pairSetCount or set offset moved'
	// Interleaved record: count, secondGlyph B, Value1 -40, then coverage.
	assert [fpp_be16(gpos, 50), fpp_be16(gpos, 52), fpp_i16(gpos, 54)] == [1, 2, -40], 'pair record moved'
	assert [fpp_be16(gpos, 56), fpp_be16(gpos, 58), fpp_be16(gpos, 60)] == [1, 1, 1], 'coverage is not [A]'
	fl := fpp_be16(gpos, 6)
	feature_at := fl + fpp_be16(gpos, fl + 2 + 4)
	assert gpos[fl + 2..fl + 6].bytestr() == 'kern', 'feature tag is not kern'
	assert [fpp_be16(gpos, feature_at + 2), fpp_be16(gpos, feature_at + 4)] == [1, 0], 'kern did not name lookup 0'

	// GSUB is still the no-op scaffold on a pos-only source.
	gsub := res.gsub or { panic('compile_fea returned no GSUB') }
	assert [fpp_be16(gsub, 30), fpp_be16(gsub, 38), fpp_be16(gsub, 42)] == [1, 1, 0], 'GSUB scaffold moved'

	// Source order does not decide the layout: firsts and seconds are sorted.
	sorted := fpp_compile(fpp_src_sorted)
	sg := sorted.gpos or { panic('sorted compile returned no GPOS') }
	assert [fpp_be16(sg, 42), fpp_be16(sg, 44), fpp_be16(sg, 46)] == [4, 0, 2], 'sorted GPOS lost vf1/vf2 or set count'
	assert [fpp_be16(sg, 48), fpp_be16(sg, 50)] == [14, 24], 'PairSet offsets are not in coverage order'
	// Set 0 belongs to A: records B(-40) then D(-40). Set 1 belongs to C: B(-40).
	assert [fpp_be16(sg, 52), fpp_be16(sg, 54), fpp_i16(sg, 56), fpp_be16(sg, 58), fpp_i16(sg, 60)] == [
		2,
		2,
		-40,
		4,
		-40,
	], 'A PairSet records are not sorted by second glyph'
	assert [fpp_be16(sg, 62), fpp_be16(sg, 64), fpp_i16(sg, 66)] == [1, 2, -40], 'C PairSet record moved'
	assert [fpp_be16(sg, 68), fpp_be16(sg, 70), fpp_be16(sg, 72), fpp_be16(sg, 74)] == [
		1,
		2,
		1,
		3,
	], 'first-glyph coverage is not sorted [A,C]'
}

fn test_fpp_engine_pins() {
	res := fpp_compile(fpp_src_kern)
	bytes := res.gpos or { panic('no GPOS for engine read') }
	gp := font.new_gpos(bytes) or { panic('new_gpos refused a compiled table') }
	assert gp.feature_tags() == ['kern'], 'GPOS reports tags ${gp.feature_tags()}'
	assert gp.script_tags() == ['dflt'], 'GPOS reports scripts ${gp.script_tags()}'
	assert gp.lookups_for_lang('DFLT', '', 'kern') == [u16(0)], 'kern resolved to the wrong lookup'
	assert gp.lookups.len == 1, 'engine read ${gp.lookups.len} lookups, want 1'
	assert gp.lookups[0].kind == font.gpos_lookup_pair, 'lookup kind is not PairPos'
	assert gp.lookups[0].pairs.len == 1, 'engine read ${gp.lookups[0].pairs.len} subtables, want 1'
	rule := gp.lookups[0].pairs[0]
	assert [rule.value_format1, rule.value_format2, rule.pair_sets.len] == [u16(4), u16(0), 1], 'value formats or set count are wrong'
	assert rule.pair_sets[0].seconds == [u16(2)], 'second glyph is not B'
	v := rule.pair_sets[0].records[0][0]
	assert [v.x_placement, v.y_placement, v.x_advance, v.y_advance, v.format] == [0, 0, -40, 0,
		4], 'record is not the measured -40 xAdvance'
	assert v.has_x_advance() && !v.has_y_advance(), 'only xAdvance should be present'
	if a := rule.offset_for(1, 2) {
		assert [a.x, a.y] == [-40, 0] && a.exists, 'offset_for lost the pair'
	} else {
		assert false, 'offset_for did not find A B'
	}
	if _ := rule.offset_for(1, 3) {
		assert false, 'offset_for answered an unlisted pair A C'
	}
	// kern_offset reports only xAdvance; vkern_offset needs vf bit 0x8.
	if a := gp.kern_offset(1, 2, 'DFLT', '') {
		assert [a.x, a.y] == [-40, 0], 'kern_offset is not -40'
	} else {
		assert false, 'kern_offset did not find A B'
	}
	if _ := gp.vkern_offset(1, 2, 'DFLT', '') {
		assert false, 'vkern_offset answered an xAdvance-only pair'
	}

	f := shape.load_font_bytes(fpp_scratch(bytes)) or { panic('scratch font would not load: ${err}') }
	if a := f.kern_offset(1, 2, 'DFLT', '') {
		assert a.x == -40, 'Font.kern_offset is not -40'
	} else {
		assert false, 'Font.kern_offset did not find A B'
	}
	if _ := f.kern_offset(2, 1, 'DFLT', '') {
		assert false, 'reversed pair B A was kerned'
	}

	named_res := fpp_compile(fpp_src_named)
	nb := named_res.gpos or { panic('named compile returned no GPOS') }
	ng := font.new_gpos(nb) or { panic('new_gpos refused the named table') }
	assert ng.lookups_for_lang('DFLT', '', 'kern') == [u16(0)], 'feature kern did not name lookup K'
	if a := ng.kern_offset(1, 2, 'DFLT', '') {
		assert a.x == -40, 'named lookup lost its pair record'
	} else {
		assert false, 'the named pair lookup did not fire'
	}
}

fn test_fpp_shape_pins() {
	res := fpp_compile(fpp_src_kern)
	gpos := res.gpos or { panic('no GPOS for scratch font') }
	f := shape.load_font_bytes(fpp_scratch(gpos)) or { panic('scratch font would not load: ${err}') }
	assert f.glyph_index(rune(0x41)) == 1, 'cmap lost A'
	assert f.glyph_index(rune(0x42)) == 2, 'cmap lost B'
	assert f.face.glyph_advance_units(1) == 500, 'advance is not the measured 500'
	line := fpp_line(gpos, 'AB')
	assert line.glyphs.len == 2, 'kern run has ${line.glyphs.len} glyphs, want 2'
	assert [line.glyphs[0].gid, line.glyphs[1].gid] == [u16(1), u16(2)], 'HB pin: AB draws gids [1,2]'
	assert [line.glyphs[0].advance, line.glyphs[1].advance] == [460.0, 500.0], 'HB pin: first advance is 460'
	assert [line.glyphs[0].x, line.glyphs[1].x] == [0.0, 460.0], 'xAdvance did not move the pen'
}

fn test_fpp_refusals() {
	// feaLib writes f2 with classDefs for these; this slice writes f1 only.
	fpp_refusal('feature kern { pos [A B] [C D] -40; } kern;', 'class operands in pos rules are not supported')
	fpp_refusal('@K = [A B]; feature kern { pos @K B -40; } kern;', 'class operands in pos rules are not supported')
	// A narrowing cast would silently wrap these into another adjustment.
	fpp_refusal('feature kern { pos A B 40000; } kern;', 'i16 range')
	fpp_refusal('feature kern { pos A B <-5 10 0 40000>; } kern;', 'i16 range')
	// Only two glyph operands are accepted.
	fpp_refusal('feature kern { pos A B C -40; } kern;', 'unsupported pos rule form')
	fpp_refusal("lookup K { } K;\nfeature kern { pos A' lookup K B; } kern;\n", 'unsupported pos rule form')
	// feaLib needs all four slots in an angle-bracket record.
	fpp_refusal('feature kern { pos A B <10 20>; } kern;', 'four slots')
	fpp_refusal('feature kern { pos Z B 30; } kern;', 'unknown glyph')
	// One lookup holds one shape, and the two tables need different types.
	fpp_refusal('feature kern { pos A 30; pos A B -40; } kern;', 'mixed single and pair positioning')
	fpp_refusal('feature liga { sub A by B; } liga;\nfeature kern { pos A B -40; } kern;\n', 'mixed GSUB/GPOS')
}

// fpp_scratch assembles the measured fixture font: eight empty-outline
// glyphs, cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and the
// compiled GPOS installed under its own tag.
fn fpp_scratch(gpos []u8) []u8 {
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
	name := font.build_name_minimal('FEA PairPos', 'Regular') or { panic('name: ${err}') }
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

// fpp_break_fix edits clones of the measured table. Changing vf1 from 4 to 1
// makes the same two bytes read as xPlacement: the pair no longer kerns.
// Raising -40 to +40 moves the pen to 540, and naming C instead of B makes
// AB an unlisted pair.
fn test_fpp_break_fix() {
	res := fpp_compile(fpp_src_kern)
	base := res.gpos or { panic('no baseline GPOS') }
	control := shape.load_font_bytes(fpp_scratch(base)) or { panic('baseline would not load: ${err}') }
	if a := control.kern_offset(1, 2, 'DFLT', '') {
		assert a.x == -40, 'baseline pair moved'
	} else {
		assert false, 'baseline has no pair record'
	}
	assert fpp_line(base, 'AB').glyphs[0].advance == 460.0, 'baseline advance is not 460'

	mut vf_edit := base.clone()
	vf_edit[43] = 1 // low byte of valueFormat 0x0004 -> 0x0001
	vf_font := shape.load_font_bytes(fpp_scratch(vf_edit)) or { panic('vf edit would not load: ${err}') }
	if _ := vf_font.kern_offset(1, 2, 'DFLT', '') {
		assert false, 'vf 4->1 still reported an xAdvance kern'
	}
	vf_line := fpp_line(vf_edit, 'AB')
	assert vf_line.glyphs[0].advance == 500.0, 'vf 4->1 still advanced by 460'

	mut adv_edit := base.clone()
	adv_edit[54] = 0 // xAdvance -40 (ffd8) -> +40 (0028)
	adv_edit[55] = 40
	adv_font := shape.load_font_bytes(fpp_scratch(adv_edit)) or { panic('advance edit would not load: ${err}') }
	if a := adv_font.kern_offset(1, 2, 'DFLT', '') {
		assert a.x == 40, 'xAdvance -40->+40 did not take'
	} else {
		assert false, 'advance edit lost the pair record'
	}
	assert fpp_line(adv_edit, 'AB').glyphs[0].advance == 540.0, 'xAdvance +40 did not yield 540'

	mut second_edit := base.clone()
	second_edit[53] = 3 // secondGlyph B (gid 2) -> C (gid 3)
	second_font := shape.load_font_bytes(fpp_scratch(second_edit)) or { panic('second-glyph edit would not load: ${err}') }
	if _ := second_font.kern_offset(1, 2, 'DFLT', '') {
		assert false, 'AB is still kerned after B->C'
	}
	if a := second_font.kern_offset(1, 3, 'DFLT', '') {
		assert a.x == -40, 'AC did not inherit the record'
	} else {
		assert false, 'AC was not kerned after B->C'
	}
	assert fpp_line(second_edit, 'AB').glyphs[0].advance == 500.0, 'AB still advanced by 460 after B->C'
	assert fpp_line(second_edit, 'AC').glyphs[0].advance == 460.0, 'AC did not get the -40 advance'
}
