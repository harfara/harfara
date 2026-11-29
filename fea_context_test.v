module harfara

import harfara.font
import harfara.shape

// GSUB contextual (chain f3) emission tests for `font/fea.v` (slice 14.3d).
// Self-contained like `fea_single_test.v` and `fea_ligature_test.v`: every
// helper has a fec_ prefix, so `v test fea_context_test.v` compiles this file
// alone, and the big-endian readers duplicate the arithmetic on purpose — the
// pins prove the bytes the compiler emits, not the helpers that read them.
//
// The byte pins and shaping answers below are recorded from the scoping pass's
// fontTools 4.66.1 / uharfbuzz 0.56.2 run: glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500, every source preceded by `languagesystem DFLT dflt;`. No
// Python is called at test time; the constants are the measurement.

const fec_src = "languagesystem DFLT dflt;\nlookup L1 { sub A by D; } L1;\nfeature calt { sub A' lookup L1 B; } calt;\n"
const fec_src_back = "languagesystem DFLT dflt;\nlookup L1 { sub A by D; sub B by D; } L1;\nfeature calt { sub A B' lookup L1; } calt;\n"
const fec_src_both = "languagesystem DFLT dflt;\nlookup L1 { sub A by D; sub B by D; } L1;\nfeature calt { sub A' lookup L1 B; } calt;\n"
const fec_src_named = "languagesystem DFLT dflt;\nlookup L1 { sub A by D; } L1;\nlookup L2 { sub A' lookup L1 B; } L2;\nfeature calt { lookup L2; } calt;\n"

fn fec_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn fec_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn fec_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn fec_compile(src string) font.FeaResult {
	return font.compile_fea(src, fec_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn fec_refusal(src string, reason string) {
	if _ := font.compile_fea(src, fec_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn fec_gsub(src string) []u8 {
	res := fec_compile(src)
	return res.gsub or { panic('compile_fea returned no GSUB') }
}

// fec_lookup_at and fec_sub_at find the bodies through the header offsets, so
// a moved LookupList is reported by the size/offset pins rather than silently
// feeding a break-fix a wrong coordinate.
fn fec_lookup_at(g []u8, i int) int {
	ll := fec_be16(g, 8)
	return ll + fec_be16(g, ll + 2 + 2 * i)
}

fn fec_sub_at(g []u8, i int) int {
	la := fec_lookup_at(g, i)
	return la + fec_be16(g, la + 6)
}

fn fec_cov_at(g []u8, sub int, off int) int {
	return sub + fec_be16(g, sub + off)
}

fn fec_items(gids []u16) []font.Ligatable {
	mut out := []font.Ligatable{cap: gids.len}
	for i, gid in gids {
		out << font.Ligatable{
			gid:     gid
			cluster: i
			source:  i
		}
	}
	return out
}

// fec_apply reads the compiled bytes with the engine and answers the gids of
// the run after calt. The lookup list is asserted here because a feature that
// lost its wiring would otherwise look exactly like a rule that did not fire.
fn fec_apply(g []u8, gids []u16) []u16 {
	gs := font.new_gsub(g, none) or { panic('new_gsub refused a compiled table') }
	lookups := gs.lookups_for_lang('DFLT', '', 'calt')
	assert lookups.len == 1 && lookups[0] == 1, 'calt resolved to ${lookups}, want [1]'
	out := gs.substitute(lookups, fec_items(gids))
	mut result := []u16{cap: out.len}
	for item in out {
		result << item.gid
	}
	return result
}

// fec_scratch assembles the measured fixture font: eight empty-outline glyphs,
// cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and the compiled
// GSUB installed under its own tag.
fn fec_scratch(gsub []u8) []u8 {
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
	name := font.build_name_minimal('FEA Context', 'Regular') or { panic('name: ${err}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('head set: ${err}') }
	b.set('maxp', maxp) or { panic('maxp set: ${err}') }
	b.set('hhea', hhea) or { panic('hhea set: ${err}') }
	b.set('hmtx', hmtx) or { panic('hmtx set: ${err}') }
	b.set('glyf', glyf) or { panic('glyf set: ${err}') }
	b.set('loca', loca) or { panic('loca set: ${err}') }
	b.set('cmap', cmap) or { panic('cmap set: ${err}') }
	b.set('name', name) or { panic('name set: ${err}') }
	b.set('GSUB', gsub) or { panic('GSUB set: ${err}') }
	return b.build() or { panic('scratch assembly: ${err}') }
}

fn test_fec_byte_pins() {
	res := fec_compile(fec_src)
	g := res.gsub or { panic('compile_fea returned no GSUB') }
	assert g.len == 108, 'contextual GSUB is ${g.len} bytes, want 108'
	assert fec_hex(g) == '0001000000100018000a00020016001e000164666c74004a000163616c74004e00010000000100100006000000010014000100060003000100010001000300000001001200010018000100000000000100010001000100010002000400000000ffff00010000000000010001', 'contextual GSUB bytes moved:\n${fec_hex(g)}'
	assert [fec_be16(g, 4), fec_be16(g, 6), fec_be16(g, 8)] == [16, 24, 10], 'SL/FL/LL offsets moved'

	// Lookup 0 is the referenced single substitution, still emitted as its own
	// standalone rule: type 1, subtable at +16, f1 with delta A(1) -> D(4).
	assert fec_lookup_at(g, 0) == 32, 'lookup 0 moved'
	assert [fec_be16(g, 32), fec_be16(g, 34), fec_be16(g, 36), fec_be16(g, 38)] == [
		1,
		0,
		1,
		16,
	], 'single lookup header moved'
	sub0 := fec_sub_at(g, 0)
	assert [fec_be16(g, sub0), fec_be16(g, sub0 + 2), fec_be16(g, sub0 + 4)] == [1, 6, 3], 'nested single subtable is not f1 with delta +3'
	cov0 := fec_cov_at(g, sub0, 2)
	assert [fec_be16(g, cov0), fec_be16(g, cov0 + 2), fec_be16(g, cov0 + 4)] == [1, 1, 1], 'nested single coverage is not [A]'

	// Lookup 1 is ChainContextSubst format 3. The field order below is the
	// chaining one, NOT the type-5 plain Context order.
	assert fec_lookup_at(g, 1) == 40, 'lookup 1 moved'
	assert [fec_be16(g, 40), fec_be16(g, 42), fec_be16(g, 44), fec_be16(g, 46)] == [
		6,
		0,
		1,
		20,
	], 'chain lookup header moved'
	sub := fec_sub_at(g, 1)
	assert sub == 60, 'chain subtable moved to ${sub}'
	assert [fec_be16(g, sub), fec_be16(g, sub + 2), fec_be16(g, sub + 4)] == [3, 0, 1], 'f3 format/backtrackCount/inputCount moved'
	assert fec_be16(g, sub + 6) == 18, 'input[0] coverage offset is not 18'
	assert [fec_be16(g, sub + 8), fec_be16(g, sub + 10)] == [1, 24], 'lookaheadCount or its coverage offset moved'
	assert [fec_be16(g, sub + 12), fec_be16(g, sub + 14), fec_be16(g, sub + 16)] == [
		1,
		0,
		0,
	], 'SubstLookupRecord is not (sequenceIndex=0, lookupListIndex=0)'
	input_cov := fec_cov_at(g, sub, 6)
	look_cov := fec_cov_at(g, sub, 10)
	assert [fec_be16(g, input_cov), fec_be16(g, input_cov + 2), fec_be16(g, input_cov + 4)] == [
		1,
		1,
		1,
	], 'input coverage is not format 1 over [A]'
	assert [fec_be16(g, look_cov), fec_be16(g, look_cov + 2), fec_be16(g, look_cov + 4)] == [
		1,
		1,
		2,
	], 'lookahead coverage is not format 1 over [B]'

	fl := fec_be16(g, 6)
	feature_at := fl + fec_be16(g, fl + 2 + 4)
	assert g[fl + 2..fl + 6].bytestr() == 'calt', 'feature tag is not calt'
	assert [fec_be16(g, feature_at + 2), fec_be16(g, feature_at + 4)] == [1, 1], 'feature calt no longer names lookup 1'

	// The GPOS half stays scaffolding: no chain lookup and no calt emission.
	gp := res.gpos or { panic('compile_fea returned no GPOS') }
	gp_ll := fec_be16(gp, 8)
	for i in 0 .. fec_be16(gp, gp_ll) {
		assert fec_be16(gp, fec_lookup_at(gp, i)) == 1, 'GPOS lookup ${i} is not the no-op scaffold'
	}
}

fn test_fec_backtrack_byte_pins() {
	g := fec_gsub(fec_src_back)
	sub := fec_sub_at(g, 1)
	// sub A B' lookup L1; names B as the single input glyph and A as backtrack.
	assert [fec_be16(g, sub), fec_be16(g, sub + 2), fec_be16(g, sub + 4)] == [3, 1, 18], 'f3 format/backtrackCount/backtrack offset moved'
	back_cov := fec_cov_at(g, sub, 4)
	input_cov := fec_cov_at(g, sub, 8)
	assert [fec_be16(g, back_cov), fec_be16(g, back_cov + 2), fec_be16(g, back_cov + 4)] == [
		1,
		1,
		1,
	], 'backtrack coverage is not [A]'
	assert [fec_be16(g, input_cov), fec_be16(g, input_cov + 2), fec_be16(g, input_cov + 4)] == [
		1,
		1,
		2,
	], 'input coverage is not [B]'
	// After the backtrack count and its one offset, inputCount sits at +8.
	assert [fec_be16(g, sub + 6), fec_be16(g, sub + 8), fec_be16(g, sub + 10), fec_be16(g, sub + 12)] == [
		1,
		24,
		0,
		1,
	], 'inputCount/input offset/lookaheadCount/recordCount moved in the backtrack form'
	assert [fec_be16(g, sub + 14), fec_be16(g, sub + 16)] == [0, 0], 'record moved in the backtrack form'
}

fn test_fec_engine_apply() {
	g := fec_gsub(fec_src)
	gs := font.new_gsub(g, none) or { panic('new_gsub refused GSUB') }
	assert gs.lookups[0].kind == font.gsub_lookup_single, 'the referenced lookup is not a standalone single'
	assert gs.lookups[0].singles.len == 1, 'the referenced single lookup has no subtable'
	assert gs.lookups[1].kind == font.gsub_lookup_chain_context, 'lookup 1 is not a chain context'
	chains := gs.lookups[1].chains
	assert chains.len == 1, 'engine read ${chains.len} chains, want 1'
	assert chains[0].backtrack.len == 0 && chains[0].input.len == 1 && chains[0].lookahead.len == 1, 'engine read the wrong pattern shape'
	assert font.coverage_index(chains[0].input[0], 1) != none, 'engine lost input A'
	assert font.coverage_index(chains[0].lookahead[0], 2) != none, 'engine lost lookahead B'
	assert chains[0].records == [font.ChainRecord{ position: 0, lookup: 0 }], 'engine read the wrong nested record'

	// The measured HB pin, read through the engine directly.
	assert fec_apply(g, [u16(1), 2]) == [u16(4), 2], 'AB did not substitute A to D'
	assert fec_apply(g, [u16(2), 1]) == [u16(2), 1], 'BA fired without a backtrack rule'
	assert fec_apply(g, [u16(1), 3]) == [u16(1), 3], 'AC fired with the wrong lookahead'
	assert fec_apply(g, [u16(1)]) == [u16(1)], 'a lone A fired without a lookahead'
	assert gs.substitute([u16(0)], fec_items([u16(1)]))[0].gid == 4, 'lookup 0 alone does not apply the nested single'

	// The other side of the mark: sub A B' lookup L1; matches AB at B.
	bg := fec_gsub(fec_src_back)
	bgs := font.new_gsub(bg, none) or { panic('new_gsub refused backtrack GSUB') }
	assert bgs.lookups[1].chains.len == 1, 'backtrack chain did not parse'
	assert bgs.lookups[1].chains[0].backtrack.len == 1 && bgs.lookups[1].chains[0].input.len == 1
		&& bgs.lookups[1].chains[0].lookahead.len == 0, 'backtrack chain shape moved'
	assert fec_apply(bg, [u16(1), 2]) == [u16(1), 4], 'AB did not substitute the marked B'
	assert fec_apply(bg, [u16(2), 1]) == [u16(2), 1], 'BA fired with the backtrack in the wrong order'
}

fn test_fec_named_lookup_chain() {
	// A named lookup can hold the chain as well as be the nested target: the
	// feature names L2 by declaration index, and L2 calls L1 by name.
	g := fec_gsub(fec_src_named)
	gs := font.new_gsub(g, none) or { panic('new_gsub refused named chain') }
	assert gs.lookups_for_lang('DFLT', '', 'calt') == [u16(1)], 'feature calt did not name L2'
	assert gs.lookups[0].kind == font.gsub_lookup_single, 'L1 lost its standalone single'
	assert gs.lookups[1].kind == font.gsub_lookup_chain_context, 'L2 lost its chain type'
	out := gs.substitute(gs.lookups_for_lang('DFLT', '', 'calt'), fec_items([u16(1), 2]))
	mut gids := []u16{}
	for item in out {
		gids << item.gid
	}
	assert gids == [u16(4), 2], 'named chain did not substitute A to D: ${gids}'
}

fn test_fec_shape_apply() {
	res := fec_compile(fec_src)
	gsub := res.gsub or { panic('no GSUB for scratch font') }
	f := shape.load_font_bytes(fec_scratch(gsub)) or { panic('scratch font would not load: ${err}') }
	assert f.glyph_index(rune(0x41)) == 1 && f.glyph_index(rune(0x42)) == 2, 'cmap lost A or B'
	assert f.face.glyph_advance_units(4) == 500, 'advance is not the measured 500'
	glyphs := [
		shape.Glyph{ gid: 1, advance: 500.0, cluster: 0 },
		shape.Glyph{ gid: 2, advance: 500.0, cluster: 1 },
	]
	out := f.substitute_glyphs(glyphs, 'DFLT', '', 1000.0, [], false)
	assert out.len == 2, 'calt changed the run to ${out.len} glyphs, want 2'
	assert [out[0].gid, out[1].gid] == [u16(4), 2], 'AB drew ${out[0].gid},${out[1].gid}, want 4,2'
	assert out[0].advance == 500.0 && out[1].advance == 500.0, 'context changed an advance'
	assert [out[0].cluster, out[1].cluster] == [0, 1], 'context changed a cluster'

	// Turning calt off is the control: the nested single is not a global rule.
	off := f.substitute_glyphs(glyphs, 'DFLT', '', 1000.0, ['-calt'], false)
	assert [off[0].gid, off[1].gid] == [u16(1), 2], '-calt did not disable the chain'
}

fn test_fec_refusals() {
	fec_refusal("feature calt { sub A' lookup Missing B; } calt;", 'unknown lookup')
	fec_refusal('lookup L1 { sub A by D; } L1; feature calt { sub A B lookup L1; } calt;', 'no marked glyph')
	fec_refusal('feature calt { ignore sub A B; } calt;', 'unsupported ignore')
	fec_refusal("lookup L1 { sub A by D; } L1; feature calt { sub A' lookup L1 B C; } calt;", 'exactly one context glyph')
	fec_refusal("lookup L1 { sub A by D; } L1; feature calt { sub A' lookup L1 B; sub C' lookup L1 D; } calt;", 'multiple contextual rules')
	fec_refusal("lookup L1 { sub A by D; } L1; feature calt { sub A' lookup L1 B'; } calt;", 'multiple marked glyphs')
	fec_refusal("lookup L1 { sub A by D; sub A' lookup L1 B; } L1; feature calt { lookup L1; } calt;", 'mixed contextual')
	fec_refusal("lookup L1 { sub A by D; } L1; feature calt { sub A' lookup L1 B; sub A by D; } calt;", 'mixed contextual')
	fec_refusal('feature calt { pos A B C 10; } calt;', 'unsupported pos rule form')
	fec_refusal("lookup L1 { sub A by D; } L1; feature calt { sub A' lookup L1 B; } calt;\nfeature kern { pos A 10; } kern;", 'mixed GSUB/GPOS')
}

// test_fec_break_fix moves the emitted bytes in two directions. Each edit is
// made on a clone of the compiled table, with the baseline checked immediately
// before it, so no edit can be mistaken for a rule that never existed.
fn test_fec_break_fix() {
	base := fec_gsub(fec_src_both)
	sub := fec_sub_at(base, 1)
	assert fec_apply(base, [u16(1), 2]) == [u16(4), 2], 'baseline A B did not substitute A'

	// The record's sequenceIndex is the one field that decides which matched
	// input glyph the nested lookup runs on. Moving it past the single input
	// position makes the chain stop firing; lookup 0 is still intact.
	mut moved := base.clone()
	moved[sub + 15] = 1 // seqIndex 0 -> 1 (low byte at record start)
	assert fec_be16(base, sub + 14) == 0, 'baseline record no longer names position 0'
	assert fec_apply(moved, [u16(1), 2]) == [u16(1), 2], 'seqIndex 1 still substituted position 0'
	ms := font.new_gsub(moved, none) or { panic('new_gsub refused seqIndex mutation') }
	assert ms.lookups[0].kind == font.gsub_lookup_single, 'seqIndex edit lost the nested single'

	// Widen the input to two glyphs with the old lookahead coverage as input[1],
	// drop the lookahead, and keep seqIndex 1: the nested lookup now fires on
	// the second glyph. This is the direct control that position 1, not the
	// nested lookup alone, was what skipped the substitution above.
	mut widened := base.clone()
	widened[sub + 5] = 2 // inputCount 1 -> 2
	widened[sub + 9] = widened[sub + 11] // input[1] offset = old lookahead offset
	widened[sub + 11] = 0 // lookaheadCount 1 -> 0, shifting the field that follows
	widened[sub + 15] = 1 // seqIndex 0 -> 1
	assert fec_apply(widened, [u16(1), 2]) == [u16(1), 4], 'seqIndex 1 did not substitute the second glyph'

	// Changing the lookahead coverage from B to C stops the pattern matching
	// A B, while the named single lookup still parses and applies on its own.
	mut ahead := base.clone()
	look_cov := fec_cov_at(base, sub, 10)
	assert fec_be16(base, look_cov + 4) == 2, 'baseline lookahead is no longer B'
	ahead[look_cov + 5] = 3 // lookahead glyph B (gid 2) -> C (gid 3)
	assert fec_apply(ahead, [u16(1), 2]) == [u16(1), 2], 'changed lookahead still fired the chain'
	ags := font.new_gsub(ahead, none) or { panic('new_gsub refused lookahead mutation') }
	assert ags.lookups[0].kind == font.gsub_lookup_single && ags.lookups[0].singles.len == 1, 'lookahead edit lost the nested single'
	assert ags.substitute([u16(0)], fec_items([u16(1)]))[0].gid == 4, 'nested single no longer applies A to D'
	assert fec_apply(ahead, [u16(1), 3]) == [u16(4), 3], 'chain did not follow the new lookahead C'
}
