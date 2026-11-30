module harfara

import os
import harfara.font
import harfara.shape
import harfara.subset

// Tests for the CID-keyed CFF path (subset/cid.v).
//
// No independent corpus carrier exists: every committed OTF in testdata/fonts
// is name-keyed. These tests generate a CID-keyed CFF at run time from the
// committed OFL Source Sans 3 with fontTools 4.66.1, into TMPDIR only, and
// never commit it. That makes the pins real fontTools decompilation of a real
// CID-keyed table built from real OFL glyph bytes, not agreement with a
// fixture written to match this implementation. It is still a synthetic
// carrier: nothing here claims corpus coverage.
//
// The carrier is generated twice, once with an FDSelect format-3 trie (what
// fontTools picks by default) and once with format 0, so both FDSelect readers
// and the format-0 rewrite are pinned. The rebuilt font is decompiled again
// by fontTools and its CIDs, charset, FDSelect and charstring programs are
// compared against the carrier CID by CID.

const cid_py_lines = [
	'import sys',
	'',
	'import fontTools',
	'from fontTools.ttLib import TTFont',
	'from fontTools.cffLib import FDArrayIndex, FDSelect, FontDict',
	'',
	'assert fontTools.version == "4.66.1", "want fontTools 4.66.1, got " + fontTools.version',
	'',
	'',
	'def fail(message):',
	'    print("CIDCHECK FAIL: " + str(message))',
	'    sys.exit(1)',
	'',
	'',
	'def topdict(path, label):',
	'    font = TTFont(path)',
	'    if "CFF " not in font:',
	'        fail(label + " has no CFF table")',
	'    return font, font["CFF "].cff.topDictIndex[0]',
	'',
	'',
	'def program(charstring):',
	'    # fontTools keeps the raw INDEX bytes until decompile() is called;',
	'    # reading .program directly would compare empty lists for every glyph.',
	'    charstring.decompile()',
	'    return [str(op) for op in charstring.program]',
	'',
	'',
	'def cid_of(name):',
	'    if name == ".notdef":',
	'        return 0',
	'    if not name.startswith("cid"):',
	'        fail("unexpected CID glyph name " + str(name))',
	'    return int(name[3:])',
	'',
	'',
	'if len(sys.argv) < 2:',
	'    fail("usage: gen|check ...")',
	'',
	'command = sys.argv[1]',
	'',
	'if command == "gen":',
	'    source, target, fmt = sys.argv[2], sys.argv[3], int(sys.argv[4])',
	'    font = TTFont(source)',
	'    cff = font["CFF "].cff',
	'    top = cff.topDictIndex[0]',
	'    count = len(top.charset)',
	'    old_order = list(top.charset)',
	'    new_names = [".notdef"] + ["cid%05d" % i for i in range(1, count)]',
	"    # A CID font's charset carries CIDs, so the glyph names become cidNNNNN.",
	'    # The charstring values stay as indices into the source INDEX.',
	'    top.CharStrings.charStrings = {',
	'        new: top.CharStrings.charStrings[old]',
	'        for old, new in zip(old_order, new_names)',
	'    }',
	'    top.charset = new_names',
	'    top.CIDCount = count',
	'    top.ROS = ("Adobe", "Identity", 0)',
	'    # One FD, carrying the source Private DICT. Top Private is removed: in a',
	'    # CID font the Private DICT belongs to the Font DICTs in the FDArray.',
	'    fd_array = FDArrayIndex()',
	'    font_dict = FontDict()',
	'    font_dict.Private = top.Private',
	'    fd_array.append(font_dict)',
	'    top.FDArray = fd_array',
	'    fd_select = FDSelect(format=fmt)',
	'    fd_select.gidArray = [0] * count',
	'    top.FDSelect = fd_select',
	'    top.rawDict.pop("Private", None)',
	'    if hasattr(top, "Private"):',
	'        del top.Private',
	'    font.save(target)',
	'',
	'    reread, rt = topdict(target, "generated carrier")',
	'    print("CIDGEN OK glyphs=%d ros=%s cid_count=%d fd_count=%d fmt=%d" % (',
	'        len(rt.charset), list(rt.ROS), int(rt.CIDCount), len(rt.FDArray),',
	'        rt.FDSelect.format,',
	'    ))',
	'',
	'elif command == "check":',
	'    target, carrier, keep_csv = sys.argv[2], sys.argv[3], sys.argv[4]',
	'    keep = [int(x) for x in keep_csv.split(",") if x.strip() != ""]',
	'    _, built = topdict(target, "rebuilt font")',
	'    _, source = topdict(carrier, "carrier")',
	'',
	'    if list(built.ROS) != list(source.ROS):',
	'        fail("ROS changed: %s vs %s" % (list(built.ROS), list(source.ROS)))',
	'    if len(built.FDArray) != len(source.FDArray):',
	'        fail("FDArray count %d, not %d" % (len(built.FDArray), len(source.FDArray)))',
	'    if int(built.CIDCount) != int(source.CIDCount):',
	'        fail("CIDCount %d, not %d" % (int(built.CIDCount), int(source.CIDCount)))',
	'    if len(built.CharStrings) != int(source.CIDCount):',
	'        fail("CharStrings has %d entries, not %d" % (len(built.CharStrings), int(source.CIDCount)))',
	'    if built.FDSelect.format != 0:',
	'        fail("FDSelect format %d, not rewritten format 0" % built.FDSelect.format)',
	'    if list(built.FDSelect.gidArray) != list(source.FDSelect.gidArray):',
	'        fail("FDSelect gidArray changed")',
	'',
	'    n_glyphs = len(source.charset)',
	'    if len(built.charset) != n_glyphs:',
	'        fail("charset has %d glyphs, not %d" % (len(built.charset), n_glyphs))',
	'    kept = set(keep)',
	'    for gid in range(n_glyphs):',
	'        old_name = source.charset[gid]',
	'        old_cid = cid_of(old_name)',
	'        new_name = built.charset[gid]',
	'        if cid_of(new_name) != old_cid:',
	'            fail("gid %d names CID %d, expected %d" % (gid, cid_of(new_name), old_cid))',
	'        if old_cid not in kept:',
	'            if program(built.CharStrings[new_name]) != ["endchar"]:',
	'                fail("gid %d\'s dropped CID %d did not become endchar" % (gid, old_cid))',
	'        elif program(source.CharStrings[old_name]) != program(built.CharStrings[new_name]):',
	'            fail("gid %d\'s kept CID %d charstring program changed" % (gid, old_cid))',
	'',
	'    print("CIDCHECK OK glyphs=%d cid_count=%d fd_count=%d fmt=%d" % (',
	'        n_glyphs, int(built.CIDCount), len(built.FDArray), built.FDSelect.format,',
	'    ))',
	'',
	'else:',
	'    fail("unknown command " + str(command))',
]

fn cid_tmp_dir() string {
	mut base := os.getenv('TMPDIR')
	if base == '' {
		base = os.temp_dir()
	}
	dir := os.join_path(base, 'harfara-cid-test')
	os.mkdir_all(dir) or { panic('cannot make CID test dir ${dir}: ${err}') }
	return dir
}

fn cid_script() string {
	path := os.join_path(cid_tmp_dir(), 'cid_pins.py')
	os.write_file(path, cid_py_lines.join('\n') + '\n') or { panic('cannot write ${path}: ${err}') }
	return path
}

fn cid_python() string {
	py := os.getenv('PYTHON')
	if py == '' {
		return 'python'
	}
	return py
}

// cid_exec runs the fontTools script. The array form reaches python without a
// command interpreter, so a path with spaces stays one argument.
fn cid_exec(args []string) (int, string) {
	mut cmd := [cid_python(), cid_script()]
	cmd << args
	// os.exec_opt reports a non-zero child exit as an error carrying the
	// child's output. The break-fix pin needs that as a value, not a panic.
	r := os.exec_opt(cmd) or { return -1, err.msg() }
	return r.exit_code, r.output
}

fn cid_ok(args []string) string {
	code, out := cid_exec(args)
	if code != 0 {
		panic('fontTools pin failed (${code}): ${out}')
	}
	return out
}

// cid_oracle_available checks the one external dependency this test needs
// once, before any test body. A missing oracle skips every test in the file
// with the reason printed and written to the skip log, the way the repo's
// corpus tests skip a missing font. A fontTools pin failure inside a test that
// got this far is still a failure.
fn cid_oracle_available() bool {
	r := os.exec_opt([cid_python(), '-c', 'import fontTools']) or { return false }
	if r.exit_code == 0 {
		return true
	}
	msg := 'SKIP cid_test.v: fontTools is not installed on this host (${cid_python()}): ${r.output}'
	println(msg)
	path := os.getenv('HARFARA_SKIP_LOG')
	if path != '' {
		mut f := os.open_append(path) or { return false }
		f.writeln(msg) or {}
		f.close()
	}
	return false
}

fn cid_source() ?string {
	mut dirs := []string{}
	for d in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts'] {
		if d != '' && d !in dirs {
			dirs << d
		}
	}
	for dir in dirs {
		p := os.join_path(dir, 'SourceSans3-Regular.otf')
		if os.exists(p) {
			return p
		}
	}
	return none
}

fn cid_skip() {
	println('SKIP SourceSans3-Regular.otf is in neither testdata/fonts nor HARFARA_TEST_FONTS')
}

// cid_carrier_path generates one CID carrier per FDSelect format, only when it
// is missing. The generated OFL-derived font stays in TMPDIR and is not part
// of the repository.
fn cid_carrier_path(fmt int) ?string {
	src := cid_source() or {
		cid_skip()
		return none
	}
	dir := cid_tmp_dir()
	out := os.join_path(dir, 'carrier-f${fmt}.otf')
	if !os.exists(out) {
		out_text := cid_ok(['gen', src, out, '${fmt}'])
		if !out_text.contains('CIDGEN OK') {
			panic('carrier generation did not confirm itself: ${out_text}')
		}
	}
	return out
}

fn cid_load(path string) &shape.Font {
	return shape.load_font_file(path) or { panic('${path} is not a readable font: ${err}') }
}

fn cid_bytes(path string) []u8 {
	return os.read_bytes(path) or { panic('${path} is not readable: ${err}') }
}

// cid_table slices one table out of a whole font file, using the engine's own
// directory rather than a second parse of the sfnt header.
fn cid_table(data []u8, tag string) []u8 {
	sfnt := font.parse_sfnt(data) or { panic('the sfnt does not parse: ${err}') }
	rec := sfnt.record(tag) or { panic('the font has no ${tag} table') }
	return data[rec.offset..imin_sfnt(rec.offset + rec.length, data.len)]
}

fn imin_sfnt(a int, b int) int {
	if a < b {
		return a
	}
	return b
}

// cid_file_sum is the whole-file checksum the builder promises: every big
// endian word summed, with head.checkSumAdjustment patched to make it land on
// 0xB1B0AFBA.
fn cid_file_sum(data []u8) u32 {
	assert data.len % 4 == 0, 'the assembled sfnt is not word aligned'
	mut sum := u32(0)
	for i := 0; i + 4 <= data.len; i += 4 {
		sum += (u32(data[i]) << 24) | (u32(data[i + 1]) << 16) | (u32(data[i + 2]) << 8) | u32(data[i + 3])
	}
	return sum
}

fn cid_keep_ids() []u16 {
	return [u16(0), 1, 2, 3, 28, 100, 500, 1000, 2477]
}

fn cid_keep_csv(keep []u16) string {
	mut out := ''
	for i, cid in keep {
		if i > 0 {
			out += ','
		}
		out += '${cid}'
	}
	return out
}

fn cid_keep_mask(keep []u16, n int) []bool {
	mut mask := []bool{len: n}
	for cid in keep {
		if int(cid) < n {
			mask[int(cid)] = true
		}
	}
	mask[0] = true
	return mask
}

fn cid_check_rebuilt(rebuilt []u8, carrier_path string, keep []u16, label string) {
	target := os.join_path(cid_tmp_dir(), 'rebuilt-${label}.otf')
	os.write_file(target, rebuilt.bytestr()) or { panic('cannot write ${target}: ${err}') }
	out := cid_ok(['check', target, carrier_path, cid_keep_csv(keep)])
	if !out.contains('CIDCHECK OK') {
		panic('decompile pin did not confirm itself: ${out}')
	}
}

fn cid_declare_carrier() bool {
	if cid_source() == none {
		cid_skip()
		return false
	}
	return true
}

// The generated carrier is a real CID-keyed CFF: ROS, FDArray, FDSelect and
// CIDs in the charset. These numbers come from fontTools 4.66.1 decompiling
// the generated table, not from this reader.
fn test_cid_carrier_parses_and_loads() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	path := cid_carrier_path(3) or { return }
	f := cid_load(path)
	assert f.is_cff_outlined(), 'the carrier must be an OTTO CFF face'
	assert f.outlines() == 'CFF '
	assert f.num_glyphs() == 2478, 'glyph count ${f.num_glyphs()}, not 2478'
	c := subset.parse_cid_cff(cid_table(f.data(), 'CFF '), f.num_glyphs()) or {
		panic('the generated CID table does not parse: ${err}')
	}
	assert c.cid_count == 2478, 'CIDCount ${c.cid_count}, not 2478'
	assert c.fd_count == 1, 'FDArray count ${c.fd_count}, not 1'
	assert c.fd_select_format == 3, 'FDSelect format ${c.fd_select_format}, not 3'
	assert c.registry_sid == 391 && c.ordering_sid == 392 && c.supplement == 0, 'ROS SIDs changed'
	for gid in [0, 1, 2, 28, 2477] {
		assert c.cid_by_gid[gid] == gid, 'GID ${gid} names CID ${c.cid_by_gid[gid]}'
		assert c.fd_by_gid[gid] == 0, 'GID ${gid} selects FD ${c.fd_by_gid[gid]}'
	}
	raw2 := c.charstring_raw(2) or { panic(err) }
	raw_last := c.charstring_raw(2477) or { panic(err) }
	assert raw2.len > 0, 'CID 2 has no charstring'
	assert raw_last.len > 0, 'the last CID has no charstring'
	if _ := c.charstring_raw(2478) {
		assert false, 'CID 2478 exists past CIDCount'
	} else {
		assert err.msg().contains('outside'), 'unexpected refusal: ${err.msg()}'
	}
	f0 := cid_load(cid_carrier_path(0) or { return })
	c0 := subset.parse_cid_cff(cid_table(f0.data(), 'CFF '), f0.num_glyphs()) or {
		panic('the format-0 carrier does not parse: ${err}')
	}
	assert c0.fd_select_format == 0, 'format-0 carrier reports ${c0.fd_select_format}'
	assert c0.fd_by_gid.len == f0.num_glyphs(), 'FDSelect format 0 did not cover every GID'
}

// The main pin: subset a chosen CID set through the V rebuild, load the
// result through shape.load_font_bytes, check the whole-file checksum, then
// decompile the rebuilt CFF with fontTools and compare it CID by CID with the
// carrier. A second run of the same seed must emit the same bytes.
fn test_cid_subset_decompiles_and_checksums() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	carrier_path := cid_carrier_path(3) or { return }
	f := cid_load(carrier_path)
	keep := cid_keep_ids()
	sub := subset.subset_cid_font(f, keep) or { panic('CID subset did not build: ${err}') }
	assert sub.cid_count == 2478, 'CIDCount ${sub.cid_count}, not 2478: CIDs are preserved'
	assert sub.fd_count == 1, 'FD count ${sub.fd_count}, not 1'
	assert sub.fd_select_format == 0, 'rebuilt FDSelect format ${sub.fd_select_format}, not 0'
	assert sub.glyph_keep[0] && sub.glyph_keep[2] && sub.glyph_keep[28], 'kept GIDs missing'
	assert !sub.glyph_keep[4], 'a dropped CID must drop its GIDs'
	assert sub.cid_map[2] == 2 && sub.cid_map[28] == 28, 'kept CIDs must keep their number'
	assert sub.cid_map[4] == -1, 'CID 4 must be dropped'
	reread := shape.load_font_bytes(sub.bytes) or { panic('rebuilt font does not load: ${err}') }
	assert reread.is_cff_outlined(), 'rebuilt font lost CFF outlines'
	assert reread.num_glyphs() == f.num_glyphs(), 'glyph count changed'
	assert reread.tables().len == f.tables().len, 'table set changed'
	assert cid_file_sum(sub.bytes) == u32(0xb1b0afba), 'whole-file checksum is wrong'
	again := subset.subset_cid_font(f, keep) or { panic(err) }
	assert again.bytes == sub.bytes, 'CID subset is not deterministic'
	// The rebuilt CFF also has to parse back through this reader before
	// fontTools sees it; this catches offsets that a loader would tolerate.
	v := subset.parse_cid_cff(cid_table(sub.bytes, 'CFF '), f.num_glyphs()) or {
		panic('the rebuilt CFF does not parse back: ${err}')
	}
	assert v.cid_count == 2478, 'rebuilt CIDCount ${v.cid_count}'
	assert v.cid_by_gid[2] == 2 && v.cid_by_gid[28] == 28, 'rebuilt charset mapping changed'
	assert v.cid_by_gid[4] == 4, 'a dropped CID keeps its number and draws endchar'
	cid_check_rebuilt(sub.bytes, carrier_path, keep, 'f3')
}

// Same pins against format 0: the reader accepts both FDSelect encodings and
// the rebuild always writes format 0.
fn test_cid_subset_format0_fdselect() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	carrier_path := cid_carrier_path(0) or { return }
	f := cid_load(carrier_path)
	keep := cid_keep_ids()
	sub := subset.subset_cid_font(f, keep) or { panic('format-0 CID subset did not build: ${err}') }
	assert sub.fd_select_format == 0
	assert cid_file_sum(sub.bytes) == u32(0xb1b0afba), 'format-0 whole-file checksum is wrong'
	cid_check_rebuilt(sub.bytes, carrier_path, keep, 'f0')
}

// Break-fix: dropping one kept CID from the mask must change what fontTools
// decompiles. The check against the original keep list has to fail, while the
// same check against the tampered list passes — a test that stayed green on
// the tampered bytes would prove nothing about the keep mask.
fn test_cid_break_fix() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	carrier_path := cid_carrier_path(3) or { return }
	f := cid_load(carrier_path)
	keep := cid_keep_ids()
	mut tampered := cid_keep_mask(keep, f.num_glyphs())
	tampered[2] = false
	bad := subset.subset_cid_with_keep(f, tampered) or { panic('tampered rebuild did not build: ${err}') }
	assert bad.cid_count == 2478, 'tampered CIDCount ${bad.cid_count}: CIDs are preserved'
	bad_path := os.join_path(cid_tmp_dir(), 'break-fix.otf')
	os.write_file(bad_path, bad.bytes.bytestr()) or { panic(err) }
	code, out := cid_exec(['check', bad_path, carrier_path, cid_keep_csv(keep)])
	assert code != 0, 'dropping CID 2 must fail the fontTools comparison: ${out}'
	assert out.contains('CIDCHECK FAIL'), 'the failure must name a reason: ${out}'
	mut tampered_ids := []u16{}
	for cid in keep {
		if cid != 2 {
			tampered_ids << cid
		}
	}
	good := cid_ok(['check', bad_path, carrier_path, cid_keep_csv(tampered_ids)])
	assert good.contains('CIDCHECK OK'), 'the tampered mask must still decompile: ${good}'
}

// Refusals, each with a reason: a name-keyed CFF has no ROS, FDSelect format 4
// is CFF2-only, and a format-3 trie whose sentinel is not nGlyphs is corrupt.
fn test_cid_refusals_name_and_fdselect() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	name_path := cid_source() or { return }
	name_data := cid_bytes(name_path)
	name_f := shape.load_font_bytes(name_data) or { panic('Source Sans 3 does not load: ${err}') }
	name_cff := cid_table(name_data, 'CFF ')
	if _ := subset.parse_cid_cff(name_cff, name_f.num_glyphs()) {
		assert false, 'a name-keyed CFF parsed as CID-keyed'
	} else {
		assert err.msg().contains('ROS'), 'unexpected refusal: ${err.msg()}'
	}
	if _ := subset.subset_cid_font(name_f, [u16(2)]) {
		assert false, 'a name-keyed face was subset through the CID path'
	} else {
		assert err.msg().contains('ROS'), 'unexpected refusal: ${err.msg()}'
	}
	carrier := cid_carrier_path(3) or { return }
	table := cid_table(cid_bytes(carrier), 'CFF ')
	c := subset.parse_cid_cff(table, 2478) or { panic(err) }
	mut fmt4 := table.clone()
	fmt4[c.fd_select_at] = u8(4)
	if _ := subset.parse_cid_cff(fmt4, 2478) {
		assert false, 'FDSelect format 4 parsed as CFF1'
	} else {
		assert err.msg().contains('format 4'), 'unexpected refusal: ${err.msg()}'
	}
	mut bad_sentinel := table.clone()
	n_ranges := int(table[c.fd_select_at + 1]) * 256 + int(table[c.fd_select_at + 2])
	sentinel_at := c.fd_select_at + 3 + n_ranges * 3
	bad_sentinel[sentinel_at] = u8(0)
	if _ := subset.parse_cid_cff(bad_sentinel, 2478) {
		assert false, 'an FDSelect with the wrong sentinel parsed'
	} else {
		assert err.msg().contains('sentinel'), 'unexpected refusal: ${err.msg()}'
	}
	carrier0 := cid_carrier_path(0) or { return }
	table0 := cid_table(cid_bytes(carrier0), 'CFF ')
	c0 := subset.parse_cid_cff(table0, 2478) or { panic(err) }
	mut bad_fmt := table0.clone()
	bad_fmt[c0.fd_select_at] = u8(9)
	if _ := subset.parse_cid_cff(bad_fmt, 2478) {
		assert false, 'FDSelect format 9 parsed'
	} else {
		assert err.msg().contains('format 9'), 'unexpected refusal: ${err.msg()}'
	}
}

// A directory union with a CID face: one input contributes the CID CFF and
// the other a subset of the remaining tables. The output is the same table
// set and loads as CID. Different CFF bytes are a conflict, not a winner, and
// a name-keyed CFF is refused with a reason.
fn test_cid_merge_directory_union() {
	if !cid_oracle_available() {
		return
	}
	if !cid_declare_carrier() {
		return
	}
	carrier_path := cid_carrier_path(3) or { return }
	data := cid_bytes(carrier_path)
	f := shape.load_font_bytes(data) or { panic(err) }
	sfnt := font.parse_sfnt(data) or { panic(err) }
	mut half := font.new_builder(sfnt.sfnt_version)
	for tag in ['head', 'maxp', 'name'] {
		rec := sfnt.record(tag) or { panic('no ${tag} table') }
		half.set(tag, data[rec.offset..rec.offset + rec.length]) or { panic(err) }
	}
	half_bytes := half.build() or { panic('half font did not build: ${err}') }
	merged := subset.merge_cid_fonts(data, half_bytes) or {
		panic('CID directory union did not build: ${err}')
	}
	merged_face := shape.load_font_bytes(merged) or { panic('merged font does not load: ${err}') }
	assert merged_face.num_glyphs() == f.num_glyphs(), 'merge changed numGlyphs'
	assert merged_face.tables().len == f.tables().len, 'merge changed the table set'
	assert merged_face.outlines() == 'CFF '
	assert cid_file_sum(merged) == u32(0xb1b0afba), 'merged whole-file checksum is wrong'
	again := subset.merge_cid_fonts(data, half_bytes) or { panic(err) }
	assert again == merged, 'CID merge is not deterministic'
	// Two CID faces with different CFF bodies cannot both be right.
	sub := subset.subset_cid_font(f, cid_keep_ids()) or { panic(err) }
	if _ := subset.merge_cid_fonts(data, sub.bytes) {
		assert false, 'two different CID CFF tables merged'
	} else {
		assert err.msg().contains('conflicting table CFF'), 'unexpected refusal: ${err.msg()}'
	}
	name_data := cid_bytes(cid_source() or { return })
	if _ := subset.merge_cid_fonts(name_data, name_data) {
		assert false, 'a name-keyed pair merged through the CID path'
	} else {
		assert err.msg().contains('not CID-keyed'), 'unexpected refusal: ${err.msg()}'
	}
}
