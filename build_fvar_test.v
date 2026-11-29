module harfara

import math
import os
import harfara.font
import harfara.shape

// Writer tests for the 14.4a fvar half: `font/build_tables.v` emits fvar from
// axis and instance specs, and the engine reads both halves back.
//
// Self-contained like `build_tables_test.v`: every helper below has a bfvar_
// prefix, so `v test build_fvar_test.v` compiles this file alone. The big-
// endian readers here deliberately duplicate the engine's arithmetic; the
// pins prove the bytes, not a helper shared with the writer.
//
// The FiraCode pins are measured from the committed corpus font with
// fontTools 4.66.1 (`f.getTableData('fvar')`): header `00 01 00 00 00 10 00
// 02 00 01 00 14 00 06 00 0a`, wght axis `wght 012c0000 012c0000 02bc0000
// 0000 0100`, six instances of size 10 with subfamily IDs 257..262 and
// PostScript IDs 264..269. The full 96-byte table is pinned by equality
// against the corpus table, not just by these excerpts.

// bfvar_be16 reads a big-endian u16 at off.
fn bfvar_be16(data []u8, off int) int {
	return int(data[off]) * 256 + int(data[off + 1])
}

// bfvar_be32 reads a big-endian u32 at off.
fn bfvar_be32(data []u8, off int) u32 {
	return (u32(data[off]) << 24) | (u32(data[off + 1]) << 16) | (u32(data[off + 2]) << 8) | u32(data[off + 3])
}

// bfvar_axis is a spec literal with the FiraCode flags and name ID.
fn bfvar_axis(tag string, minimum f64, def f64, maximum f64, name_id u16) font.VariableAxisSpec {
	return font.VariableAxisSpec{
		tag:     tag
		minimum: minimum
		deflt:   def
		maximum: maximum
		flags:   0
		name_id: name_id
	}
}

// bfvar_wght is the FiraCode axis: 300..700, default 300, name ID 256.
fn bfvar_wght() font.VariableAxisSpec {
	return bfvar_axis('wght', 300, 300, 700, 256)
}

// bfvar_coords are the six FiraCode instance weights, in axis order.
fn bfvar_coords() []f64 {
	return [f64(300), 400, 450, 500, 600, 700]
}

// bfvar_instances pairs subfamily IDs with PostScript IDs and one coordinate
// per weight (one axis in every case here).
fn bfvar_instances(ids []u16, ps_ids []u16, weights []f64) []font.InstanceSpec {
	mut out := []font.InstanceSpec{cap: ids.len}
	for i, id in ids {
		out << font.InstanceSpec{
			subfamily_name_id:  id
			flags:              0
			coords:             [f64(weights[i])]
			postscript_name_id: ps_ids[i]
		}
	}
	return out
}

// bfvar_corpus_instances is the FiraCode set: IDs 257..262, PS IDs 264..269.
fn bfvar_corpus_instances() []font.InstanceSpec {
	mut ids := []u16{}
	mut ps := []u16{}
	for i in 0 .. 6 {
		ids << u16(257 + i)
		ps << u16(264 + i)
	}
	return bfvar_instances(ids, ps, bfvar_coords())
}

// bfvar_corpus_fvar returns the committed FiraCode fvar table, the second
// source for the byte pins.
fn bfvar_corpus_fvar() []u8 {
	raw := os.read_bytes(os.join_path('testdata', 'fonts', 'FiraCode-Variable.ttf')) or {
		panic('FiraCode-Variable.ttf is not readable: ${err}')
	}
	sfnt := font.parse_sfnt(raw) or { panic('FiraCode would not parse: ${err}') }
	return sfnt.table_data(font.tag_fvar)
}

// bfvar_name_extras names both the FiraCode instance IDs and the ID used by
// the break-fix below, so swapping an instance's name ID changes the name the
// engine resolves without changing any other table.
fn bfvar_name_extras() []font.NameEntry {
	labels := ['Light', 'Regular', 'Retina', 'Medium', 'SemiBold', 'Bold']
	mut out := []font.NameEntry{cap: labels.len}
	for i, label in labels {
		out << font.NameEntry{ id: u16(257 + i), value: label }
	}
	return out
}

// bfvar_assemble builds a minimal loadable font carrying fvar and a name
// table with explicit instance-name records.
fn bfvar_assemble(fvar []u8, name []u8) []u8 {
	head := font.build_head(1000, [0, 0, 1000, 1000]!, false) or { panic('head: ${err.msg()}') }
	maxp := font.build_maxp(1) or { panic('maxp: ${err.msg()}') }
	hhea := font.build_hhea(800, -200, 0, 1) or { panic('hhea: ${err.msg()}') }
	hmtx := font.build_hmtx([u16(500)], [i16(0)], 1) or { panic('hmtx: ${err.msg()}') }
	glyf, loca := font.build_empty_glyf_loca(1, false) or { panic('glyf/loca: ${err.msg()}') }
	mut b := font.new_builder(font.sfnt_version_truetype)
	b.set('head', head) or { panic('set head: ${err.msg()}') }
	b.set('maxp', maxp) or { panic('set maxp: ${err.msg()}') }
	b.set('hhea', hhea) or { panic('set hhea: ${err.msg()}') }
	b.set('hmtx', hmtx) or { panic('set hmtx: ${err.msg()}') }
	b.set('glyf', glyf) or { panic('set glyf: ${err.msg()}') }
	b.set('loca', loca) or { panic('set loca: ${err.msg()}') }
	b.set('name', name) or { panic('set name: ${err.msg()}') }
	b.set('fvar', fvar) or { panic('set fvar: ${err.msg()}') }
	return b.build() or { panic('build: ${err.msg()}') }
}

// bfvar_font assembles a named-instance font from the corpus-shaped specs.
fn bfvar_font(fvar []u8) []u8 {
	name := font.build_name_with_extras('FiraCode', 'Regular', bfvar_name_extras()) or {
		panic('name: ${err.msg()}')
	}
	return bfvar_assemble(fvar, name)
}

fn test_bfvar_byte_pins() {
	fvar := font.build_fvar([bfvar_wght()], bfvar_corpus_instances()) or {
		panic('fvar writer refused the corpus specs: ${err.msg()}')
	}
	assert fvar.len == 96, 'fvar is ${fvar.len} bytes, want 16 + 20 + 6*10 = 96'

	assert bfvar_be16(fvar, 0) == 1, 'fvar majorVersion moved from +0'
	assert bfvar_be16(fvar, 2) == 0, 'fvar minorVersion moved from +2'
	assert bfvar_be16(fvar, 4) == 16, 'fvar axesArrayOffset moved from +4'
	assert bfvar_be16(fvar, 6) == 2, 'fvar reserved is not 2'
	assert bfvar_be16(fvar, 8) == 1, 'fvar axisCount moved from +8'
	assert bfvar_be16(fvar, 10) == 20, 'fvar axisSize must be exactly 20 for readers'
	assert bfvar_be16(fvar, 12) == 6, 'fvar instanceCount moved from +12'
	assert bfvar_be16(fvar, 14) == 10, 'fvar instanceSize must be 4 + 4*axisCount + 2'

	assert fvar[..16] == [u8(0), 1, 0, 0, 0, 16, 0, 2, 0, 1, 0, 20, 0, 6, 0, 10], 'fvar header bytes moved'
	assert fvar[16..36] == [
		u8(0x77),
		0x67,
		0x68,
		0x74, // wght
		0x01,
		0x2c,
		0,
		0, // minimum 300
		0x01,
		0x2c,
		0,
		0, // default 300
		0x02,
		0xbc,
		0,
		0, // maximum 700
		0,
		0, // flags
		0x01,
		0x00, // axisNameID 256
	], 'wght axis bytes moved from the measured FiraCode record'
	assert fvar[36..46] == [u8(1), 1, 0, 0, 1, 0x2c, 0, 0, 1, 8], 'Light instance record moved'

	// The second source: every byte agrees with the corpus table.
	assert fvar == bfvar_corpus_fvar(), 'written fvar is not byte-identical to FiraCode fvar'
}

fn test_bfvar_no_instances() {
	fvar := font.build_fvar([bfvar_wght()], []font.InstanceSpec{}) or {
		panic('fvar writer refused zero instances: ${err.msg()}')
	}
	assert fvar.len == 36, 'axis-only fvar is ${fvar.len} bytes, want 36'
	assert bfvar_be16(fvar, 12) == 0, 'axis-only fvar claims named instances'
	assert bfvar_be16(fvar, 14) == 8, 'axis-only instanceSize is not 4 + 4*axisCount'

	name := font.build_name_minimal('FiraCode', 'Regular') or { panic('name: ${err.msg()}') }
	loaded := shape.load_font_bytes(bfvar_assemble(fvar, name)) or {
		panic('axis-only font would not load: ${err.msg()}')
	}
	assert loaded.is_variable(), 'a font with an fvar table is not variable'
	assert loaded.variable_axes().len == 1, 'axis-only font lost its axis'
	assert loaded.variable_instances().len == 0, 'axis-only font invented named instances'
}

fn test_bfvar_engine_roundtrip() {
	fvar := font.build_fvar([bfvar_wght()], bfvar_corpus_instances()) or {
		panic('fvar: ${err.msg()}')
	}
	built := bfvar_font(fvar)

	// The face reader directly, then the two shaping-layer queries.
	face := font.new_face(built) or { panic('new_face: ${err.msg()}') }
	axes := face.read_variable_axes()
	assert axes.len == 1, 'Face read ${axes.len} axes, want 1'
	assert axes[0].tag == 'wght', 'Face read axis tag ${axes[0].tag}'
	assert axes[0].minimum == 300 && axes[0].deflt == 300 && axes[0].maximum == 700, 'Face read axis range ${axes[0].minimum}/${axes[0].deflt}/${axes[0].maximum}'

	loaded := shape.load_font_bytes(built) or { panic('load_font_bytes: ${err.msg()}') }
	assert loaded.is_variable(), 'built font is not variable'
	assert bfvar_be16(sfnt_table(built, font.tag_fvar), 10) == 20, 'built font lost axisSize 20'

	shapes := loaded.variable_axes()
	assert shapes.len == 1 && shapes[0].tag == 'wght', 'shape.Font lost the wght axis'
	insts := loaded.variable_instances()
	assert insts.len == 6, 'shape.Font read ${insts.len} instances, want 6'
	weights := [f64(300), 400, 450, 500, 600, 700]
	labels := ['Light', 'Regular', 'Retina', 'Medium', 'SemiBold', 'Bold']
	for i, inst in insts {
		assert inst.name_id == int(u16(257 + i)), 'instance ${i} has name ID ${inst.name_id}'
		assert inst.name == labels[i], 'instance ${i} resolved to "${inst.name}", want "${labels[i]}"'
		assert inst.coords.len == 1 && inst.coords[0] == weights[i], 'instance ${i} has coords ${inst.coords}'
	}
	assert loaded.variable_instance_names() == labels, 'instance name list does not follow fvar order'
}

// sfnt_table reads a table body from a built sfnt; the pin above checks the
// fvar bytes as they sit inside the assembled font, not just at the writer.
fn sfnt_table(data []u8, tag string) []u8 {
	sfnt := font.parse_sfnt(data) or { panic('built sfnt would not parse: ${err.msg()}') }
	return sfnt.table_data(tag)
}

fn test_bfvar_refusals() {
	if _ := font.build_fvar([]font.VariableAxisSpec{}, bfvar_corpus_instances()) {
		assert false, 'zero axes built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wgh', 300, 300, 700, 256)], []) {
		assert false, 'a three-byte axis tag built without error'
	}
	if _ := font.build_fvar([bfvar_axis('weight', 300, 300, 700, 256)], []) {
		assert false, 'a five-byte axis tag built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wg\th', 300, 300, 700, 256)], []) {
		assert false, 'a non-printable axis tag built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wght', 300, 300, 200, 256)], []) {
		assert false, 'min > max built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wght', 300, 200, 700, 256)], []) {
		assert false, 'default below minimum built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wght', 300, 300, 40000, 256)], []) {
		assert false, 'a value outside 16.16 Fixed built without error'
	}
	if _ := font.build_fvar([bfvar_axis('wght', math.nan(), 300, 700, 256)], []) {
		assert false, 'a NaN axis value built without error'
	}

	// One coordinate per axis, and inside that axis's range.
	if _ := font.build_fvar([bfvar_wght()], [font.InstanceSpec{
		subfamily_name_id:  257
		flags:              0
		coords:             []
		postscript_name_id: 0
	}]) {
		assert false, 'an instance with no coordinate built without error'
	}
	if _ := font.build_fvar([bfvar_wght()], [font.InstanceSpec{
		subfamily_name_id:  257
		flags:              0
		coords:             [f64(900)]
		postscript_name_id: 0
	}]) {
		assert false, 'an instance outside the axis range built without error'
	}

	// A bad axisSize cannot come from the writer (it is pinned at 20), so
	// mutate the emitted table and prove the readers refuse it.
	fvar := font.build_fvar([bfvar_wght()], bfvar_corpus_instances()) or { panic('fvar: ${err.msg()}') }
	mut bad_size := fvar.clone()
	bad_size[11] = 21
	bad_face := font.new_face(bfvar_assemble(bad_size, font.build_name_minimal('FiraCode', 'Regular') or {
		panic('name: ${err.msg()}')
	})) or { panic('new_face on bad axisSize: ${err.msg()}') }
	assert bad_face.read_variable_axes().len == 0, 'Face read axes from an fvar whose axisSize is 21'
	bad_loaded := shape.load_font_bytes(bfvar_assemble(bad_size, font.build_name_minimal('FiraCode', 'Regular') or {
		panic('name: ${err.msg()}')
	})) or { panic('load on bad axisSize: ${err.msg()}') }
	assert bad_loaded.is_variable(), 'a bad axisSize does not remove the fvar table'
	assert bad_loaded.variable_axes().len == 0, 'shape.Font read axes from a refused fvar'
	assert bad_loaded.variable_instances().len == 0, 'shape.Font read instances from a refused fvar'

	// Truncated instance records: the named-instance reader bounds against
	// the fvar table slice, so a header claiming nine records over six stops
	// at six instead of reading the following table's bytes.
	mut over_inst := fvar.clone()
	over_inst[13] = 9
	minimal_name := font.build_name_minimal('FiraCode', 'Regular') or { panic('name: ${err.msg()}') }
	over_loaded := shape.load_font_bytes(bfvar_assemble(over_inst, minimal_name)) or {
		panic('load on over-declared instances: ${err.msg()}')
	}
	assert over_loaded.variable_instances().len == 6, 'a missing instance record was read as an instance'

	// A table cut inside its only axis record is never emitted by the writer;
	// the instance reader finds no complete records in it. (The axis reader
	// bounds against the whole font, so it is not used for this pin.)
	truncated := fvar[..20]
	half_loaded := shape.load_font_bytes(bfvar_assemble(truncated, minimal_name)) or {
		panic('load on half-present axis: ${err.msg()}')
	}
	assert half_loaded.variable_instances().len == 0, 'a half-present fvar invented instances'
}

fn test_bfvar_break_fix() {
	// Break one axis default: the Fixed bytes and both readers move together.
	broken := font.build_fvar([bfvar_axis('wght', 300, 500, 700, 256)], bfvar_corpus_instances()) or {
		panic('fvar: ${err.msg()}')
	}
	original := font.build_fvar([bfvar_wght()], bfvar_corpus_instances()) or { panic('fvar: ${err.msg()}') }
	assert bfvar_be32(original, 24) == 0x012c0000, 'original default is not 300 as Fixed'
	assert bfvar_be32(broken, 24) == 0x01f40000, 'changed default is not 500 as Fixed'
	assert broken != original, 'changing the default did not change the table'
	assert broken != bfvar_corpus_fvar(), 'changed default still matches the corpus table'

	face := font.new_face(bfvar_font(broken)) or { panic('new_face: ${err.msg()}') }
	axes := face.read_variable_axes()
	assert axes.len == 1 && axes[0].deflt == 500, 'Face did not read the changed default'
	loaded := shape.load_font_bytes(bfvar_font(broken)) or { panic('load: ${err.msg()}') }
	assert loaded.variable_axes()[0].deflt == 500, 'shape.Font did not read the changed default'

	// Break one instance name ID: the fvar record moves, and the resolved
	// name follows it through the name table (which names both IDs).
	regular := font.build_fvar([bfvar_wght()], bfvar_instances([u16(258)], [u16(264)], [f64(400)])) or {
		panic('fvar: ${err.msg()}')
	}
	light := font.build_fvar([bfvar_wght()], bfvar_instances([u16(257)], [u16(264)], [f64(400)])) or {
		panic('fvar: ${err.msg()}')
	}
	assert bfvar_be16(regular, 36) == 258 && bfvar_be16(light, 36) == 257, 'instance name ID did not move'
	assert bfvar_be32(regular, 40) == bfvar_be32(light, 40), 'the coordinate moved with the name ID'

	regular_font := shape.load_font_bytes(bfvar_font(regular)) or { panic('load: ${err.msg()}') }
	light_font := shape.load_font_bytes(bfvar_font(light)) or { panic('load: ${err.msg()}') }
	assert regular_font.variable_instances()[0].name == 'Regular', 'ID 258 did not resolve to Regular'
	assert light_font.variable_instances()[0].name == 'Light', 'ID 257 did not resolve to Light'
}
