module harfara

// Slice 14.10: one-shot source-to-font authoring gate.
//
// Self-contained like fea_integration_test.v: every helper has an au_ prefix,
// so `v test authoring_test.v` compiles this file alone. The tool itself is a
// module main program under tools/, which a test module cannot import, so the
// tests build it once into TMPDIR and drive its real CLI. That is deliberate:
// the pins are about the bytes the tool writes, not about a copy of its logic.
//
// The committed testdata/ufo-basic* sources are the input. The tool must emit
// a font that loads through shape.load_font_bytes, maps the source glyphs,
// names itself from the UFO, sums to 0xB1B0AFBA, and dumps/loads
// byte-symmetrically. A second FEA fixture proves the GPOS half; a moved
// outline point proves the bytes really come from the source rather than from
// a canned font. Refusal cases name the construct they refuse.

import os
import harfara.font
import harfara.shape
import harfara.sources

const au_designspace = 'testdata/ufo-basic.designspace'
const au_sub_fea = 'testdata/authoring-sub.fea'
const au_pos_fea = 'testdata/authoring-pos.fea'
const au_none_fea = 'testdata/authoring-none.fea'
const au_mixed_fea = 'testdata/authoring-mixed.fea'

struct AuRun {
	code   int
	output string
	bytes  []u8
}

fn au_temp_root() string {
	for key in ['TMPDIR', 'TEMP', 'TMP'] {
		value := os.getenv(key)
		if value != '' {
			return value
		}
	}
	return '.'
}

fn au_temp_dir(name string) string {
	dir := os.join_path(au_temp_root(), 'harfara-authoring-${name}')
	os.rmdir_all(dir) or {}
	os.mkdir_all(dir) or { panic('authoring temp dir: ${err}') }
	return dir
}

// au_compiler follows the repository convention: VEXE, the compiler beside
// the home directory, then `v` from PATH (which is where CI installs it).
fn au_compiler() string {
	v := os.getenv('VEXE')
	if v != '' {
		return v
	}
	home := os.home_dir()
	for candidate in [os.join_path(home, 'v', 'v.exe'), os.join_path(home, 'v', 'v')] {
		if os.exists(candidate) {
			return candidate
		}
	}
	return 'v'
}

// au_tool caches the built CLI in this process's environment: V test files
// cannot declare a mutable global without a compiler flag, and recompiling
// the tool for every case would make the gate needlessly slow.
fn au_tool() string {
	cached := os.getenv('HARFARA_AUTHORING_TOOL')
	if cached != '' && os.exists(cached) {
		return cached
	}
	dir := au_temp_dir('tool')
	ext := if os.user_os() == 'windows' { '.exe' } else { '' }
	exe := os.join_path(dir, 'buildfont${ext}')
	r := os.exec_opt([au_compiler(), 'build', '-o', exe, 'tools/buildfont.v']) or {
		panic('cannot build the authoring tool: ${err}')
	}
	if r.exit_code != 0 {
		panic('cannot build the authoring tool (${r.exit_code}): ${r.output}')
	}
	os.setenv('HARFARA_AUTHORING_TOOL', exe, true)
	return exe
}

fn au_run(designspace string, fea string) AuRun {
	dir := au_temp_dir('run')
	out := os.join_path(dir, 'out.ttf')
	r := os.exec_opt([au_tool(), designspace, fea, out]) or { return AuRun{-1, err.msg(), []u8{}} }
	if r.exit_code != 0 {
		return AuRun{r.exit_code, r.output, []u8{}}
	}
	data := os.read_bytes(out) or { panic('tool wrote no font: ${err}') }
	return AuRun{0, r.output, data}
}

fn au_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		i += 4
	}
	return sum & 0xffffffff
}

fn au_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

// au_name reads the Windows Unicode family/style record the way an inspection
// caller does. Face has no name accessor, so the name table is the pin.
fn au_name(table []u8, want int) string {
	if table.len < 6 {
		return ''
	}
	count := au_be16(table, 2)
	storage := au_be16(table, 4)
	for i in 0 .. count {
		at := 6 + i * 12
		if at + 12 > table.len {
			break
		}
		platform := au_be16(table, at)
		encoding := au_be16(table, at + 2)
		id := au_be16(table, at + 6)
		if id != want || platform != 3 || encoding != 1 {
			continue
		}
		length := au_be16(table, at + 8)
		off := au_be16(table, at + 10)
		mut out := []u8{}
		mut p := storage + off
		end := p + length
		for p + 1 < end && p + 1 < table.len {
			out << u8(au_be16(table, p) & 0xff)
			p += 2
		}
		return out.bytestr()
	}
	return ''
}

fn au_assert_checksum(data []u8, label string) {
	sum := au_sum(data)
	assert sum == u64(0xB1B0AFBA), '${label}: whole-file checksum 0x${sum:x}, want 0xB1B0AFBA'
}

fn au_assert_table_tags(data []u8, want []string) {
	sfnt := font.parse_sfnt(data) or { panic('built font would not parse: ${err}') }
	mut got := []string{}
	for tag in sfnt.tables.keys() {
		got << tag
	}
	got.sort()
	assert got == want, 'built table tags ${got}, want ${want}'
}

fn test_au_gsub_build() {
	r := au_run(au_designspace, au_sub_fea)
	assert r.code == 0, 'tool refused the committed sources: ${r.output}'
	built := r.bytes
	au_assert_checksum(built, 'GSUB build')
	au_assert_table_tags(built, ['GSUB', 'cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp',
		'name'])
	assert r.output.contains('GSUB=true') && r.output.contains('GPOS=false'), 'tool printed the wrong feature summary: ${r.output}'

	sfnt := font.parse_sfnt(built) or { panic(err) }
	assert au_name(sfnt.table_data('name'), 1) == 'Harf Test', 'name table did not report the UFO family'
	assert au_name(sfnt.table_data('name'), 2) == 'Regular', 'name table did not report the UFO style'

	f := shape.load_font_bytes(built) or { panic('built font would not load: ${err}') }
	assert f.num_glyphs() == 3, 'built font has ${f.num_glyphs()} glyphs, want .notdef/A/B'
	assert f.glyph_index(rune(0x41)) == 1, 'cmap lost A'
	assert f.glyph_index(rune(0x42)) == 2, 'cmap lost B'
	assert f.glyph_index(rune(0x58)) == 0, 'unmapped X did not reach .notdef'
	assert f.face.glyph_advance_units(1) == 600, 'A advance is not the UFO advance'
	assert f.face.glyph_advance_units(2) == 500, 'B advance is not the UFO advance'

	outline := f.face.glyph_outline(1) or { panic('A outline would not read: ${err}') }
	assert [outline.n_contours(), outline.n_points()] == [1, 3], 'A outline shape moved'
	assert outline.xs == [50, 300, 550], 'A outline x coordinates moved: ${outline.xs}'
	assert outline.ys == [0, 700, 0], 'A outline y coordinates moved: ${outline.ys}'
	assert outline.on_curve == [true, true, true], 'UFO line points did not stay on-curve'
	notdef := f.face.glyph_outline(0) or { panic('.notdef outline would not read: ${err}') }
	assert notdef.n_points() == 0, 'synthesized .notdef is not empty'

	text := font.textfont_dump(built) or { panic('built font would not dump: ${err}') }
	rebuilt := font.textfont_load(text) or { panic('dump would not load: ${err}') }
	assert rebuilt == built, 'textfont dump/load is not byte-symmetric'
	au_assert_checksum(rebuilt, 'rebuilt font')

	gs := font.new_gsub(sfnt.table_data('GSUB'), none) or { panic('compiled GSUB would not parse') }
	assert gs.lookups.len == 1, 'GSUB has ${gs.lookups.len} lookups, want 1'
	items := [font.Ligatable{ gid: 1, cluster: 0, source: 0 }]
	assert gs.substitute([u16(0)], items)[0].gid == 2, 'the FEA sub rule did not reach the built font'
}

fn test_au_gpos_build() {
	r := au_run(au_designspace, au_pos_fea)
	assert r.code == 0, 'tool refused the GPOS fixture: ${r.output}'
	au_assert_checksum(r.bytes, 'GPOS build')
	au_assert_table_tags(r.bytes, ['GPOS', 'cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp',
		'name'])
	assert r.output.contains('GSUB=false') && r.output.contains('GPOS=true'), 'tool printed the wrong feature summary: ${r.output}'

	f := shape.load_font_bytes(r.bytes) or { panic('GPOS font would not load: ${err}') }
	if offset := f.kern_offset(1, 2, 'DFLT', '') {
		assert offset.x == -40, 'the FEA pair rule moved: ${offset.x}'
	} else {
		assert false, 'the built font did not resolve the A/B kern'
	}
	text := font.textfont_dump(r.bytes) or { panic(err) }
	gpos_rebuilt := font.textfont_load(text) or { panic(err) }
	assert gpos_rebuilt == r.bytes, 'GPOS font is not textfont-symmetric'
}

fn test_au_no_rules_means_no_layout_tables() {
	r := au_run(au_designspace, au_none_fea)
	assert r.code == 0, 'tool refused a feature-only FEA: ${r.output}'
	au_assert_table_tags(r.bytes, ['cmap', 'glyf', 'head', 'hhea', 'hmtx', 'loca', 'maxp', 'name'])
	au_assert_checksum(r.bytes, 'no-rules build')
}

// au_make_case writes a tiny UFO and designspace with one axis and one
// source. It exists to vary one unsupported construct at a time.
fn au_make_case(name string, glyph_name string, x f64, point_type string, extra_layer bool, ds_x f64, source_filename string) string {
	root := au_temp_dir('case-${name}')
	mut glyph := sources.UfoGlyph{
		name:     glyph_name
		width:    500
		contours: [sources.UfoContour{
			points: [sources.UfoPoint{ x: x, y: 0, point_type: point_type }]
		}]
	}
	mut source_font := sources.UfoFont{
		info: sources.UfoFontInfo{
			units_per_em: 1000
			ascender:     800
			descender:    -200
			family_name:  'Harf Test'
			style_name:   'Regular'
		}
	}
	source_font.layers << sources.UfoLayer{ name: 'public.default', dir: 'glyphs', glyphs: [glyph] }
	if extra_layer {
		source_font.layers << sources.UfoLayer{ name: 'public.background', dir: 'background', glyphs: []sources.UfoGlyph{} }
	}
	sources.ufo_write(source_font, os.join_path(root, 'case.ufo')) or { panic(err) }

	mut ds := sources.Designspace{ format: '5.0' }
	ds.axes << sources.DsAxis{ name: 'Weight', tag: 'wght', minimum: 100, maximum: 900, default: 400 }
	ds.sources << sources.DsSource{
		filename: source_filename
		name:     'Regular'
		location: sources.DsLocation{ dimensions: [sources.DsDimension{ name: 'Weight', xvalue: ds_x }] }
	}
	ds_path := os.join_path(root, 'case.designspace')
	sources.designspace_write_file(ds, ds_path) or { panic(err) }
	return ds_path
}

fn au_assert_refusal(designspace string, fea string, reason string) {
	r := au_run(designspace, fea)
	assert r.code != 0, 'the tool accepted a construct it must refuse (${reason})'
	assert r.output.contains(reason), 'refusal for ${reason} said: ${r.output}'
}

fn test_au_unsupported_sources_are_refused() {
	au_assert_refusal(au_make_case('glyphname', 'A.alt', 50, 'line', false, 400, 'case.ufo'), '-',
		'has no codepoint')
	au_assert_refusal(au_make_case('fraction', 'A', 50.5, 'line', false, 400, 'case.ufo'), '-',
		'is fractional')
	au_assert_refusal(au_make_case('pointtype', 'A', 50, 'cubic', false, 400, 'case.ufo'), '-',
		'unsupported point type')
	au_assert_refusal(au_make_case('layers', 'A', 50, 'line', true, 400, 'case.ufo'), '-',
		'layers')
	au_assert_refusal(au_make_case('default', 'A', 50, 'line', false, 700, 'case.ufo'), '-',
		'sources at the axis defaults')
	au_assert_refusal(au_make_case('escape', 'A', 50, 'line', false, 400, 'C:/elsewhere/case.ufo'), '-',
		'not a relative path')
	au_assert_refusal(au_designspace, au_mixed_fea, 'mixes sub and pos rules')
}

// test_au_break_fix moves one source point and checks that the emitted font
// bytes move with it. This is the control that proves the tool reads the
// outlines instead of emitting a canned fixture font.
fn test_au_break_fix() {
	root := au_temp_dir('breakfix')
	original := au_run(au_designspace, au_sub_fea)
	assert original.code == 0, 'baseline build failed: ${original.output}'

	mut source_font := sources.ufo_read('testdata/ufo-basic.ufo') or { panic(err) }
	source_font.layers[0].glyphs[0].contours[0].points[1].x += 1
	moved_ufo := os.join_path(root, 'moved.ufo')
	sources.ufo_write(source_font, moved_ufo) or { panic(err) }

	mut ds := sources.Designspace{ format: '5.0' }
	ds.axes << sources.DsAxis{ name: 'Weight', tag: 'wght', minimum: 100, maximum: 900, default: 400 }
	ds.sources << sources.DsSource{
		filename: 'moved.ufo'
		name:     'Regular'
		location: sources.DsLocation{ dimensions: [sources.DsDimension{ name: 'Weight', xvalue: 400 }] }
	}
	ds_path := os.join_path(root, 'moved.designspace')
	sources.designspace_write_file(ds, ds_path) or { panic(err) }

	r := au_run(ds_path, au_sub_fea)
	assert r.code == 0, 'moved source did not build: ${r.output}'
	assert r.bytes != original.bytes, 'moving a source point did not change the output bytes'
	au_assert_checksum(r.bytes, 'moved build')

	f := shape.load_font_bytes(r.bytes) or { panic('moved font would not load: ${err}') }
	outline := f.face.glyph_outline(1) or { panic('moved outline would not read: ${err}') }
	assert outline.xs[1] == 301, 'the moved point did not reach the font: ${outline.xs}'
}
