module harfara

import harfara.font

// Compiler-core tests for `font/fea.v` (slice 14.3a, still valid after
// 14.3b): byte pins on the GSUB and GPOS scaffolds for rule-free sources,
// engine parse and resolution through `new_gsub`/`new_gpos`, the refusals,
// and two break-fix edits that move the score. Rule emission is pinned in
// `fea_single_test.v`.
//
// This file is self-contained like `build_scratch_test.v`: every helper it
// needs is defined here with a feac_ prefix, so `v test fea_core_test.v`
// compiles this file alone. The field readers duplicate the big-endian
// arithmetic on purpose — the pins prove the bytes the compiler emits, not
// the helpers that read them.
//
// The hex pin is the whole table, not a selected field: a scaffolding writer
// that quietly reordered its lists, padded a LangSys, or moved a lookup would
// still pass field-by-field checks while breaking a caller's byte comparison.
// The 14/22/10 header offsets are the scoping pass's fontTools 4.66.1 pin for
// a one-lookup, one-feature layout; this compiler lands on the same three
// numbers with its own deterministic ordering.

const feac_source_min = 'languagesystem DFLT dflt;\nfeature liga { } liga;\n'

// feac_hex_single is the full 68-byte GSUB and GPOS scaffold for
// feac_source_min. The two tables are byte-identical at this stage: a
// SingleSubst delta of 0 and a SinglePos valueFormat of 0 occupy the same
// two bytes, and the coverage is the same one-glyph format-1 table.
const feac_hex_single = '00010000000e0016000a00010014000164666c74002400016c69676100280001000000010008000100060000000100010000000400000000ffff00010000000000010000'

fn feac_order() []string {
	return ['.notdef', 'A', 'B', 'C']
}

fn feac_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn feac_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn feac_compile(src string) font.FeaResult {
	return font.compile_fea(src, feac_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

// feac_refusal feeds one source to the compiler and requires the named
// reason. A source that compiles is as much a failure as one refused for the
// wrong reason: the distinction between "duplicate lookup" and "rule kind
// not yet supported" is what a caller needs to fix the input.
fn feac_refusal(src string, reason string) {
	if _ := font.compile_fea(src, feac_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn test_feac_scaffold_byte_pins() {
	res := feac_compile(feac_source_min)
	gsub := res.gsub or { panic('compile_fea returned no GSUB') }
	gpos := res.gpos or { panic('compile_fea returned no GPOS') }
	assert gsub.len == 68, 'GSUB is ${gsub.len} bytes, want 68'
	assert gpos.len == 68, 'GPOS is ${gpos.len} bytes, want 68'
	assert feac_hex(gsub) == feac_hex_single, 'GSUB bytes moved:\n${feac_hex(gsub)}'
	assert feac_hex(gpos) == feac_hex_single, 'GPOS bytes moved:\n${feac_hex(gpos)}'
	assert feac_hex_single.len == 136, 'the byte pin is not 68 bytes of hex'

	// Header: version 1.0 and the scoping pass's SL/FL/LL offsets.
	assert [feac_be16(gsub, 0), feac_be16(gsub, 2)] == [1, 0], 'table version is not 1.0'
	assert [feac_be16(gsub, 4), feac_be16(gsub, 6), feac_be16(gsub, 8)] == [
		14,
		22,
		10,
	], 'SL/FL/LL offsets moved from 14/22/10'

	// LookupList at 10: one lookup, its table 20 bytes later, the lookup
	// carrying one subtable 8 bytes below its own start.
	assert feac_be16(gsub, 10) == 1, 'LookupList has ${feac_be16(gsub, 10)} lookups, want 1'
	assert feac_be16(gsub, 12) == 20, 'lookup offset from LookupList is not 20'
	assert [feac_be16(gsub, 30), feac_be16(gsub, 32), feac_be16(gsub, 34), feac_be16(gsub, 36)] == [
		1,
		0,
		1,
		8,
	], 'lookup header (type, flag, subtable count, subtable offset) moved'

	// The no-op subtable: SingleSubst f1 delta 0 (or SinglePos f1
	// valueFormat 0) over a one-glyph coverage for gid 0. Zero coverage would
	// be refused by parse_single_subst, so one glyph is deliberate.
	assert [feac_be16(gsub, 38), feac_be16(gsub, 40), feac_be16(gsub, 42)] == [1, 6, 0], 'subtable header moved'
	assert [feac_be16(gsub, 44), feac_be16(gsub, 46), feac_be16(gsub, 48)] == [1, 1, 0], 'coverage format 1 / one gid 0 moved'

	// ScriptList at 14: one `dflt` script (lowercased from DFLT so the
	// engine's resolver can find it), one default LangSys and no tagged ones.
	assert feac_be16(gsub, 14) == 1, 'ScriptList count is not 1'
	assert gsub[16..20].bytestr() == 'dflt', 'script tag is ${gsub[16..20].bytestr()}, want dflt'
	assert feac_be16(gsub, 20) == 36, 'script offset from ScriptList is not 36'
	assert [feac_be16(gsub, 50), feac_be16(gsub, 52)] == [4, 0], 'Script does not point straight at its default LangSys'
	assert [feac_be16(gsub, 54), feac_be16(gsub, 56), feac_be16(gsub, 58), feac_be16(gsub, 60)] == [
		0,
		0xffff,
		1,
		0,
	], 'default LangSys header / feature index moved'

	// FeatureList at 22: one `liga` feature naming lookup 0.
	assert feac_be16(gsub, 22) == 1, 'FeatureList count is not 1'
	assert gsub[24..28].bytestr() == 'liga', 'feature tag is ${gsub[24..28].bytestr()}, want liga'
	assert feac_be16(gsub, 28) == 40, 'feature offset from FeatureList is not 40'
	assert [feac_be16(gsub, 62), feac_be16(gsub, 64), feac_be16(gsub, 66)] == [0, 1, 0], 'Feature params / lookup count / index moved'
}

fn test_feac_engine_parse_and_resolve() {
	res := feac_compile(feac_source_min)
	gsub_bytes := res.gsub or { panic('no GSUB to parse') }
	gpos_bytes := res.gpos or { panic('no GPOS to parse') }

	gs := font.new_gsub(gsub_bytes, none) or { panic('new_gsub refused the baseline table') }
	assert gs.feature_tags() == ['liga'], 'GSUB reports tags ${gs.feature_tags()}'
	assert gs.script_tags() == ['dflt'], 'GSUB reports scripts ${gs.script_tags()}'
	lookups := gs.lookups_for_lang('DFLT', '', 'liga')
	assert lookups == [u16(0)], 'lookups_for_lang(DFLT, liga) is ${lookups}, want [0]'
	assert gs.lookups_for_lang('DFLT', '', 'kern').len == 0, 'an undeclared feature resolved'
	assert gs.lookups.len == 1, 'engine read ${gs.lookups.len} lookups, want 1'
	assert gs.lookups[0].kind == font.gsub_lookup_single, 'lookup kind is ${gs.lookups[0].kind}, want single'
	assert gs.lookups[0].singles.len == 1, 'engine read ${gs.lookups[0].singles.len} SingleSubst rules, want 1'
	assert gs.lookups[0].singles[0].delta == 0, 'no-op subtable has a nonzero delta'
	covered := font.coverage_index(gs.lookups[0].singles[0].ranges, 0) or {
		panic('gid 0 is not in the no-op coverage')
	}
	assert covered == 0, 'gid 0 has coverage index ${covered}, want 0'
	// The no-op rule must stay a no-op when applied.
	assert gs.apply(lookups, 0) == 0, 'the scaffold changed gid 0'

	gp := font.new_gpos(gpos_bytes) or { panic('new_gpos refused the baseline table') }
	assert gp.feature_tags() == ['liga'], 'GPOS reports tags ${gp.feature_tags()}'
	assert gp.script_tags() == ['dflt'], 'GPOS reports scripts ${gp.script_tags()}'
	gpos_lookups := gp.lookups_for_lang('DFLT', '', 'liga')
	assert gpos_lookups == [u16(0)], 'GPOS lookups_for_lang(DFLT, liga) is ${gpos_lookups}, want [0]'
	assert gp.lookups.len == 1, 'engine read ${gp.lookups.len} GPOS lookups, want 1'
	assert gp.lookups[0].kind == font.gpos_lookup_single_position, 'GPOS lookup kind is ${gp.lookups[0].kind}, want single'
	assert gp.lookups[0].singles.len == 1, 'engine read ${gp.lookups[0].singles.len} SinglePos rules, want 1'
	assert gp.lookups[0].singles[0].format == 0, 'no-op SinglePos has a nonzero valueFormat'

	// A tagged language system: the default LangSys carries nothing, and the
	// TRK record is where the feature resolves.
	tagged := feac_compile('languagesystem latn TRK;\nfeature liga { } liga;\n')
	tbytes := tagged.gsub or { panic('tagged compile returned no GSUB') }
	tg := font.new_gsub(tbytes, none) or { panic('new_gsub refused the tagged table') }
	assert tg.script_tags() == ['latn'], 'tagged script is ${tg.script_tags()}'
	assert tg.lookups_for_lang('latn', 'TRK', 'liga') == [u16(0)], 'tagged language did not resolve'
	assert tg.lookups_for_lang('latn', '', 'liga').len == 0, 'tagged feature leaked into the default LangSys'
	script_at := feac_be16(tbytes, 4) + feac_be16(tbytes, feac_be16(tbytes, 4) + 2 + 4)
	assert [feac_be16(tbytes, script_at), feac_be16(tbytes, script_at + 2)] == [
		10,
		1,
	], 'tagged Script default offset / langSysCount moved'
	assert tbytes[script_at + 4..script_at + 8].bytestr() == 'TRK ', 'tagged LangSys tag moved'
}

fn test_feac_declaration_order() {
	src := 'languagesystem latn TRK;\nlookup one { } one;\nlookup two { } two;\nfeature liga { } liga;\nfeature kern { } kern;\n'
	res := feac_compile(src)
	g := res.gsub or { panic('no GSUB from ordered source') }
	fl := feac_be16(g, 6)
	assert g.len == 120, 'two-lookup/two-feature table is ${g.len} bytes, want 120'
	assert [feac_be16(g, 4), fl, feac_be16(g, 8)] == [16, 24, 10], 'header offsets moved with two lists'
	assert feac_be16(g, 10) == 2, 'LookupList does not have two lookups'
	assert [feac_be16(g, 12), feac_be16(g, 14)] == [28, 36], 'lookup record offsets moved'
	assert feac_be16(g, fl) == 2, 'FeatureList does not have two features'
	// Both features name the two lookups in declaration order.
	for i in 0 .. 2 {
		at := fl + 2 + 6 * i
		feature_at := fl + feac_be16(g, at + 4)
		assert [feac_be16(g, feature_at + 2), feac_be16(g, feature_at + 4),
			feac_be16(g, feature_at + 6)] == [
			2,
			0,
			1,
		], 'feature ${i} does not name lookups [0, 1]'
	}
	parsed := font.new_gsub(g, none) or { panic('new_gsub refused the ordered table') }
	assert parsed.feature_tags() == ['liga', 'kern'], 'feature order is ${parsed.feature_tags()}'
	assert parsed.lookups_for_lang('latn', 'TRK', 'liga') == [u16(0), 1], 'feature 0 lost its lookup order'
	assert parsed.lookups_for_lang('latn', 'TRK', 'kern') == [u16(0), 1], 'feature 1 lost its lookup order'
}

fn test_feac_refusals() {
	// Registry errors.
	feac_refusal('lookup One { } One;\nlookup One { } One;\n', 'duplicate lookup')
	if _ := font.compile_fea(feac_source_min, []) {
		assert false, 'an empty glyph order compiled'
	} else {
		assert err.msg().contains('glyph order is empty'), 'empty order refused oddly: ${err.msg()}'
	}
	if _ := font.compile_fea(feac_source_min, ['.notdef', 'A', 'A']) {
		assert false, 'duplicate glyph names compiled'
	} else {
		assert err.msg().contains('duplicate glyph name'), 'duplicate glyph refused oddly: ${err.msg()}'
	}

	// Glyph names come from the caller, in class declarations and in rules.
	feac_refusal('@C = [ A Z ];', 'unknown glyph')
	feac_refusal('feature liga { sub Z by A; } liga;', 'unknown glyph')

	// Malformed syntax: a short tag, an unterminated block, a stray
	// declaration and a mismatched closing tag.
	feac_refusal('feature li { } li;', 'want 4')
	feac_refusal('languagesystem li dflt;', 'want 3 or 4')
	feac_refusal('feature liga {', 'expected')
	feac_refusal('garbage;', 'unexpected token')
	feac_refusal('feature liga { } kern;', 'closed by')
	feac_refusal('lookup One { } Two;', 'closed by')

	// Rules this compiler does not emit are refused, not silently dropped,
	// and a mixed source says why. `sub` is compiled since 14.3b and `pos`
	// since 14.3e (pair positioning since 14.3f); each has its own pins.
	feac_refusal('lookup One { pos A B C 10; } One;', 'unsupported pos rule form')
	feac_refusal('feature liga { lookup One; } liga;', 'unknown lookup')
	feac_refusal('feature liga { sub A by B; } liga;\nfeature kern { pos A 10; } kern;\n', 'mixed GSUB/GPOS')
}

// test_feac_break_fix moves the score twice. Flipping one byte of the
// feature tag leaves the table parseable but makes the asked tag unresolvable;
// flipping one feature lookup index keeps the tag resolving but lands on the
// wrong lookup. Both edits are made on a clone so the baseline stays intact.
fn test_feac_break_fix() {
	base := feac_compile(feac_source_min)
	g := base.gsub or { panic('no baseline GSUB') }
	fl := feac_be16(g, 6)
	control := font.new_gsub(g, none) or { panic('new_gsub refused the baseline table') }
	assert control.lookups_for_lang('DFLT', '', 'liga') == [u16(0)], 'baseline did not resolve liga'

	mut bad_tag := g.clone()
	// FeatureList at fl, one record at fl+2, tag bytes at fl+4: 'l','i','g','a'.
	bad_tag[fl + 4] = bad_tag[fl + 4] + 1 // 'g' -> 'h': liga becomes liha
	by_tag := font.new_gsub(bad_tag, none) or { panic('new_gsub refused the tag-flipped table') }
	assert !by_tag.feature_tags().contains('liga'), 'flipped tag still reports liga'
	assert by_tag.lookups_for_lang('DFLT', '', 'liga').len == 0, 'flipped tag still resolved liga'
	assert by_tag.lookups_for_lang('DFLT', '', 'liha') == [u16(0)], 'flipped tag did not resolve under its new name'

	ordered := feac_compile('lookup one { } one;\nlookup two { } two;\nfeature liga { } liga;\n')
	g2 := ordered.gsub or { panic('no ordered GSUB') }
	fl2 := feac_be16(g2, 6)
	feature_at := fl2 + feac_be16(g2, fl2 + 2 + 4)
	assert feac_be16(g2, feature_at + 4) == 0, 'baseline first lookup index is not 0'
	mut bad_index := g2.clone()
	bad_index[feature_at + 5] = 1 // low byte of the first lookup index
	by_index := font.new_gsub(bad_index, none) or { panic('new_gsub refused the index-flipped table') }
	assert by_index.lookups_for_lang('DFLT', '', 'liga') == [u16(1), 1], 'flipped lookup index did not move'
	assert by_index.lookups_for_lang('DFLT', '', 'liga') != [u16(0), 1], 'flipped index still resolved to lookup 0'
}
