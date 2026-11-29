module harfara

import harfara.font
import harfara.shape

// GSUB ligature-emission tests for `font/fea.v` (slice 14.3c).
// Self-contained like `fea_single_test.v`: every helper has a fel_ prefix, so
// `v test fea_ligature_test.v` compiles this file alone, and the big-endian
// readers duplicate the arithmetic on purpose — the pins prove the bytes the
// compiler emits, not the helpers that read them.
//
// The byte pins and the shaping answers below are recorded from the scoping
// pass's fontTools 4.66.1 / uharfbuzz 0.56.2 run: glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500, every source preceded by `languagesystem DFLT dflt;`. No
// Python is called at test time; the constants are the measurement.

const fel_src_basic = 'languagesystem DFLT dflt;\nfeature liga { sub A B by C; } liga;\n'
const fel_src_long = 'languagesystem DFLT dflt;\nfeature liga { sub A B by C; sub A B D by D; } liga;\n'
const fel_src_two = 'languagesystem DFLT dflt;\nfeature liga { sub B A by C; sub A B by C; } liga;\n'
const fel_src_named = 'languagesystem DFLT dflt;\nlookup L { sub A B by C; } L;\nfeature liga { lookup L; } liga;\n'

// fel_hex_basic is the whole 80-byte GSUB for fel_src_basic. Its subtable is
// `00 01 00 08 00 01 00 0e`: LigatureSubst f1, coverage at +8, one set at +14.
// The set holds one ligature at +4: glyph C (gid 3), componentCount 2, then B
// (gid 2). GPOS for the same source is still the 14.3a no-op scaffold.
const fel_hex_basic = '00010000000e0016000a00010014000164666c74003000016c69676100340004000000010008000100080001000e00010001000100010004000300020002000400000000ffff00010000000000010000'
const fel_hex_noop = '00010000000e0016000a00010014000164666c74002400016c69676100280001000000010008000100060000000100010000000400000000ffff00010000000000010000'

fn fel_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn fel_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn fel_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn fel_compile(src string) font.FeaResult {
	return font.compile_fea(src, fel_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn fel_refusal(src string, reason string) {
	if _ := font.compile_fea(src, fel_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn fel_gsub(src string) []u8 {
	res := fel_compile(src)
	return res.gsub or { panic('compile_fea returned no GSUB') }
}

// fel_sub_at finds the one subtable through the header offsets rather than
// assuming a fixed position, so a moved header is reported by the full pin
// instead of silently feeding a break-fix a wrong coordinate.
fn fel_sub_at(g []u8) int {
	ll := fel_be16(g, 8)
	lookup_at := ll + fel_be16(g, ll + 2)
	return lookup_at + fel_be16(g, lookup_at + 6)
}

fn fel_cov_at(g []u8, sub int) int {
	return sub + fel_be16(g, sub + 2)
}

fn fel_set_at(g []u8, sub int, i int) int {
	return sub + fel_be16(g, sub + 6 + 2 * i)
}

fn fel_lig_at(g []u8, set int, i int) int {
	return set + fel_be16(g, set + 2 + 2 * i)
}

fn fel_items(gids []u16) []font.Ligatable {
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

// fel_apply reads the compiled bytes with the engine and answers the gids of
// the fused run. The lookup list is asserted here because a feature that lost
// its wiring would otherwise look exactly like one whose rules did not fire.
fn fel_apply(gsub []u8, gids []u16) []u16 {
	gs := font.new_gsub(gsub, none) or { panic('new_gsub refused a compiled table') }
	lookups := gs.lookups_for_lang('DFLT', '', 'liga')
	assert lookups == [u16(0)], 'liga resolved to ${lookups}, want [0]'
	out := gs.substitute(lookups, fel_items(gids))
	mut result := []u16{cap: out.len}
	for item in out {
		result << item.gid
	}
	return result
}

// fel_scratch assembles the measured fixture font: eight empty-outline glyphs,
// cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and the compiled
// GSUB installed under its own tag.
fn fel_scratch(gsub []u8) []u8 {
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
	name := font.build_name_minimal('FEA Ligature', 'Regular') or { panic('name: ${err}') }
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

fn test_fel_basic_byte_pins() {
	res := fel_compile(fel_src_basic)
	g := res.gsub or { panic('compile_fea returned no GSUB') }
	assert fel_hex_basic.len == 160, 'the basic pin is not 80 bytes of hex'
	assert g.len == 80, 'basic GSUB is ${g.len} bytes, want 80'
	assert fel_hex(g) == fel_hex_basic, 'basic GSUB bytes moved:\n${fel_hex(g)}'
	assert [fel_be16(g, 4), fel_be16(g, 6), fel_be16(g, 8)] == [14, 22, 10], 'SL/FL/LL offsets moved'
	assert [fel_be16(g, 30), fel_be16(g, 32), fel_be16(g, 34), fel_be16(g, 36)] == [
		4,
		0,
		1,
		8,
	], 'type-4 lookup header moved'
	sub := fel_sub_at(g)
	cov := fel_cov_at(g, sub)
	set := fel_set_at(g, sub, 0)
	lig := fel_lig_at(g, set, 0)
	assert [fel_be16(g, sub), fel_be16(g, sub + 2), fel_be16(g, sub + 4), fel_be16(g, sub + 6)] == [
		1,
		8,
		1,
		14,
	], 'LigatureSubst f1 header / set offset moved'
	assert [fel_be16(g, cov), fel_be16(g, cov + 2), fel_be16(g, cov + 4)] == [1, 1, 1], 'coverage is not format 1 over [A]'
	assert [fel_be16(g, set), fel_be16(g, set + 2)] == [1, 4], 'LigatureSet count / ligature offset moved'
	assert [fel_be16(g, lig), fel_be16(g, lig + 2), fel_be16(g, lig + 4)] == [3, 2, 2], 'ligature bytes moved from C + [B]'
	assert g[lig..lig + 6].bytestr().len == 6, 'ligature record is short'

	fl := fel_be16(g, 6)
	feature_at := fl + fel_be16(g, fl + 2 + 4)
	assert g[fl + 2..fl + 6].bytestr() == 'liga', 'feature tag is not liga'
	assert [fel_be16(g, feature_at + 2), fel_be16(g, feature_at + 4)] == [1, 0], 'feature liga no longer names lookup 0'

	// The GPOS half is deliberately untouched by 14.3c.
	gp := res.gpos or { panic('compile_fea returned no GPOS') }
	assert fel_hex(gp) == fel_hex_noop, 'GPOS scaffold moved with a ligature rule'
}

fn test_fel_longest_rule_pins() {
	g := fel_gsub(fel_src_long)
	sub := fel_sub_at(g)
	cov := fel_cov_at(g, sub)
	assert [fel_be16(g, cov), fel_be16(g, cov + 2), fel_be16(g, cov + 4)] == [1, 1, 1], 'longest case coverage is not [A]'
	set := fel_set_at(g, sub, 0)
	assert [fel_be16(g, sub + 4), fel_be16(g, set)] == [1, 2], 'expected two ligatures in one set'
	lig0 := fel_lig_at(g, set, 0)
	lig1 := fel_lig_at(g, set, 1)
	// componentCount is one more than the component list: A B D -> D first.
	assert [fel_be16(g, lig0), fel_be16(g, lig0 + 2), fel_be16(g, lig0 + 4), fel_be16(g, lig0 + 6)] == [
		4,
		3,
		2,
		4,
	], 'longest ligature is not D <- [B D]'
	assert [fel_be16(g, lig1), fel_be16(g, lig1 + 2), fel_be16(g, lig1 + 4)] == [3, 2, 2], 'short ligature is not C <- [B]'

	gs := font.new_gsub(g, none) or { panic('new_gsub refused longest table') }
	assert gs.lookups[0].kind == font.gsub_lookup_ligature, 'lookup kind is not ligature'
	assert gs.lookups[0].ligatures.len == 1, 'expected one LigatureSet'
	assert gs.lookups[0].ligatures[0].first == 1, 'set does not start at A'
	rules := gs.lookups[0].ligatures[0].rules
	assert rules.len == 2, 'engine read ${rules.len} rules, want 2'
	assert rules[0].glyph == 4 && rules[0].components == [u16(2), 4], 'engine did not read the longest rule first'
	assert rules[1].glyph == 3 && rules[1].components == [u16(2)], 'engine lost the shorter rule'
	assert gs.lookups[0].longest_ligature == 2, 'longest component count is not 2'
}

fn test_fel_sorted_coverage_pins() {
	g := fel_gsub(fel_src_two)
	sub := fel_sub_at(g)
	cov := fel_cov_at(g, sub)
	// The source declares B first; the writer must sort coverage and move the
	// matching set with it, because the engine derives set.first from the
	// coverage index rather than from a field inside the set.
	assert [fel_be16(g, cov), fel_be16(g, cov + 2), fel_be16(g, cov + 4), fel_be16(g, cov + 6)] == [
		1,
		2,
		1,
		2,
	], 'coverage is not sorted [A,B]'
	set_a := fel_set_at(g, sub, 0)
	set_b := fel_set_at(g, sub, 1)
	lig_a := fel_lig_at(g, set_a, 0)
	lig_b := fel_lig_at(g, set_b, 0)
	assert [fel_be16(g, lig_a), fel_be16(g, lig_a + 2), fel_be16(g, lig_a + 4)] == [3, 2, 2], 'set 0 is not A B -> C'
	assert [fel_be16(g, lig_b), fel_be16(g, lig_b + 2), fel_be16(g, lig_b + 4)] == [3, 2, 1], 'set 1 is not B A -> C'

	gs := font.new_gsub(g, none) or { panic('new_gsub refused sorted table') }
	assert gs.lookups[0].ligatures.len == 2, 'expected two LigatureSets'
	assert gs.lookups[0].ligatures[0].first == 1, 'coverage index 0 is not A'
	assert gs.lookups[0].ligatures[1].first == 2, 'coverage index 1 is not B'
	assert fel_apply(g, [u16(1), 2]) == [u16(3)], 'A B did not fuse'
	assert fel_apply(g, [u16(2), 1]) == [u16(3)], 'B A did not fuse'
	assert fel_apply(g, [u16(1), 3]) == [u16(1), 3], 'a different second glyph fused'
}

fn test_fel_engine_apply() {
	g := fel_gsub(fel_src_basic)
	assert fel_apply(g, [u16(1), 2]) == [u16(3)], 'A B did not fuse into C'
	assert fel_apply(g, [u16(2), 1]) == [u16(2), 1], 'B A fused without a rule'
	assert fel_apply(g, [u16(1), 3]) == [u16(1), 3], 'A C fused without a rule'
	assert fel_apply(g, [u16(1), 2, 2]) == [u16(3), 2], 'fusion did not leave the third glyph alone'
	assert fel_apply(g, [u16(1)]) == [u16(1)], 'a lone first glyph fused'

	// longest-match wins on the effective sequence, not on source order.
	lg := fel_gsub(fel_src_long)
	assert fel_apply(lg, [u16(1), 2]) == [u16(3)], 'short pair lost when a longer rule exists'
	assert fel_apply(lg, [u16(1), 2, 4]) == [u16(4)], 'longer A B D did not win'
	assert fel_apply(lg, [u16(1), 2, 3]) == [u16(3), 3], 'a failed longer rule left A B fused'

	// Named lookups keep 14.3b's wiring: the feature names lookup 0 by name.
	ng := fel_gsub(fel_src_named)
	ns := font.new_gsub(ng, none) or { panic('new_gsub refused named lookup table') }
	nl := ns.lookups_for_lang('DFLT', '', 'liga')
	assert nl == [u16(0)], 'feature liga did not name lookup L: ${nl}'
	assert ns.lookups[0].kind == font.gsub_lookup_ligature, 'named lookup lost its ligature type'
	out := ns.substitute(nl, fel_items([u16(1), 2]))
	assert out.len == 1 && out[0].gid == 3, 'named lookup did not fuse A B'
}

fn test_fel_shape_apply() {
	// The measured HB pin: 'AB' shapes to gid 3 with the fixture's 500-unit
	// advance and the cluster of the first glyph it swallowed.
	res := fel_compile(fel_src_basic)
	gsub := res.gsub or { panic('no GSUB for scratch font') }
	f := shape.load_font_bytes(fel_scratch(gsub)) or { panic('scratch font would not load: ${err}') }
	assert f.glyph_index(rune(0x41)) == 1 && f.glyph_index(rune(0x42)) == 2, 'cmap lost A or B'
	assert f.face.glyph_advance_units(3) == 500, 'advance is not the measured 500'
	glyphs := [
		shape.Glyph{ gid: 1, advance: 500.0, cluster: 0 },
		shape.Glyph{ gid: 2, advance: 500.0, cluster: 1 },
	]
	out := f.substitute_glyphs(glyphs, 'DFLT', '', 1000.0, [], false)
	assert out.len == 1, 'liga changed the run to ${out.len} glyphs, want 1'
	assert out[0].gid == 3, 'AB drew gid ${out[0].gid}, want 3'
	assert out[0].advance == 500.0, 'fusion changed the advance'
	assert out[0].cluster == 0, 'fusion lost the first glyph cluster'
}

fn test_fel_refusals() {
	fel_refusal('feature liga { sub A Z by C; } liga;', 'unknown glyph')
	fel_refusal('feature liga { sub A B by Z; } liga;', 'unknown glyph')
	// One glyph on the left is a single substitution, not a ligature.
	one := fel_compile('feature liga { sub A by C; } liga;')
	og := one.gsub or { panic('single-source compile returned no GSUB') }
	os := font.new_gsub(og, none) or { panic('new_gsub refused single table') }
	assert os.lookups[0].kind == font.gsub_lookup_single, 'a lone component was emitted as a ligature'
	fel_refusal('feature liga { sub A by C D; } liga;', 'unsupported sub rule form')
	// A ligature has exactly one glyph on its right.
	fel_refusal('feature liga { sub A B by C D; } liga;', 'single glyph RHS required')
	fel_refusal('feature liga { sub A B by [C D]; } liga;', 'single glyph RHS required')
	// Classes cannot occupy one position of a ligature pattern.
	fel_refusal('@Cls = [ A B ]; feature liga { sub A @Cls by C; } liga;', 'class operand in ligature rule')
	fel_refusal('feature liga { sub [A B] C by D; } liga;', 'class operand in ligature rule')
	// Contextual rules stay in a later slice; a third glyph operand is not a pair.
	fel_refusal("feature liga { sub A B' by C; } liga;", 'unknown glyph')
	fel_refusal('feature liga { pos A B C 10; } liga;', 'unsupported pos rule form')
	fel_refusal('feature liga { sub A B by C; } liga;\nfeature kern { pos A 10; } kern;', 'mixed GSUB/GPOS')
	fel_refusal('feature liga { sub A B by C; sub A by B; } liga;', 'mixed single and ligature')
}

// test_fel_break_fix moves measured tables in four directions. Each edit is
// made on a clone of the emitted bytes, so the baseline answer is checked
// immediately before the mutated one and no edit can be mistaken for a rule
// that never existed.
fn test_fel_break_fix() {
	base := fel_gsub(fel_src_long)
	sub := fel_sub_at(base)
	cov := fel_cov_at(base, sub)
	set := fel_set_at(base, sub, 0)
	lig0 := fel_lig_at(base, set, 0)
	lig1 := fel_lig_at(base, set, 1)
	assert fel_apply(base, [u16(1), 2, 4]) == [u16(4)], 'baseline A B D did not fuse'

	// Swapping the components [B D] -> [D B] stops A B D from fusing; the
	// shorter A B rule still fires, and the new order fires on A D B.
	mut swapped := base.clone()
	tmp := swapped[lig0 + 5] // low byte of component 0 (B)
	swapped[lig0 + 5] = swapped[lig0 + 7] // low byte of component 1 (D)
	swapped[lig0 + 7] = tmp
	assert fel_apply(swapped, [u16(1), 2, 4]) == [u16(3), 4], 'swapped components still fused A B D'
	assert fel_apply(swapped, [u16(1), 4, 2]) == [u16(4)], 'swapped components did not fuse A D B'

	// Point set offset 0 at the second rule and set ligatureCount to 1: the
	// longest rule is gone and only the A B -> C fusion is left.
	mut dropped := base.clone()
	dropped[set + 1] = 1 // ligatureCount 2 -> 1 (low byte)
	dropped[set + 3] = u8(lig1 - set) // offset[0] now names the shorter rule
	assert fel_apply(dropped, [u16(1), 2, 4]) == [u16(3), 4], 'dropping the longest rule still fused three glyphs'
	assert fel_apply(dropped, [u16(1), 2]) == [u16(3)], 'dropping the longest rule also lost the short one'

	// A componentCount below 2 is refused by parse_ligature rather than
	// swallowed as a one-glyph ligature.
	mut short := base.clone()
	short[lig0 + 3] = 1 // componentCount 3 -> 1 (low byte); the reader refuses < 2
	assert fel_be16(base, lig0 + 2) == 3, 'longest rule no longer has three components'
	assert fel_apply(short, [u16(1), 2, 4]) == [u16(3), 4], 'componentCount edit still fused A B D'

	// Swapping the set offsets while coverage stays [A,B] pairs each set with
	// the wrong first glyph: A A and B B fuse, A B and B A do not.
	two := fel_gsub(fel_src_two)
	sub2 := fel_sub_at(two)
	cov2 := fel_cov_at(two, sub2)
	assert [fel_be16(two, cov2 + 4), fel_be16(two, cov2 + 6)] == [1, 2], 'two-first coverage moved'
	mut reordered := two.clone()
	t2 := reordered[sub2 + 7] // low byte of set offset 0
	reordered[sub2 + 7] = reordered[sub2 + 9]
	reordered[sub2 + 9] = t2
	assert fel_apply(two, [u16(1), 2]) == [u16(3)], 'baseline A B did not fuse'
	assert fel_apply(two, [u16(2), 1]) == [u16(3)], 'baseline B A did not fuse'
	assert fel_apply(reordered, [u16(1), 2]) == [u16(1), 2], 'reordered sets still fused A B'
	assert fel_apply(reordered, [u16(1), 1]) == [u16(3)], "reordered sets did not fuse A A with B's rule"
	assert fel_apply(reordered, [u16(2), 2]) == [u16(3)], "reordered sets did not fuse B B with A's rule"
}
