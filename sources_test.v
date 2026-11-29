module harfara

// Slice 14.9: UFO v3 and designspace v5 source I/O.
//
// Self-contained: every helper has an ss_ prefix so `v test sources_test.v`
// compiles this file alone. The fixtures under testdata/ufo-* are committed
// in the canonical form the writers emit, so read/write byte equality is the
// main pin rather than a hand-waved "same structure" check.

import harfara.sources
import os

const ss_ufo = 'testdata/ufo-basic.ufo'
const ss_designspace_path = 'testdata/ufo-basic.designspace'

fn ss_read(path string) string {
	return os.read_file(path) or { panic('cannot read ${path}: ${err}') }
}

fn ss_same_file(a string, b string) bool {
	x := os.read_file(a) or { return false }
	y := os.read_file(b) or { return false }
	return x == y
}

fn ss_temp_root() string {
	for key in ['TMPDIR', 'TEMP', 'TMP'] {
		value := os.getenv(key)
		if value != '' {
			return value
		}
	}
	return '.'
}

fn ss_temp_dir(name string) string {
	dir := os.join_path(ss_temp_root(), 'harfara-sources-14.9-${name}')
	os.rmdir_all(dir) or {}
	os.mkdir_all(dir) or { panic(err) }
	return dir
}

fn test_ss_fontinfo_roundtrip() {
	path := os.join_path(ss_ufo, 'fontinfo.plist')
	original := ss_read(path)
	info := sources.ufo_read_fontinfo(original) or { panic(err) }
	assert info.units_per_em == 1000, 'unitsPerEm: ${info.units_per_em}'
	assert info.ascender == 800, 'ascender: ${info.ascender}'
	assert info.descender == -200, 'descender: ${info.descender}'
	assert info.family_name == 'Harf Test', 'familyName: ${info.family_name}'
	assert info.style_name == 'Regular', 'styleName: ${info.style_name}'
	assert sources.ufo_write_fontinfo(info) == original, 'fontinfo.plist did not round-trip byte-for-byte'
}

fn test_ss_glif_outline_roundtrip() {
	path_a := os.join_path(ss_ufo, 'glyphs', 'A.glif')
	path_b := os.join_path(ss_ufo, 'glyphs', 'B.glif')
	a_text := ss_read(path_a)
	b_text := ss_read(path_b)

	a := sources.ufo_read_glif(a_text) or { panic(err) }
	assert a.name == 'A' && a.width == 600, 'glyph A metadata: ${a.name} ${a.width}'
	assert a.contours.len == 1, 'glyph A contour count: ${a.contours.len}'
	assert a.contours[0].points.len == 3, 'glyph A point count: ${a.contours[0].points.len}'
	assert a.contours[0].points[1].point_type == 'line', 'point type was not read'
	assert a.contours[0].points[1].name == 'apex', 'point name was not read'
	assert sources.ufo_write_glif(a) == a_text, 'A.glif did not round-trip byte-for-byte'

	b := sources.ufo_read_glif(b_text) or { panic(err) }
	assert b.width == 500, 'glyph B width: ${b.width}'
	assert b.contours[0].points[0].identifier == 'id1', 'point identifier was not read'
	assert b.contours[0].points[0].mass == 2, 'point mass was not read'
	assert sources.ufo_write_glif(b) == b_text, 'B.glif did not round-trip byte-for-byte'
}

fn test_ss_ufo_directory_roundtrip() {
	dir := ss_temp_dir('ufo')
	defer {
		os.rmdir_all(dir) or {}
	}
	font := sources.ufo_read(ss_ufo) or { panic(err) }
	assert font.info.units_per_em == 1000, 'directory fontinfo was not read'
	assert font.layers.len == 1, 'layer count: ${font.layers.len}'
	assert font.layers[0].name == 'public.default', 'layer name: ${font.layers[0].name}'
	assert font.layers[0].dir == 'glyphs', 'layer dir: ${font.layers[0].dir}'
	assert font.layers[0].glyphs.len == 2, 'glyph count: ${font.layers[0].glyphs.len}'

	sources.ufo_write(font, dir) or { panic(err) }
	for rel in ['metainfo.plist', 'fontinfo.plist', 'layercontents.plist'] {
		assert ss_same_file(os.join_path(ss_ufo, rel), os.join_path(dir, rel)), '${rel} differs after write'
	}
	for rel in ['contents.plist', 'A.glif', 'B.glif'] {
		assert ss_same_file(os.join_path(ss_ufo, 'glyphs', rel), os.join_path(dir, 'glyphs', rel)), 'glyphs/${rel} differs after write'
	}

	// A second read/write must not drift: the writer is a fixed point.
	again := sources.ufo_read(dir) or { panic(err) }
	out2 := ss_temp_dir('ufo2')
	defer {
		os.rmdir_all(out2) or {}
	}
	sources.ufo_write(again, out2) or { panic(err) }
	assert ss_same_file(os.join_path(dir, 'glyphs', 'A.glif'), os.join_path(out2, 'glyphs', 'A.glif')), 'second write drifted'
	assert ss_same_file(os.join_path(dir, 'fontinfo.plist'), os.join_path(out2, 'fontinfo.plist')), 'second fontinfo write drifted'
}

fn test_ss_designspace_roundtrip() {
	original := ss_read(ss_designspace_path)
	ds := sources.designspace_read(original) or { panic(err) }
	assert ds.format == '5.0', 'format: ${ds.format}'
	assert ds.axes.len == 2, 'axis count: ${ds.axes.len}'
	assert ds.axes[0].name == 'Weight' && ds.axes[0].tag == 'wght', 'first axis: ${ds.axes[0].name}'
	assert ds.axes[0].minimum == 100 && ds.axes[0].maximum == 900 && ds.axes[0].default == 400, 'axis range'
	assert ds.axes[0].maps.len == 2 && ds.axes[0].maps[1].input == 900 && ds.axes[0].maps[1].output == 1, 'axis map'
	assert ds.sources.len == 1, 'source count: ${ds.sources.len}'
	assert ds.sources[0].location.dimensions.len == 2, 'source dimension count'
	assert ds.instances.len == 2, 'instance count: ${ds.instances.len}'
	assert ds.instances[0].name == 'Bold' && ds.instances[0].family_name == 'Harf Test', 'first instance'
	assert ds.instances[1].location.dimensions[0].name == 'Weight', 'instance dimension name'
	assert ds.instances[1].location.dimensions[0].xvalue == 400, 'instance dimension value'
	assert sources.designspace_write(ds) == original, 'designspace did not round-trip byte-for-byte'
}

fn test_ss_designspace_file_roundtrip() {
	dir := ss_temp_dir('ds')
	defer {
		os.rmdir_all(dir) or {}
	}
	out := os.join_path(dir, 'copy.designspace')
	ds := sources.designspace_read_file(ss_designspace_path) or { panic(err) }
	sources.designspace_write_file(ds, out) or { panic(err) }
	assert ss_same_file(ss_designspace_path, out), 'designspace file write differs'
}

fn ss_glif(body string) string {
	return '<?xml version="1.0" encoding="UTF-8"?>\n<glyph name="A" format="2">' + body + '</glyph>\n'
}

fn test_ss_fail_closed() {
	if _ := sources.ufo_read_glif(ss_glif('<outline><component base="B"/></outline>')) {
		assert false, 'a glyph with a component parsed'
	} else {
		assert err.msg().contains('components are not supported'), 'refusal reason: ${err}'
	}
	if _ := sources.ufo_read_glif(ss_glif('<advance width="600"/><lib><dict/></lib>')) {
		assert false, 'a glyph with a lib element parsed'
	} else {
		assert err.msg().contains('unsupported glyph element'), 'refusal reason: ${err}'
	}
	if _ := sources.ufo_read_glif('<glyph name="A" format="3"/>') {
		assert false, 'GLIF format 3 parsed'
	} else {
		assert err.msg().contains('format'), 'refusal reason: ${err}'
	}
	if _ := sources.designspace_read('<designspace format="5.0"><rules/></designspace>') {
		assert false, 'a designspace with rules parsed'
	} else {
		assert err.msg().contains('rules'), 'refusal reason: ${err}'
	}
	if _ := sources.designspace_read('<designspace format="4.0"/>') {
		assert false, 'designspace format 4 parsed'
	} else {
		assert err.msg().contains('format'), 'refusal reason: ${err}'
	}
	vertical := '<designspace format="5.0"><sources><source filename="x.ufo" name="x"><location><dimension name="wght" xvalue="400" yvalue="1"/></location></source></sources></designspace>'
	if _ := sources.designspace_read(vertical) {
		assert false, 'a yvalue dimension parsed'
	} else {
		assert err.msg().contains('yvalue'), 'refusal reason: ${err}'
	}
}

fn test_ss_sorted_output() {
	// Reverse the in-memory collections; canonical output must still equal
	// the committed fixture, so ordering is a writer property, not an input
	// accident.
	font := sources.ufo_read(ss_ufo) or { panic(err) }
	mut reversed_font := font
	mut glyphs := []sources.UfoGlyph{}
	n := font.layers[0].glyphs.len
	for i in 0 .. n {
		glyphs << font.layers[0].glyphs[n - 1 - i]
	}
	reversed_font.layers[0].glyphs = glyphs
	out := ss_temp_dir('sorted-ufo')
	defer {
		os.rmdir_all(out) or {}
	}
	sources.ufo_write(reversed_font, out) or { panic(err) }
	for rel in ['contents.plist', 'A.glif', 'B.glif'] {
		assert ss_same_file(os.join_path(ss_ufo, 'glyphs', rel), os.join_path(out, 'glyphs', rel)), 'glyph order leaked into ${rel}'
	}

	ds := sources.designspace_read(ss_read(ss_designspace_path)) or { panic(err) }
	mut reversed_ds := ds
	mut axes := []sources.DsAxis{}
	for i in 0 .. ds.axes.len {
		axes << ds.axes[ds.axes.len - 1 - i]
	}
	mut instances := []sources.DsInstance{}
	for i in 0 .. ds.instances.len {
		instances << ds.instances[ds.instances.len - 1 - i]
	}
	reversed_ds.axes = axes
	reversed_ds.instances = instances
	assert sources.designspace_write(reversed_ds) == ss_read(ss_designspace_path), 'axis/instance order leaked into output'
}

// test_ss_break_fix is the control: each edited field must move the emitted
// bytes. If the reader dropped a field or the writer ignored it, one of these
// comparisons would stay equal and the test would fail.
fn test_ss_break_fix() {
	glif_path := os.join_path(ss_ufo, 'glyphs', 'A.glif')
	baseline_glif := ss_read(glif_path)
	glyph := sources.ufo_read_glif(baseline_glif) or { panic(err) }
	assert sources.ufo_write_glif(glyph) == baseline_glif, 'the baseline itself moved'

	mut width_broken := glyph
	width_broken.width = 601
	assert sources.ufo_write_glif(width_broken) != baseline_glif, 'advance width is not load-bearing'

	mut point_broken := glyph
	point_broken.contours[0].points[0].x = 51
	assert sources.ufo_write_glif(point_broken) != baseline_glif, 'point x is not load-bearing'

	mut name_broken := glyph
	name_broken.contours[0].points[1].name = 'other'
	assert sources.ufo_write_glif(name_broken) != baseline_glif, 'point name is not load-bearing'

	ds_path := ss_designspace_path
	baseline_ds := ss_read(ds_path)
	ds := sources.designspace_read(baseline_ds) or { panic(err) }
	assert sources.designspace_write(ds) == baseline_ds, 'the designspace baseline itself moved'

	mut dim_broken := ds
	dim_broken.instances[1].location.dimensions[0].xvalue = 701
	assert sources.designspace_write(dim_broken) != baseline_ds, 'dimension value is not load-bearing'

	mut axis_broken := ds
	axis_broken.axes[0].tag = 'XXXX'
	assert sources.designspace_write(axis_broken) != baseline_ds, 'axis tag is not load-bearing'
}
