module harfara

import harfara.font
import harfara.layout
import harfara.shape

// FEA contextual `pos` emission tests (14.3g, deferred shaping feature).
//
// Self-contained like fea_context_test.v and fea_pairpos_test.v: every helper
// has an fcp_ prefix so `v test fea_contextpos_test.v` compiles this file
// alone, and the big-endian readers duplicate the arithmetic on purpose — the
// pins prove the bytes the writer emits, not the helpers that read them.
//
// The reference is fontTools 4.66.1 feaLib for the GPOS fields and uharfbuzz
// 0.56.2 for the shaped rows, measured on this source with glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500. No Python is called at test time; the constants are the
// measurement. feaLib writes lookup type 8, ChainContextPos format 3, input
// [A], lookahead [B] and one PosLookupRecord (0,0) naming the nested SinglePos
// (vf 4, xAdvance 30). HB shapes AB as A advance 530 and leaves AC and BA
// alone. The V writer emits the same semantic fields at its own byte offsets.

const fcp_src = "languagesystem DFLT dflt;\nlookup L1 { pos A 30; } L1;\nfeature kern { pos A' lookup L1 B; } kern;\n"
const fcp_src_back = "languagesystem DFLT dflt;\nlookup L1 { pos B 30; } L1;\nfeature kern { pos A B' lookup L1; } kern;\n"
const fcp_src_named = "languagesystem DFLT dflt;\nlookup L1 { pos A 30; } L1;\nlookup L2 { pos A' lookup L1 B; } L2;\nfeature kern { lookup L2; } kern;\n"
const fcp_src_deleted = 'languagesystem DFLT dflt;\nlookup L1 { } L1;\nfeature kern { } kern;\n'

const fcp_hex = '0001000000100018000a00020016001e000164666c74004c00016b65726e005000010000000100100008000000010016000100080004001e000100010001000300000001001200010018000100000000000100010001000100010002000400000000ffff00010000000000010001'

fn fcp_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn fcp_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn fcp_i16(data []u8, off int) int {
	v := fcp_be16(data, off)
	return if v >= 0x8000 { v - 0x10000 } else { v }
}

fn fcp_hexstr(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn fcp_compile(src string) font.FeaResult {
	return font.compile_fea_contextpos(src, fcp_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn fcp_refusal(src string, reason string) {
	if _ := font.compile_fea_contextpos(src, fcp_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn fcp_lookup_at(g []u8, i int) int {
	ll := fcp_be16(g, 8)
	return ll + fcp_be16(g, ll + 2 + 2 * i)
}

fn fcp_sub_at(g []u8, i int) int {
	la := fcp_lookup_at(g, i)
	return la + fcp_be16(g, la + 6)
}

// fcp_chain_cov answers the single glyph named by a format-3 coverage field.
fn fcp_chain_cov(g []u8, sub int, off int) int {
	at := sub + fcp_be16(g, sub + off)
	assert [fcp_be16(g, at), fcp_be16(g, at + 2)] == [1, 1], 'coverage is not format 1 over one glyph'
	return fcp_be16(g, at + 4)
}

fn fcp_line(gpos []u8, text string) layout.Line {
	f := shape.load_font_bytes(fcp_scratch(gpos)) or { panic('scratch font would not load: ${err}') }
	mut fs := shape.new_font_set()
	fs.add(f)
	opt := &layout.LayoutOptions{ script: 'DFLT' }
	return layout.layout_paragraph_with(shape.new_context(), text.runes(), .ltr, fs, 1000.0, opt)
}

// fcp_scratch assembles the measured fixture font: eight empty-outline glyphs,
// cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and the
// compiled GPOS installed under its own tag.
fn fcp_scratch(gpos []u8) []u8 {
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
	name := font.build_name_minimal('FEA ContextPos', 'Regular') or { panic('name: ${err}') }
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

fn test_fcp_byte_pins() {
	res := fcp_compile(fcp_src)
	g := res.gpos or { panic('compile_fea_contextpos returned no GPOS') }
	assert fcp_hex.len == 220, 'the pin is not 110 bytes of hex'
	assert g.len == 110, 'contextual GPOS is ${g.len} bytes, want 110'
	assert fcp_hexstr(g) == fcp_hex, 'contextual GPOS bytes moved:\n${fcp_hexstr(g)}'
	assert [fcp_be16(g, 4), fcp_be16(g, 6), fcp_be16(g, 8)] == [16, 24, 10], 'SL/FL/LL offsets moved'
	// Lookup 0 is the nested SinglePos, still emitted on its own: type 1,
	// subtable at 48, vf 4 with one ValueRecord xAdvance 30 over coverage [A].
	assert fcp_lookup_at(g, 0) == 32, 'lookup 0 moved'
	assert [fcp_be16(g, 32), fcp_be16(g, 34), fcp_be16(g, 36), fcp_be16(g, 38)] == [
		1,
		0,
		1,
		16,
	], 'nested SinglePos lookup header moved'
	sub0 := fcp_sub_at(g, 0)
	assert sub0 == 48, 'nested SinglePos subtable moved to ${sub0}'
	assert [fcp_be16(g, sub0), fcp_be16(g, sub0 + 2), fcp_be16(g, sub0 + 4)] == [1, 8, 4], 'nested f1 header moved'
	assert fcp_i16(g, sub0 + 6) == 30, 'nested xAdvance is not 30'
	assert [fcp_be16(g, sub0 + 8), fcp_be16(g, sub0 + 10), fcp_be16(g, sub0 + 12)] == [
		1,
		1,
		1,
	], 'nested coverage is not [A]'

	// Lookup 1 is ChainContextPos format 3 with the chaining field order,
	// not the plain type-5 Context order. Its lookup type is 8, not the 6 a
	// ChainContextSubst would carry.
	assert fcp_lookup_at(g, 1) == 40, 'lookup 1 moved'
	assert [fcp_be16(g, 40), fcp_be16(g, 42), fcp_be16(g, 44), fcp_be16(g, 46)] == [
		font.gpos_lookup_chain_context,
		0,
		1,
		22,
	], 'chain lookup header moved or type is not 8'
	sub := fcp_sub_at(g, 1)
	assert sub == 62, 'chain subtable moved to ${sub}'
	assert [fcp_be16(g, sub), fcp_be16(g, sub + 2), fcp_be16(g, sub + 4)] == [3, 0, 1], 'f3 format/backtrack/input counts moved'
	assert fcp_be16(g, sub + 6) == 18, 'input coverage offset is not 18'
	assert [fcp_be16(g, sub + 8), fcp_be16(g, sub + 10)] == [1, 24], 'lookahead count or offset moved'
	assert [fcp_be16(g, sub + 12), fcp_be16(g, sub + 14), fcp_be16(g, sub + 16)] == [
		1,
		0,
		0,
	], 'PosLookupRecord is not (sequenceIndex=0, lookupListIndex=0)'
	assert fcp_chain_cov(g, sub, 6) == 1, 'input coverage is not [A]'
	assert fcp_chain_cov(g, sub, 10) == 2, 'lookahead coverage is not [B]'
	fl := fcp_be16(g, 6)
	feature_at := fl + fcp_be16(g, fl + 2 + 4)
	assert g[fl + 2..fl + 6].bytestr() == 'kern', 'feature tag is not kern'
	assert [fcp_be16(g, feature_at + 2), fcp_be16(g, feature_at + 4)] == [1, 1], 'kern does not name only the chain'

	// GSUB stays the no-op scaffold on a pos-only source.
	gsub := res.gsub or { panic('compile_fea_contextpos returned no GSUB') }
	assert [fcp_be16(gsub, 32), fcp_be16(gsub, 40), fcp_be16(gsub, 42)] == [1, 1, 0], 'GSUB scaffold moved'
}

// The backtrack form names the marked glyph as the input and the other glyph
// as backtrack. feaLib writes the same shape, and the record still names the
// nested lookup at sequence index zero.
fn test_fcp_backtrack_byte_pins() {
	g := fcp_compile(fcp_src_back).gpos or { panic('backtrack compile returned no GPOS') }
	sub := fcp_sub_at(g, 1)
	assert [fcp_be16(g, sub), fcp_be16(g, sub + 2), fcp_be16(g, sub + 4)] == [3, 1, 18], 'f3 format/backtrack count/offset moved'
	assert fcp_chain_cov(g, sub, 4) == 1, 'backtrack coverage is not [A]'
	assert fcp_chain_cov(g, sub, 8) == 2, 'input coverage is not [B]'
	assert [fcp_be16(g, sub + 6), fcp_be16(g, sub + 8), fcp_be16(g, sub + 10), fcp_be16(g, sub + 12)] == [
		1,
		24,
		0,
		1,
	], 'input count/offset/lookahead count/record count moved in backtrack form'
	assert [fcp_be16(g, sub + 14), fcp_be16(g, sub + 16)] == [0, 0], 'backtrack record moved'
}

fn test_fcp_engine_pins() {
	bytes := fcp_compile(fcp_src).gpos or { panic('no GPOS for engine read') }
	gp := font.new_gpos(bytes) or { panic('new_gpos refused a compiled table') }
	assert gp.feature_tags() == ['kern'], 'GPOS reports tags ${gp.feature_tags()}'
	assert gp.script_tags() == ['dflt'], 'GPOS reports scripts ${gp.script_tags()}'
	assert gp.lookups_for_lang('DFLT', '', 'kern') == [u16(1)], 'kern resolved to ${gp.lookups_for_lang('DFLT', '', 'kern')}'
	assert gp.lookups.len == 2, 'engine read ${gp.lookups.len} lookups, want 2'
	assert gp.lookups[0].kind == font.gpos_lookup_single_position, 'nested lookup is not SinglePos'
	v := gp.lookups[0].singles[0].value_for(1) or { panic('nested single lost A') }
	assert [v.x_advance, v.x_placement, v.format] == [30, 0, 4], 'nested value is not the measured +30 xAdvance'
	assert gp.lookups[1].kind == font.gpos_lookup_chain_context, 'lookup 1 is not ChainContextPos'
	chain := gp.lookups[1].chains
	assert chain.len == 1, 'engine read ${chain.len} chains, want 1'
	assert chain[0].backtrack.len == 0 && chain[0].input.len == 1 && chain[0].lookahead.len == 1, 'chain pattern shape moved'
	assert font.coverage_index(chain[0].input[0], 1) != none, 'engine lost input A'
	assert font.coverage_index(chain[0].lookahead[0], 2) != none, 'engine lost lookahead B'
	assert chain[0].records == [font.ContextRecord{ position: 0, lookup: 0 }], 'engine read the wrong nested record'

	apps := gp.apply_contextual([u16(1), 2], 'DFLT', '', none)
	assert apps == [font.ChainApplication{ at: 0, lookup: 0 }], 'AB did not match the chain: ${apps}'
	assert gp.apply_contextual([u16(1), 3], 'DFLT', '', none).len == 0, 'AC matched without B as lookahead'
	assert gp.apply_contextual([u16(2), 1], 'DFLT', '', none).len == 0, 'BA matched with the pattern reversed'
}

fn test_fcp_named_lookup_and_shape_pins() {
	named := fcp_compile(fcp_src_named).gpos or { panic('named compile returned no GPOS') }
	ng := font.new_gpos(named) or { panic('new_gpos refused the named table') }
	assert ng.lookups_for_lang('DFLT', '', 'kern') == [u16(1)], 'feature kern did not name L2'
	assert ng.lookups[1].kind == font.gpos_lookup_chain_context, 'L2 lost its chain type'

	g := fcp_compile(fcp_src).gpos or { panic('no GPOS for scratch font') }
	gp := font.new_gpos(g) or { panic('new_gpos refused the compiled table') }
	f := shape.load_font_bytes(fcp_scratch(g)) or { panic('scratch font would not load: ${err}') }
	assert f.glyph_index(rune(0x41)) == 1 && f.glyph_index(rune(0x42)) == 2, 'cmap lost A or B'
	assert f.face.glyph_advance_units(1) == 500, 'advance is not the measured 500'
	// HB: AB applies +30 to A because B is the lookahead; AC, BA and a lone A
	// do not match, so their advances stay at the font's 500.
	assert [fcp_line(g, 'AB').glyphs[0].advance, fcp_line(g, 'AB').glyphs[1].advance] == [
		530.0,
		500.0,
	], 'HB pin: AB did not advance A by 30'
	assert [fcp_line(g, 'AC').glyphs[0].advance, fcp_line(g, 'AC').glyphs[1].advance] == [
		500.0,
		500.0,
	], 'HB pin: AC fired without B as lookahead'
	assert [fcp_line(g, 'BA').glyphs[0].advance, fcp_line(g, 'BA').glyphs[1].advance] == [
		500.0,
		500.0,
	], 'HB pin: BA fired with the pattern reversed'
	// HB applies the nested SinglePos to the matched input only: on ABC the
	// chain reports one application at A, exactly as it does on AB.
	assert gp.apply_contextual([u16(1), 2, 3], 'DFLT', '', none) == [
		font.ChainApplication{ at: 0, lookup: 0 },
	], 'HB-level application on ABC named more than A'
	assert fcp_line(g, 'ABC').glyphs[0].advance == 530.0, 'ABC did not advance A by 30'
	// The engine's kern pass pays a matched span to every pair it covers,
	// which on a three glyph run includes the following pair. That is the
	// engine's chaining-kern approximation, not HB's per-glyph application;
	// it is recorded here so the difference is visible rather than silent.
	assert fcp_line(g, 'ABC').glyphs[1].advance == 530.0, 'engine span adjustment moved'
	assert fcp_line(g, 'ABC').glyphs[2].advance == 500.0, 'ABC changed the final glyph'
}

fn test_fcp_refusals() {
	fcp_refusal("feature kern { pos A' lookup Missing B; } kern;", 'unknown lookup')
	fcp_refusal('lookup L1 { pos A 30; } L1; feature kern { pos A B lookup L1; } kern;', 'no marked glyph')
	fcp_refusal("lookup L1 { pos A 30; } L1; feature kern { pos A' lookup L1 B C; } kern;", 'exactly one context glyph')
	fcp_refusal("lookup L1 { pos A 30; } L1; feature kern { pos A' lookup L1 B'; } kern;", 'multiple marked glyphs')
	fcp_refusal("lookup L1 { pos A 30; } L1; feature kern { pos A' lookup L1 B; pos C' lookup L1 D; } kern;", 'multiple contextual rules')
	fcp_refusal('feature kern { pos [A B] C 10; } kern;', 'class operands')
	fcp_refusal('feature kern { pos Z B 30; } kern;', 'unknown glyph')
	fcp_refusal('feature liga { sub A by B; } liga;\nfeature kern { pos A 30; } kern;', 'mixed GSUB/GPOS')
}

// The one-rule edit changes the lookahead from B to C: AB stops matching and
// AC starts. The deletion edit points the record at a lookup that does not
// exist, so the chain still matches but its nested SinglePos is gone. Both are
// checked against a baseline read immediately before each edit.
fn test_fcp_edit_and_deletion() {
	base := fcp_compile(fcp_src).gpos or { panic('no baseline GPOS') }
	assert fcp_line(base, 'AB').glyphs[0].advance == 530.0, 'baseline AB is not 530'
	assert fcp_line(base, 'AC').glyphs[0].advance == 500.0, 'baseline AC is not 500'
	sub := fcp_sub_at(base, 1)
	assert sub == 62 && fcp_be16(base, sub + 10) == 24, 'baseline chain coverage moved'
	look_cov := sub + fcp_be16(base, sub + 10)
	assert fcp_be16(base, look_cov + 4) == 2, 'baseline lookahead is no longer B'

	mut edited := base.clone()
	edited[look_cov + 5] = 3 // lookahead glyph B (gid 2) -> C (gid 3)
	assert fcp_chain_cov(edited, fcp_sub_at(edited, 1), 10) == 3, 'lookahead edit did not take'
	assert fcp_line(edited, 'AB').glyphs[0].advance == 500.0, 'AB still matched after B -> C'
	assert fcp_line(edited, 'AC').glyphs[0].advance == 530.0, 'AC did not inherit the chain'
	eng := font.new_gpos(edited) or { panic('new_gpos refused the edited table') }
	assert eng.lookups[0].kind == font.gpos_lookup_single_position, 'lookahead edit lost the nested single'

	mut deleted := base.clone()
	deleted[sub + 17] = 9 // record lookupListIndex 0 -> out of range
	assert fcp_be16(base, sub + 16) == 0, 'baseline record did not name lookup 0'
	assert fcp_be16(deleted, sub + 16) == 9, 'record deletion edit did not take'
	assert fcp_line(deleted, 'AB').glyphs[0].advance == 500.0, 'AB still advanced after deleting the nested lookup'
	dg := font.new_gpos(deleted) or { panic('new_gpos refused the deletion edit') }
	assert dg.lookups[0].kind == font.gpos_lookup_single_position && dg.lookups[0].singles.len == 1, 'deletion edit lost the nested lookup body'

	// Deleting the rule from the source removes the chain lookup altogether:
	// an empty feature names only the no-op lookup, so AB keeps 500.
	empty := fcp_compile(fcp_src_deleted).gpos or { panic('deleted source returned no GPOS') }
	ng := font.new_gpos(empty) or { panic('new_gpos refused the deleted source') }
	for l in ng.lookups {
		assert l.chains.len == 0, 'a source with no context rule still emitted a chain'
	}
	assert fcp_line(empty, 'AB').glyphs[0].advance == 500.0, 'the deleted rule still advanced A'
}
