module validate

import harfara.font

// The checks themselves. Every one answers exactly the claim in its message:
// a pass on `cmap.formats` means every encoding record pointed at a known
// subtable format, not that the subtable's mappings are correct; a pass on
// `name.family_style` means two non-empty name records were found, not that
// their text decodes in every platform encoding.

const otto_version = u32(0x4F54544F)
const true_version = u32(0x74727565)

const core_tables = ['head', 'hhea', 'hmtx', 'maxp', 'cmap']

// Known sfnt cmap subtable formats. Format 2 is in this list even though this
// engine does not read it: a format this library ignores is not a malformed
// font, and this module does not report engine gaps.
const known_cmap_formats = [0, 2, 4, 6, 8, 10, 12, 13, 14]

fn check_container(ctx &Context) Result {
	if ctx.error != '' {
		return finding(code_container, severity_fail, ctx.error)
	}
	return finding(code_container, severity_pass, 'sfnt directory parsed: ${ctx.num_tables} table(s)${ctx.unwrapped}')
}

fn check_required_tables(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_required_tables, ctx)
	}
	mut missing := []string{}
	for tag in core_tables {
		if !ctx.sfnt.has(tag) {
			missing << tag
		}
	}
	has_glyf_pair := ctx.sfnt.has(font.tag_glyf) && ctx.sfnt.has(font.tag_loca)
	has_cff := ctx.sfnt.has(font.tag_cff) || ctx.sfnt.has(font.tag_cff2)
	if !has_glyf_pair && !has_cff {
		missing << 'glyf+loca or CFF /CFF2'
	}
	if missing.len > 0 {
		absent := missing.join(', ')
		return finding(code_required_tables, severity_fail, 'missing required table(s): ${absent}')
	}
	return finding(code_required_tables, severity_pass, 'head, hhea, hmtx, maxp, cmap and one outline table family are present')
}

fn check_outline_version(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_outline_version, ctx)
	}
	r := font.new_reader(ctx.data)
	version := r.u32_at(ctx.sfnt.base)
	has_glyf_pair := ctx.sfnt.has(font.tag_glyf) && ctx.sfnt.has(font.tag_loca)
	has_cff := ctx.sfnt.has(font.tag_cff) || ctx.sfnt.has(font.tag_cff2)
	if version == otto_version {
		if !has_cff {
			return finding(code_outline_version, severity_fail, 'OTTO sfnt version but no CFF or CFF2 table')
		}
		if has_glyf_pair {
			return finding(code_outline_version, severity_fail, 'OTTO sfnt version but glyf and loca are also present')
		}
	} else {
		if version != font.sfnt_version_truetype && version != true_version {
			return finding(code_outline_version, severity_fail, 'unrecognised sfnt version 0x${version:08x}')
		}
		if !has_glyf_pair {
			return finding(code_outline_version, severity_fail, 'TrueType sfnt version but glyf and loca are not both present')
		}
		if has_cff {
			return finding(code_outline_version, severity_fail, 'TrueType sfnt version but CFF or CFF2 is also present')
		}
	}
	return finding(code_outline_version, severity_pass, 'sfnt version 0x${version:08x} agrees with the outline tables present')
}

fn check_directory_checksums(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_directory_checksums, ctx)
	}
	r := font.new_reader(ctx.data)
	mut bad := 0
	mut first := ''
	for i in 0 .. ctx.num_tables {
		entry := ctx.sfnt.base + 12 + i * 16
		if !r.has(entry, 16) {
			return finding(code_directory_checksums, severity_fail, 'directory entry ${i} is truncated')
		}
		tag := r.tag_at(entry)
		stored := r.u32_at(entry + 4)
		off := i64(r.u32_at(entry + 8))
		length := i64(r.u32_at(entry + 12))
		if off + length > i64(ctx.data.len) {
			bad++
			if first == '' {
				first = '${tag} extends past the end of the file'
			}
			continue
		}
		computed := table_checksum(tag, ctx.data[int(off)..int(off + length)])
		if computed != stored {
			bad++
			if first == '' {
				first = '${tag}: directory 0x${stored:08x}, bytes 0x${computed:08x}'
			}
		}
	}
	if bad > 0 {
		return finding(code_directory_checksums, severity_fail, '${bad} table checksum(s) disagree with the directory; first: ${first}')
	}
	return finding(code_directory_checksums, severity_pass, 'all ${ctx.num_tables} directory checksums match their table bytes')
}

fn check_whole_file_checksum(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_whole_file_checksum, ctx)
	}
	sum := checksum(ctx.data)
	if sum != whole_file_target {
		return finding(code_whole_file_checksum, severity_fail, 'whole-file sum is 0x${sum:08x}, expected 0x${whole_file_target:08x}')
	}
	return finding(code_whole_file_checksum, severity_pass, 'whole-file sum${ctx.unwrapped} is 0x${whole_file_target:08x}')
}

fn check_units_per_em(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_units_per_em, ctx)
	}
	rec := ctx.sfnt.record(font.tag_head) or {
		return finding(code_units_per_em, severity_fail, 'no head table, so unitsPerEm cannot be proved')
	}
	r := font.new_reader(ctx.data)
	if !r.has(rec.offset + 20, 2) {
		return finding(code_units_per_em, severity_fail, 'head is too short to contain unitsPerEm')
	}
	upem := int(r.u16_at(rec.offset + 18))
	if upem < 16 || upem > 16384 {
		return finding(code_units_per_em, severity_fail, 'head.unitsPerEm is ${upem}, outside the 16..16384 range')
	}
	return finding(code_units_per_em, severity_pass, 'head.unitsPerEm is ${upem}, within the 16..16384 range')
}

fn check_hmetrics_count(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_hmetrics_count, ctx)
	}
	hhea := ctx.sfnt.record(font.tag_hhea) or {
		return finding(code_hmetrics_count, severity_fail, 'no hhea table, so numberOfHMetrics cannot be proved')
	}
	maxp := ctx.sfnt.record(font.tag_maxp) or {
		return finding(code_hmetrics_count, severity_fail, 'no maxp table, so numGlyphs cannot be proved')
	}
	r := font.new_reader(ctx.data)
	if !r.has(hhea.offset + 36, 2) || !r.has(maxp.offset + 6, 2) {
		return finding(code_hmetrics_count, severity_fail, 'hhea or maxp is too short to hold its glyph count')
	}
	num_h := int(r.u16_at(hhea.offset + 34))
	num_glyphs := int(r.u16_at(maxp.offset + 4))
	if num_glyphs < 1 {
		return finding(code_hmetrics_count, severity_fail, 'maxp.numGlyphs is ${num_glyphs}, so no glyph has metrics')
	}
	if num_h < 1 || num_h > num_glyphs {
		return finding(code_hmetrics_count, severity_fail, 'hhea.numberOfHMetrics is ${num_h}, outside 1..${num_glyphs} (maxp.numGlyphs)')
	}
	return finding(code_hmetrics_count, severity_pass, 'hhea.numberOfHMetrics is ${num_h} for maxp.numGlyphs ${num_glyphs}')
}

fn check_loca_length(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_loca_length, ctx)
	}
	if !ctx.sfnt.has(font.tag_glyf) || !ctx.sfnt.has(font.tag_loca) {
		return finding(code_loca_length, severity_pass, 'not applicable: no glyf/loca pair (CFF outlines)')
	}
	head := ctx.sfnt.record(font.tag_head) or {
		return finding(code_loca_length, severity_fail, 'no head table, so indexToLocFormat cannot be proved')
	}
	maxp := ctx.sfnt.record(font.tag_maxp) or {
		return finding(code_loca_length, severity_fail, 'no maxp table, so numGlyphs cannot be proved')
	}
	raw_length := raw_record_length(ctx, font.tag_loca) or {
		return finding(code_loca_length, severity_fail, 'no loca directory entry, although glyf is present')
	}
	r := font.new_reader(ctx.data)
	if !r.has(head.offset + 52, 2) || !r.has(maxp.offset + 6, 2) {
		return finding(code_loca_length, severity_fail, 'head or maxp is too short to hold the loca sizing fields')
	}
	format := int(r.u16_at(head.offset + 50))
	if format != 0 && format != 1 {
		return finding(code_loca_length, severity_fail, 'head.indexToLocFormat is ${format}, expected 0 (short) or 1 (long)')
	}
	num_glyphs := int(r.u16_at(maxp.offset + 4))
	mut width := 2
	if format == 1 {
		width = 4
	}
	expected := (num_glyphs + 1) * width
	if raw_length != i64(expected) {
		return finding(code_loca_length, severity_fail, 'loca directory length is ${raw_length} byte(s), expected ${expected} for ${num_glyphs} glyphs with indexToLocFormat ${format}')
	}
	return finding(code_loca_length, severity_pass, 'loca directory length is ${raw_length} byte(s), matching ${num_glyphs} glyphs and indexToLocFormat ${format}')
}

fn check_cmap_formats(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_cmap_formats, ctx)
	}
	rec := ctx.sfnt.record(font.tag_cmap) or {
		return finding(code_cmap_formats, severity_fail, 'no cmap table')
	}
	r := font.new_reader(ctx.sfnt.table_data(font.tag_cmap))
	if !r.has(0, 4) {
		return finding(code_cmap_formats, severity_fail, 'cmap is too short to hold its header')
	}
	count := int(r.u16_at(2))
	if count < 1 {
		return finding(code_cmap_formats, severity_fail, 'cmap declares no encoding records')
	}
	mut bad := 0
	mut first := ''
	for i in 0 .. count {
		at := 4 + i * 8
		if !r.has(at, 8) {
			bad++
			if first == '' {
				first = 'encoding record ${i} is truncated'
			}
			continue
		}
		sub_at := int(r.u32_at(at + 4))
		if !r.has(sub_at, 2) {
			bad++
			if first == '' {
				first = 'encoding record ${i} points outside the cmap table'
			}
			continue
		}
		format := int(r.u16_at(sub_at))
		if format !in known_cmap_formats {
			bad++
			if first == '' {
				first = 'encoding record ${i} points at unknown subtable format ${format}'
			}
		}
	}
	if bad > 0 {
		return finding(code_cmap_formats, severity_fail, '${bad} cmap encoding record(s) fail format sanity; first: ${first}')
	}
	return finding(code_cmap_formats, severity_pass, 'all ${count} cmap encoding records point at known subtable formats')
}

fn check_name_identity(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_name_identity, ctx)
	}
	if !ctx.sfnt.has(font.tag_name) {
		return finding(code_name_identity, severity_fail, 'no name table, so family and style names cannot be proved')
	}
	has_family := has_name_id(ctx, 1)
	has_style := has_name_id(ctx, 2)
	if !has_family || !has_style {
		mut missing := []string{}
		if !has_family {
			missing << '1 (family)'
		}
		if !has_style {
			missing << '2 (subfamily)'
		}
		names := missing.join(', ')
		return finding(code_name_identity, severity_fail, 'name table has no non-empty, in-bounds record for name ID ${names}')
	}
	return finding(code_name_identity, severity_pass, 'name table has non-empty, in-bounds records for name IDs 1 and 2; text encoding is not decoded here')
}

fn check_mac_style(ctx &Context) Result {
	if ctx.error != '' {
		return unavailable(code_mac_style, ctx)
	}
	os2 := ctx.sfnt.record(font.tag_os2) or {
		return finding(code_mac_style, severity_fail, 'no OS/2 table, so fsSelection cannot be proved')
	}
	head := ctx.sfnt.record(font.tag_head) or {
		return finding(code_mac_style, severity_fail, 'no head table, so macStyle cannot be proved')
	}
	r := font.new_reader(ctx.data)
	if !r.has(os2.offset + 64, 2) || !r.has(head.offset + 46, 2) {
		return finding(code_mac_style, severity_fail, 'OS/2 or head is too short to hold the style bits')
	}
	fs_selection := int(r.u16_at(os2.offset + 62))
	mac_style := int(r.u16_at(head.offset + 44))
	italic_differs := ((fs_selection & 0x1) != 0) != ((mac_style & 0x2) != 0)
	bold_differs := ((fs_selection & 0x20) != 0) != ((mac_style & 0x1) != 0)
	if italic_differs || bold_differs {
		mut parts := []string{}
		if italic_differs {
			parts << 'ITALIC (OS/2 bit 0 vs head bit 1)'
		}
		if bold_differs {
			parts << 'BOLD (OS/2 bit 5 vs head bit 0)'
		}
		disagreement := parts.join(' and ')
		return finding(code_mac_style, severity_fail, 'OS/2.fsSelection disagrees with head.macStyle on ${disagreement}')
	}
	return finding(code_mac_style, severity_pass, 'OS/2.fsSelection ITALIC/BOLD bits agree with head.macStyle')
}

// raw_record_length reads a length straight from the directory entry. The
// parsed TableRecord clamps lengths that overrun the file, which is right for
// a reader but would hide the very contradiction a length check is looking
// for.
fn raw_record_length(ctx &Context, tag string) ?i64 {
	r := font.new_reader(ctx.data)
	for i in 0 .. ctx.num_tables {
		entry := ctx.sfnt.base + 12 + i * 16
		if !r.has(entry, 16) {
			return none
		}
		if r.tag_at(entry) == tag {
			return i64(r.u32_at(entry + 12))
		}
	}
	return none
}

// has_name_id reports whether the name table holds a record with this name ID
// whose string bytes are non-empty and lie inside the table. Presence of bytes
// is all this proves: no UTF-16 or MacRoman decoding is attempted here.
fn has_name_id(ctx &Context, wanted int) bool {
	rec := ctx.sfnt.record(font.tag_name) or { return false }
	r := font.new_reader(ctx.sfnt.table_data(font.tag_name))
	if !r.has(0, 6) {
		return false
	}
	count := int(r.u16_at(2))
	storage := int(r.u16_at(4))
	for i in 0 .. count {
		at := 6 + i * 12
		if !r.has(at, 12) {
			return false
		}
		if int(r.u16_at(at + 6)) != wanted {
			continue
		}
		length := int(r.u16_at(at + 8))
		off := int(r.u16_at(at + 10))
		if length < 1 || off < 0 || storage + off < 0 || storage + off + length > r.len() {
			continue
		}
		return true
	}
	return false
}
