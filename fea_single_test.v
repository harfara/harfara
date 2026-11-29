module harfara

import harfara.font
import harfara.shape

// GSUB single-substitution emission tests for `font/fea.v` (slice 14.3b).
// Self-contained like `fea_core_test.v`: every helper has a feas_ prefix, so
// `v test fea_single_test.v` compiles this file alone, and the big-endian
// readers duplicate the arithmetic on purpose — the pins prove the bytes the
// compiler emits, not the helpers that read them.
//
// The byte pins and the shaping answers below are recorded from the scoping
// pass's fontTools 4.66.1 / uharfbuzz 0.56.2 run: glyph order
// [.notdef,A,B,C,D,f,i,fi], cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, all
// advances 500, every source preceded by `languagesystem DFLT dflt;`. No
// Python is called at test time; the constants are the measurement.
//
// feaLib folds the equal-delta list case into the same f1 as a single rule
// (coverage [A,B], delta +2), and uses f2 only when the deltas inside one
// lookup differ. The f2 case here is emitted by this compiler and read back
// by parse_single_subst, whose coverage-index mapping is the thing under
// test: substituteGlyphIDs[i] must follow the i-th covered glyph.

const feas_src_f1 = 'languagesystem DFLT dflt;\nfeature liga { sub A by B; } liga;\n'
const feas_src_list = 'languagesystem DFLT dflt;\nfeature liga { sub [A B] by [C D]; } liga;\n'
const feas_src_f2 = 'languagesystem DFLT dflt;\nfeature ccmp { sub A by B; sub B by D; } ccmp;\n'

// feas_hex_f1 is the whole 68-byte GSUB for feas_src_f1. Its subtable is
// `00 01 00 0e 00 01 ...`: f1, coverage at +6, deltaGlyphID +1, coverage
// [gid 1]. GPOS for the same source is still the 14.3a no-op scaffold.
const feas_hex_f1 = '00010000000e0016000a00010014000164666c74002400016c69676100280001000000010008000100060001000100010001000400000000ffff00010000000000010000'
const feas_hex_list = '00010000000e0016000a00010014000164666c74002600016c696761002a00010000000100080001000600020001000200010002000400000000ffff00010000000000010000'
const feas_hex_f2 = '00010000000e0016000a00010014000164666c74002a000163636d70002e00010000000100080002000a0002000200040001000200010002000400000000ffff00010000000000010000'
const feas_hex_noop = '00010000000e0016000a00010014000164666c74002400016c69676100280001000000010008000100060000000100010000000400000000ffff00010000000000010000'

fn feas_order() []string {
	return ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']
}

fn feas_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

fn feas_i16(data []u8, off int) int {
	v := feas_be16(data, off)
	return if v >= 0x8000 { v - 0x10000 } else { v }
}

fn feas_hex(data []u8) string {
	mut out := ''
	for b in data {
		out += '${b:02x}'
	}
	return out
}

fn feas_compile(src string) font.FeaResult {
	return font.compile_fea(src, feas_order()) or {
		panic('compile refused a valid source: ${err.msg()}')
	}
}

fn feas_refusal(src string, reason string) {
	if _ := font.compile_fea(src, feas_order()) {
		assert false, 'source compiled but should have been refused: ${reason}'
	} else {
		assert err.msg().contains(reason), 'refused with "${err.msg()}", want "${reason}"'
	}
}

fn feas_cov_index(ranges []font.CoverageRange, gid u16) int {
	return font.coverage_index(ranges, gid) or { -1 }
}

fn test_feas_f1_byte_pins() {
	res := feas_compile(feas_src_f1)
	g := res.gsub or { panic('compile_fea returned no GSUB') }
	assert feas_hex_f1.len == 136, 'the f1 pin is not 68 bytes of hex'
	assert g.len == 68, 'f1 GSUB is ${g.len} bytes, want 68'
	assert feas_hex(g) == feas_hex_f1, 'f1 GSUB bytes moved:\n${feas_hex(g)}'
	assert [feas_be16(g, 4), feas_be16(g, 6), feas_be16(g, 8)] == [14, 22, 10], 'SL/FL/LL offsets moved'
	assert [feas_be16(g, 30), feas_be16(g, 32), feas_be16(g, 34), feas_be16(g, 36)] == [
		1,
		0,
		1,
		8,
	], 'lookup header moved'
	assert [feas_be16(g, 38), feas_be16(g, 40), feas_i16(g, 42)] == [1, 6, 1], 'f1 subtable header moved'
	assert [feas_be16(g, 44), feas_be16(g, 46), feas_be16(g, 48)] == [1, 1, 1], 'f1 coverage (format, count, gid 1) moved'
	fl := feas_be16(g, 6)
	feature_at := fl + feas_be16(g, fl + 2 + 4)
	assert g[fl + 2..fl + 6].bytestr() == 'liga', 'feature tag is not liga'
	assert [feas_be16(g, feature_at + 2), feas_be16(g, feature_at + 4)] == [1, 0], 'feature liga no longer names lookup 0'

	// The GPOS half is deliberately untouched by 14.3b.
	gp := res.gpos or { panic('compile_fea returned no GPOS') }
	assert feas_hex(gp) == feas_hex_noop, 'GPOS scaffold moved with a sub rule'

	// feaLib's equal-delta fold: one f1 over coverage [A,B] with delta +2.
	list := feas_compile(feas_src_list)
	lg := list.gsub or { panic('list compile returned no GSUB') }
	assert feas_hex_list.len == 140, 'the list pin is not 70 bytes of hex'
	assert lg.len == 70, 'list GSUB is ${lg.len} bytes, want 70'
	assert feas_hex(lg) == feas_hex_list, 'list GSUB bytes moved:\n${feas_hex(lg)}'
	assert [feas_be16(lg, 38), feas_be16(lg, 40), feas_i16(lg, 42)] == [1, 6, 2], 'folded coverage lost its +2 delta'
	assert [feas_be16(lg, 44), feas_be16(lg, 46), feas_be16(lg, 48), feas_be16(lg, 50)] == [
		1,
		2,
		1,
		2,
	], 'folded coverage is not [A,B]'
}

fn test_feas_f2_byte_pins() {
	res := feas_compile(feas_src_f2)
	g := res.gsub or { panic('compile_fea returned no GSUB') }
	assert feas_hex_f2.len == 148, 'the f2 pin is not 74 bytes of hex'
	assert g.len == 74, 'f2 GSUB is ${g.len} bytes, want 74'
	assert feas_hex(g) == feas_hex_f2, 'f2 GSUB bytes moved:\n${feas_hex(g)}'
	// f2 header: format 2, coverage at +10, glyphCount 2, substitutes [2,4].
	assert [feas_be16(g, 38), feas_be16(g, 40), feas_be16(g, 42)] == [2, 10, 2], 'f2 subtable header moved'
	assert [feas_be16(g, 44), feas_be16(g, 46)] == [2, 4], 'explicit substitute list moved'
	assert [feas_be16(g, 48), feas_be16(g, 50), feas_be16(g, 52), feas_be16(g, 54)] == [
		1,
		2,
		1,
		2,
	], 'f2 coverage is not [A,B]'
	fl := feas_be16(g, 6)
	assert g[fl + 2..fl + 6].bytestr() == 'ccmp', 'feature tag is not ccmp'
	feature_at := fl + feas_be16(g, fl + 2 + 4)
	assert [feas_be16(g, feature_at + 2), feas_be16(g, feature_at + 4)] == [1, 0], 'ccmp no longer names lookup 0'
}

fn test_feas_engine_apply() {
	for case in [feas_src_f1, feas_src_list, feas_src_f2] {
		res := feas_compile(case)
		bytes := res.gsub or { panic('no GSUB for engine read') }
		gs := font.new_gsub(bytes, none) or { panic('new_gsub refused a compiled table') }
		tag := if case == feas_src_f2 { 'ccmp' } else { 'liga' }
		assert gs.feature_tags() == [tag], 'GSUB reports tags ${gs.feature_tags()}'
		lookups := gs.lookups_for_lang('DFLT', '', tag)
		assert lookups == [u16(0)], '${tag} resolved to ${lookups}, want [0]'
		assert gs.lookups.len == 1, 'engine read ${gs.lookups.len} lookups, want 1'
		assert gs.lookups[0].kind == font.gsub_lookup_single, 'lookup kind is not single'
		assert gs.lookups[0].singles.len == 1, 'engine read ${gs.lookups[0].singles.len} subtables, want 1'
	}
	// Read the actual mappings, rather than only the headers.
	f1 := feas_compile(feas_src_f1)
	b1 := f1.gsub or { panic('no f1 GSUB') }
	g1 := font.new_gsub(b1, none) or { panic('new_gsub refused f1') }
	l1 := g1.lookups_for_lang('DFLT', '', 'liga')
	assert g1.apply(l1, 1) == 2, 'f1 did not turn A (gid 1) into B (gid 2)'
	assert g1.apply(l1, 2) == 2, 'f1 changed uncovered B'
	assert g1.apply(l1, 3) == 3, 'f1 changed uncovered C'
	assert g1.apply(l1, 4) == 4, 'f1 changed uncovered D'

	list := feas_compile(feas_src_list)
	bl := list.gsub or { panic('no list GSUB') }
	gl := font.new_gsub(bl, none) or { panic('new_gsub refused list') }
	ll := gl.lookups_for_lang('DFLT', '', 'liga')
	assert feas_cov_index(gl.lookups[0].singles[0].ranges, 1) == 0, 'A is not coverage index 0'
	assert feas_cov_index(gl.lookups[0].singles[0].ranges, 2) == 1, 'B is not coverage index 1'
	assert gl.apply(ll, 1) == 3, 'list did not turn A into C'
	assert gl.apply(ll, 2) == 4, 'list did not turn B into D'
	assert gl.apply(ll, 3) == 3, 'list changed uncovered C'

	f2 := feas_compile(feas_src_f2)
	b2 := f2.gsub or { panic('no f2 GSUB') }
	g2 := font.new_gsub(b2, none) or { panic('new_gsub refused f2') }
	l2 := g2.lookups_for_lang('DFLT', '', 'ccmp')
	sub2 := g2.lookups[0].singles[0]
	assert font.covered_count(sub2.ranges) == 2, 'f2 coverage does not hold A and B'
	assert sub2.subs.len == 2, 'f2 substitute list is not aligned with coverage'
	assert feas_cov_index(sub2.ranges, 1) == 0, 'f2 gave A the wrong coverage index'
	assert feas_cov_index(sub2.ranges, 2) == 1, 'f2 gave B the wrong coverage index'
	assert g2.apply(l2, 1) == 2, 'f2 did not turn A into B'
	assert g2.apply(l2, 2) == 4, 'f2 did not turn B into D'
	assert g2.apply(l2, 3) == 3, 'f2 changed uncovered C'
	assert g2.apply(l2, 4) == 4, 'f2 changed uncovered D'
}

fn test_feas_named_lookup() {
	// A named lookup keeps index 0; a `lookup One;` line in the feature makes
	// it reachable there. Rules in a named lookup use the same f1 path.
	src := 'languagesystem DFLT dflt;\nlookup One { sub A by B; } One;\nfeature liga { lookup One; } liga;\n'
	res := feas_compile(src)
	gsub := res.gsub or { panic('named lookup compile returned no GSUB') }
	gs := font.new_gsub(gsub, none) or { panic('new_gsub refused named lookup table') }
	lookups := gs.lookups_for_lang('DFLT', '', 'liga')
	assert lookups == [u16(0)], 'feature liga did not name lookup One: ${lookups}'
	assert gs.lookups[0].singles.len == 1, 'named lookup lost its subtable'
	assert gs.apply(lookups, 1) == 2, 'named lookup did not turn A into B'
	assert gs.apply(lookups, 2) == 2, 'named lookup changed uncovered B'

	// An empty feature still names every lookup, as it did in 14.3a.
	empty := feas_compile('lookup One { sub A by B; } One;\nfeature liga { } liga;\n')
	eb := empty.gsub or { panic('empty feature compile returned no GSUB') }
	eg := font.new_gsub(eb, none) or { panic('new_gsub refused empty-feature table') }
	el := eg.lookups_for_lang('DFLT', '', 'liga')
	assert el == [u16(0)], 'empty feature did not name lookup 0'
	assert eg.apply(el, 1) == 2, 'empty feature did not reach the named lookup'
}

// feas_scratch assembles the measured fixture font: eight empty-outline
// glyphs, cmap A→1 B→2 C→3 D→4 f→5 i→6, upem 1000, every advance 500, and
// the compiled GSUB installed under its own tag.
fn feas_scratch(gsub []u8) []u8 {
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
	name := font.build_name_minimal('FEA Single', 'Regular') or { panic('name: ${err}') }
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

fn test_feas_shape_substitute() {
	for case in [feas_src_f1, feas_src_list, feas_src_f2] {
		res := feas_compile(case)
		gsub := res.gsub or { panic('no GSUB for scratch font') }
		f := shape.load_font_bytes(feas_scratch(gsub)) or { panic('scratch font would not load: ${err}') }
		assert f.glyph_index(rune(0x41)) == 1, 'cmap lost A'
		assert f.glyph_index(rune(0x42)) == 2, 'cmap lost B'
		assert f.face.glyph_advance_units(2) == 500, 'advance is not the measured 500'
		glyphs := [
			shape.Glyph{ gid: 1, advance: 500.0, cluster: 0 },
			shape.Glyph{ gid: 2, advance: 500.0, cluster: 1 },
		]
		out := f.substitute_glyphs(glyphs, 'DFLT', '', 1000.0, [], false)
		assert out.len == 2, 'single substitution changed the run length'
		if case == feas_src_f2 {
			assert [out[0].gid, out[1].gid] == [u16(2), 4], 'shape.Glyph substitution gave ${out[0].gid},${out[1].gid}, want 2,4'
		} else if case == feas_src_list {
			assert [out[0].gid, out[1].gid] == [u16(3), 4], 'shape.Glyph substitution gave ${out[0].gid},${out[1].gid}, want 3,4'
		} else {
			// The measured HB pin: 'A' shapes to gid 2 with advance 500 here.
			assert [out[0].gid, out[1].gid] == [u16(2), 2], 'shape.Glyph substitution gave ${out[0].gid},${out[1].gid}, want 2,2'
		}
		assert out[0].advance == 500.0, 'substitution changed the advance'
	}
}

fn test_feas_refusals() {
	feas_refusal('feature liga { sub Z by A; } liga;', 'unknown glyph')
	feas_refusal('@Left = [ A B ]; @Right = [ C D f ]; feature liga { sub @Left by @Right; } liga;', 'unequal list lengths')
	feas_refusal('feature liga { sub A by [ C D ]; } liga;', 'class vs single mismatch')
	feas_refusal('feature liga { sub A by B; sub A by C; } liga;', 'conflicting substitutions')
	feas_refusal('feature liga { sub A from [ B ]; } liga;', 'unsupported sub rule form')
	feas_refusal('feature liga { pos A B C 10; } liga;', 'unsupported pos rule form')
	feas_refusal('feature liga { sub A by B; } liga;\nfeature kern { pos A 10; } kern;\n', 'mixed GSUB/GPOS')
	feas_refusal('feature liga { lookup Missing; } liga;', 'unknown lookup')

	// A uniform delta of +39999 fits a gid but not the signed 16-bit
	// deltaGlyphID field, so f1 cannot represent it. The large glyph order is
	// built in the test; no font file is read.
	mut big_order := []string{}
	big_order << '.notdef'
	big_order << 'A'
	for i in 2 .. 40000 {
		big_order << 'g${i}'
	}
	big_order << 'Z'
	if _ := font.compile_fea('feature liga { sub A by Z; } liga;', big_order) {
		assert false, 'an out-of-range delta compiled into f1'
	} else {
		assert err.msg().contains('delta out of gid range'), 'out-of-range delta refused oddly: ${err.msg()}'
	}
}

// test_feas_break_fix moves the score three times on clones of the measured
// tables: a delta one higher draws the wrong glyph, swapping one f2 substitute
// moves only that glyph, and zeroing the coverage count stops the lookup from
// firing at all (the engine coverage-gates position zero before walking it).
fn test_feas_break_fix() {
	f1 := feas_compile(feas_src_f1)
	base := f1.gsub or { panic('no baseline GSUB') }
	control := font.new_gsub(base, none) or { panic('new_gsub refused baseline') }
	lookups := control.lookups_for_lang('DFLT', '', 'liga')
	assert control.apply(lookups, 1) == 2, 'baseline did not turn A into B'

	mut bad_delta := base.clone()
	bad_delta[43]++ // low byte of deltaGlyphID +1 -> +2
	by_delta := font.new_gsub(bad_delta, none) or { panic('new_gsub refused delta edit') }
	assert by_delta.apply(lookups, 1) == 3, 'delta edit still drew gid 2'
	assert by_delta.apply(lookups, 3) == 3, 'delta edit leaked into uncovered C'

	mut no_cov := base.clone()
	no_cov[47] = 0 // low byte of coverage glyphCount 1 -> 0
	by_cov := font.new_gsub(no_cov, none) or { panic('new_gsub refused coverage edit') }
	assert by_cov.apply(lookups, 1) == 1, 'zero coverage still substituted A'

	f2 := feas_compile(feas_src_f2)
	base2 := f2.gsub or { panic('no baseline f2 GSUB') }
	control2 := font.new_gsub(base2, none) or { panic('new_gsub refused baseline f2') }
	l2 := control2.lookups_for_lang('DFLT', '', 'ccmp')
	assert control2.apply(l2, 1) == 2 && control2.apply(l2, 2) == 4, 'baseline f2 mapping moved'
	mut swapped := base2.clone()
	tmp := swapped[45]
	swapped[45] = swapped[47]
	swapped[47] = tmp // low bytes of substituteGlyphIDs[0] <-> [1]
	by_swap := font.new_gsub(swapped, none) or { panic('new_gsub refused swap edit') }
	assert by_swap.apply(l2, 1) == 4, 'swapped f2 still mapped A to B'
	assert by_swap.apply(l2, 2) == 2, 'swapped f2 did not move B'
	assert by_swap.apply(l2, 3) == 3, 'swap leaked into uncovered C'
}
