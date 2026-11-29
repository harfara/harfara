module harfara

import harfara.font
import harfara.layout
import harfara.shape

// End-to-end FEA integration gate for slice 14.3h (closes the 14.3 row).
// Self-contained like build_scratch_test.v: every helper has an fi_ prefix,
// so `v test fea_integration_test.v` compiles this file alone.
//
// The pins are recorded in tools/fearef.py (fontTools 4.66.1 table fields and
// uharfbuzz 0.56.2 shaped rows) and copied here as constants. No Python is
// called at test time. Glyph order is [.notdef,A,B,C,D,f,i,fi], cmap A→1
// B→2 C→3 D→4 f→5 i→6, upem 1000, all hmtx advances 500.
//
// One fixture has two source halves. compile_fea refuses a source mixing
// `sub` and `pos` rules (the two tables need different lookup types), so the
// GSUB half carries single substitution, ligature and contextual chain, and
// the GPOS half carries SinglePos and PairPos. Both halves compile through
// compile_fea, both table bodies go into Builder.set, and one scratch font
// exercises every supported rule kind at once. fontTools accepts both halves
// in one source; its field dict is recorded with the reference numbering,
// while the V compiler numbers lookups by declaration order. The test pins
// the semantic fields (tags, types, coverages, values) rather than indices.

const fi_src_gsub = "languagesystem DFLT dflt;\nlookup Single { sub A by D; } Single;\nfeature liga { sub f i by fi; } liga;\nfeature calt { sub A' lookup Single C; } calt;\n"
const fi_src_gpos = 'languagesystem DFLT dflt;\nlookup Kern { pos A B -40; } Kern;\nfeature kern { pos D <-5 0 30 0>; lookup Kern; } kern;\n'
const fi_src_no_singlepos = 'languagesystem DFLT dflt;\nlookup Kern { pos A B -40; } Kern;\nfeature kern { lookup Kern; } kern;\n'
const fi_src_mixed = "languagesystem DFLT dflt;\nlookup Single { sub A by D; } Single;\nlookup Kern { pos A B -40; } Kern;\nfeature liga { sub f i by fi; } liga;\nfeature calt { sub A' lookup Single C; } calt;\nfeature kern { pos D <-5 0 30 0>; lookup Kern; } kern;\n"

// FiPin is one recorded uharfbuzz row: x/y are offsets from the glyph's own
// pen position, which is how HB reports placement and how the engine's line
// positions are read back below (line x minus the running advance pen).
struct FiPin {
	gid     u16
	cluster int
	advance f64
	x       f64
	y       f64
}

struct FiTables {
	gsub []u8
	gpos []u8
}

fn fi_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

// fi_pins returns the complete recorded shaping answer for one fixture text.
// The rows are [gid, cluster, advance, HB x_offset, HB y_offset] in
// tools/fearef.py; the fixture name is the key.
fn fi_pins(text string, singlepos bool) []FiPin {
	if text == 'AB' {
		return [
			FiPin{ gid: 1, cluster: 0, advance: 460.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 2, cluster: 1, advance: 500.0, x: 0.0, y: 0.0 },
		]
	}
	if text == 'AC' {
		if singlepos {
			return [
				FiPin{ gid: 4, cluster: 0, advance: 530.0, x: -5.0, y: 0.0 },
				FiPin{ gid: 3, cluster: 1, advance: 500.0, x: 0.0, y: 0.0 },
			]
		}
		return [
			FiPin{ gid: 4, cluster: 0, advance: 500.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 3, cluster: 1, advance: 500.0, x: 0.0, y: 0.0 },
		]
	}
	if text == 'fiAC' {
		if singlepos {
			return [
				FiPin{ gid: 7, cluster: 0, advance: 500.0, x: 0.0, y: 0.0 },
				FiPin{ gid: 4, cluster: 2, advance: 530.0, x: -5.0, y: 0.0 },
				FiPin{ gid: 3, cluster: 3, advance: 500.0, x: 0.0, y: 0.0 },
			]
		}
		return [
			FiPin{ gid: 7, cluster: 0, advance: 500.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 4, cluster: 2, advance: 500.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 3, cluster: 3, advance: 500.0, x: 0.0, y: 0.0 },
		]
	}
	if text == 'fiAB' {
		return [
			FiPin{ gid: 7, cluster: 0, advance: 500.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 1, cluster: 2, advance: 460.0, x: 0.0, y: 0.0 },
			FiPin{ gid: 2, cluster: 3, advance: 500.0, x: 0.0, y: 0.0 },
		]
	}
	panic('no recorded pins for "${text}"')
}

fn fi_compile(gsub_src string, gpos_src string) FiTables {
	g := font.compile_fea(gsub_src, fi_order()) or { panic('GSUB compile: ${err.msg()}') }
	p := font.compile_fea(gpos_src, fi_order()) or { panic('GPOS compile: ${err.msg()}') }
	return FiTables{
		gsub: g.gsub or { panic('compile_fea returned no GSUB') }
		gpos: p.gpos or { panic('compile_fea returned no GPOS') }
	}
}

fn fi_fixture() FiTables {
	return fi_compile(fi_src_gsub, fi_src_gpos)
}

// fi_scratch assembles the measured font entirely from writers. cmap maps
// lowercase f to gid 5 (0x46 is uppercase F, which this fixture does not use).
fn fi_scratch(t FiTables) []u8 {
	advances := [u16(500), 500, 500, 500, 500, 500, 500, 500]
	lsbs := [i16(0), 0, 0, 0, 0, 0, 0, 0]
	head := font.build_head(1000, [0, 0, 0, 0]!, false) or { panic('head: ${err.msg()}') }
	maxp := font.build_maxp(8) or { panic('maxp: ${err.msg()}') }
	hhea := font.build_hhea(800, -200, 0, 8) or { panic('hhea: ${err.msg()}') }
	hmtx := font.build_hmtx(advances, lsbs, 8) or { panic('hmtx: ${err.msg()}') }
	glyf, loca := font.build_empty_glyf_loca(8, false) or { panic('glyf/loca: ${err.msg()}') }
	cmap := font.build_cmap4([
		font.CmapMapping{ cp: 0x41, gid: 1 },
		font.CmapMapping{ cp: 0x42, gid: 2 },
		font.CmapMapping{ cp: 0x43, gid: 3 },
		font.CmapMapping{ cp: 0x44, gid: 4 },
		font.CmapMapping{ cp: 0x66, gid: 5 },
		font.CmapMapping{ cp: 0x69, gid: 6 },
	]) or { panic('cmap: ${err.msg()}') }
	name := font.build_name_minimal('FEA Integration', 'Regular') or { panic('name: ${err.msg()}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('head set: ${err.msg()}') }
	b.set('maxp', maxp) or { panic('maxp set: ${err.msg()}') }
	b.set('hhea', hhea) or { panic('hhea set: ${err.msg()}') }
	b.set('hmtx', hmtx) or { panic('hmtx set: ${err.msg()}') }
	b.set('glyf', glyf) or { panic('glyf set: ${err.msg()}') }
	b.set('loca', loca) or { panic('loca set: ${err.msg()}') }
	b.set('cmap', cmap) or { panic('cmap set: ${err.msg()}') }
	b.set('name', name) or { panic('name set: ${err.msg()}') }
	b.set('GSUB', t.gsub) or { panic('GSUB set: ${err.msg()}') }
	b.set('GPOS', t.gpos) or { panic('GPOS set: ${err.msg()}') }
	return b.build() or { panic('scratch assembly: ${err.msg()}') }
}

fn fi_rows(t FiTables, text string) []shape.Glyph {
	f := shape.load_font_bytes(fi_scratch(t)) or { panic('fixture font would not load: ${err.msg()}') }
	mut fs := shape.new_font_set()
	fs.add(f)
	opt := &layout.LayoutOptions{ script: 'DFLT' }
	return layout.layout_paragraph_with(shape.new_context(), text.runes(), .ltr, fs, 1000.0, opt).glyphs
}

// fi_assert_rows checks the whole recorded row at once. The engine keeps a
// running pen in glyph.x, so HB's per-glyph offset is x minus that pen.
fn fi_assert_rows(glyphs []shape.Glyph, want []FiPin, text string) {
	assert glyphs.len == want.len, '${text}: shaped ${glyphs.len} glyphs, want ${want.len}'
	mut pen := 0.0
	for i, g in glyphs {
		assert g.gid == want[i].gid, '${text}[${i}]: gid ${g.gid}, want ${want[i].gid}'
		assert g.cluster == want[i].cluster, '${text}[${i}]: cluster ${g.cluster}, want ${want[i].cluster}'
		assert g.advance == want[i].advance, '${text}[${i}]: advance ${g.advance}, want ${want[i].advance}'
		assert g.x - pen == want[i].x, '${text}[${i}]: HB x offset ${g.x - pen}, want ${want[i].x}'
		assert g.y == want[i].y, '${text}[${i}]: HB y offset ${g.y}, want ${want[i].y}'
		pen += g.advance
	}
}

fn fi_file_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		i += 4
	}
	return sum & 0xffffffff
}

fn fi_sorted(tags []string) []string {
	mut out := tags.clone()
	out.sort()
	return out
}

fn fi_sorted_u16(vals []u16) []u16 {
	mut out := vals.clone()
	out.sort()
	return out
}

fn test_fi_reference_fields() {
	t := fi_fixture()
	gs := font.new_gsub(t.gsub, none) or { panic('new_gsub refused the compiled table') }
	assert fi_sorted(gs.script_tags()) == ['dflt'], 'GSUB script is not DFLT'
	assert fi_sorted(gs.feature_tags()) == ['calt', 'liga'], 'GSUB features are not liga/calt'
	assert gs.lookups_for_lang('DFLT', '', 'liga') == [u16(1)], 'liga did not name the ligature lookup'
	assert gs.lookups_for_lang('DFLT', '', 'calt') == [u16(2)], 'calt did not name the chain lookup'
	assert gs.lookups.len == 3, 'engine read ${gs.lookups.len} GSUB lookups, want 3'

	// fontTools lookup 0: SingleSubst A -> D, read back through the engine.
	assert gs.lookups[0].kind == font.gsub_lookup_single, 'lookup 0 is not SingleSubst'
	assert gs.lookups[0].singles.len == 1, 'lookup 0 has ${gs.lookups[0].singles.len} subtables'
	items := [font.Ligatable{ gid: 1, cluster: 0, source: 0 }]
	assert gs.substitute([u16(0)], items)[0].gid == 4, 'single lookup did not map A to D'

	// fontTools lookup 1: LigatureSubst f i -> fi.
	assert gs.lookups[1].kind == font.gsub_lookup_ligature, 'lookup 1 is not LigatureSubst'
	assert gs.lookups[1].ligatures.len == 1, 'lookup 1 has ${gs.lookups[1].ligatures.len} sets'
	set := gs.lookups[1].ligatures[0]
	assert set.first == 5 && set.rules.len == 1, 'ligature set is not [f]'
	assert set.rules[0].glyph == 7 && set.rules[0].components == [u16(6)], 'ligature rule is not f i -> fi'

	// fontTools lookup 2: ChainContextSubst f3, input A, lookahead C, record -> lookup 0.
	assert gs.lookups[2].kind == font.gsub_lookup_chain_context, 'lookup 2 is not a chain'
	chain := gs.lookups[2].chains[0]
	assert chain.backtrack.len == 0 && chain.input.len == 1 && chain.lookahead.len == 1, 'chain pattern is not A / C'
	assert font.coverage_index(chain.input[0], 1) != none, 'chain lost input A'
	assert font.coverage_index(chain.lookahead[0], 3) != none, 'chain lost lookahead C'
	assert chain.records == [font.ChainRecord{ position: 0, lookup: 0 }], 'chain record moved'

	gp := font.new_gpos(t.gpos) or { panic('new_gpos refused the compiled table') }
	assert fi_sorted(gp.script_tags()) == ['dflt'], 'GPOS script is not DFLT'
	assert gp.feature_tags() == ['kern'], 'GPOS features are not kern'
	assert fi_sorted_u16(gp.lookups_for_lang('DFLT', '', 'kern')) == [u16(0), 1], 'kern did not name both GPOS lookups'
	assert gp.lookups.len == 2, 'engine read ${gp.lookups.len} GPOS lookups, want 2'

	// fontTools lookup 0: PairPos f1, A B -> -40 xAdvance, vf2 zero.
	assert gp.lookups[0].kind == font.gpos_lookup_pair, 'GPOS lookup 0 is not PairPos'
	pair := gp.lookups[0].pairs[0]
	assert [pair.value_format1, pair.value_format2, pair.pair_sets.len] == [u16(4), u16(0), 1], 'PairPos value formats or set count moved'
	assert pair.pair_sets[0].seconds == [u16(2)], 'pair second glyph is not B'
	v := pair.pair_sets[0].records[0][0]
	assert [v.x_placement, v.y_placement, v.x_advance, v.y_advance, v.format] == [0, 0, -40, 0,
		4], 'pair record is not the measured -40 xAdvance'

	// fontTools lookup 1: SinglePos f1, D at (-5, 0, +30, 0), vf 0x5.
	assert gp.lookups[1].kind == font.gpos_lookup_single_position, 'GPOS lookup 1 is not SinglePos'
	sp := gp.lookups[1].singles[0]
	assert sp.format == u16(5) && sp.values.len == 1, 'SinglePos format or value count moved'
	s := sp.values[0]
	assert [s.x_placement, s.y_placement, s.x_advance, s.y_advance, s.format] == [-5, 0, 30, 0,
		5], 'SinglePos record moved'
}

fn test_fi_scratch_roundtrip() {
	t := fi_fixture()
	built := fi_scratch(t)
	assert fi_file_sum(built) == u64(0xB1B0AFBA), 'integrated font fails the whole-file checksum'
	text := font.textfont_dump(built) or { panic('integrated font would not dump: ${err.msg()}') }
	rebuilt := font.textfont_load(text) or { panic('integrated dump would not load: ${err.msg()}') }
	assert rebuilt == built, 'integrated textfont round-trip is not byte-symmetric'
	assert fi_file_sum(rebuilt) == u64(0xB1B0AFBA), 'rebuilt font fails the checksum'

	f := shape.load_font_bytes(built) or { panic('integrated font would not load: ${err.msg()}') }
	assert f.num_glyphs() == 8, 'shape.Font read ${f.num_glyphs()} glyphs, want 8'
	for case in [font.CmapMapping{ cp: 0x41, gid: 1 }, font.CmapMapping{ cp: 0x42, gid: 2 },
		font.CmapMapping{ cp: 0x43, gid: 3 }, font.CmapMapping{ cp: 0x44, gid: 4 },
		font.CmapMapping{ cp: 0x66, gid: 5 }, font.CmapMapping{ cp: 0x69, gid: 6 }] {
		assert f.glyph_index(rune(case.cp)) == case.gid, 'cmap lost U+${case.cp:x}'
	}
	assert f.face.glyph_advance_units(4) == 500, 'hmtx advance is not the measured 500'
	if a := f.kern_offset(1, 2, 'DFLT', '') {
		assert a.x == -40, 'assembled font lost the PairPos record'
	} else {
		assert false, 'assembled font did not resolve kern'
	}
}

fn test_fi_all_shape_pins() {
	t := fi_fixture()
	// Every rule kind at once, all recorded gid/advance/placement pins at once.
	for text in ['AB', 'AC', 'fiAC', 'fiAB'] {
		fi_assert_rows(fi_rows(t, text), fi_pins(text, true), text)
	}

	// The two substitution rules are not global: each off-switch removes only
	// its own effect from the same four-glyph run.
	f := shape.load_font_bytes(fi_scratch(t)) or { panic('fixture would not load: ${err.msg()}') }
	mut fs := shape.new_font_set()
	fs.add(f)
	no_liga := layout.layout_paragraph_with(shape.new_context(), 'fiAC'.runes(), .ltr, fs, 1000.0,
		&layout.LayoutOptions{ script: 'DFLT', features: ['-liga'] })
	assert no_liga.glyphs.len == 4, '-liga did not unfold fi'
	assert [no_liga.glyphs[0].gid, no_liga.glyphs[1].gid] == [u16(5), 6], '-liga lost f and i'
	no_calt := layout.layout_paragraph_with(shape.new_context(), 'fiAC'.runes(), .ltr, fs, 1000.0,
		&layout.LayoutOptions{ script: 'DFLT', features: ['-calt'] })
	assert [no_calt.glyphs[0].gid, no_calt.glyphs[1].gid] == [u16(7), 1], '-calt did not disable A to D'
	assert no_calt.glyphs[1].advance == 500.0, '-calt left the SinglePos advance on A'
}

// test_fi_rule_edit changes one PairPos byte (-40 -> +40) and checks that
// only the pair-driven rows move: the GSUB table, the chain/single-position
// rows, and every other field pin stay exactly where they were.
fn test_fi_rule_edit() {
	t := fi_fixture()
	for text in ['AB', 'AC', 'fiAC', 'fiAB'] {
		fi_assert_rows(fi_rows(t, text), fi_pins(text, true), text)
	}
	// The PairPos value record is the one ffd8 word in the compiled GPOS.
	assert t.gpos.len == 108, 'compiled GPOS is ${t.gpos.len} bytes, want 108'
	assert [t.gpos[64], t.gpos[65]] == [u8(0xff), u8(0xd8)], 'pair value is not at byte 64'
	mut edited_gpos := t.gpos.clone()
	edited_gpos[64] = 0
	edited_gpos[65] = 40
	edited := FiTables{
		gsub: t.gsub
		gpos: edited_gpos
	}

	fi_assert_rows(fi_rows(edited, 'AB'), [
		FiPin{ gid: 1, cluster: 0, advance: 540.0, x: 0.0, y: 0.0 },
		FiPin{ gid: 2, cluster: 1, advance: 500.0, x: 0.0, y: 0.0 },
	], 'AB after pair edit')
	fi_assert_rows(fi_rows(edited, 'fiAB'), [
		FiPin{ gid: 7, cluster: 0, advance: 500.0, x: 0.0, y: 0.0 },
		FiPin{ gid: 1, cluster: 2, advance: 540.0, x: 0.0, y: 0.0 },
		FiPin{ gid: 2, cluster: 3, advance: 500.0, x: 0.0, y: 0.0 },
	], 'fiAB after pair edit')
	// The chain and SinglePos rows are untouched by the pair edit.
	fi_assert_rows(fi_rows(edited, 'AC'), fi_pins('AC', true), 'AC after pair edit')
	fi_assert_rows(fi_rows(edited, 'fiAC'), fi_pins('fiAC', true), 'fiAC after pair edit')
	assert edited.gsub == t.gsub, 'a GPOS edit moved the GSUB table'
	gp := font.new_gpos(edited.gpos) or { panic('new_gpos refused the edited table') }
	assert gp.feature_tags() == ['kern'], 'the edit dropped the kern declaration'
	s := gp.lookups[1].singles[0].values[0]
	assert [s.x_placement, s.x_advance] == [-5, 30], 'the edit moved the SinglePos record'
}

// test_fi_rule_deletion removes the SinglePos rule but keeps the kern
// declaration. The recorded reference answer is no_singlepos.fea: D still
// substitutes from the chain, but its advance and placement are back to hmtx.
fn test_fi_rule_deletion() {
	t := fi_fixture()
	deleted := FiTables{
		gsub: t.gsub
		gpos: fi_compile(fi_src_gsub, fi_src_no_singlepos).gpos
	}
	gp := font.new_gpos(deleted.gpos) or { panic('new_gpos refused the deleted rule') }
	assert gp.feature_tags() == ['kern'], 'deleting the rule also dropped the feature declaration'
	assert gp.lookups_for_lang('DFLT', '', 'kern') == [u16(0)], 'kern no longer names the PairPos lookup'
	for text in ['AB', 'AC', 'fiAC', 'fiAB'] {
		fi_assert_rows(fi_rows(deleted, text), fi_pins(text, false), '${text} without SinglePos')
	}
	// Pair kern and both GSUB rules survive the deletion.
	assert deleted.gsub == t.gsub, 'deleting a GPOS rule moved GSUB'
	gs := font.new_gsub(deleted.gsub, none) or { panic('new_gsub refused the deleted fixture') }
	assert fi_sorted(gs.feature_tags()) == ['calt', 'liga'], 'deleting a GPOS rule moved GSUB features'
}

fn test_fi_mixed_kinds_refused() {
	// Why the fixture has two halves: one source with both kinds is refused
	// before any table is written, rather than dropping one of the two halves.
	if _ := font.compile_fea(fi_src_mixed, fi_order()) {
		assert false, 'a mixed GSUB/GPOS source compiled'
	} else {
		assert err.msg().contains('mixed GSUB/GPOS'), 'refused with "${err.msg()}", want mixed GSUB/GPOS'
	}
}
