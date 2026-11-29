module harfara

// Tests for validate/, the structural font validator.
//
// The corpus sweep is the load-bearing test: a check that fires on a real,
// committed font is either wrong or the corpus has a real problem, so neither
// case is allowed to pass silently. Every check in this slice is pass/fail —
// none emits `warn` today — so the sweep requires zero warnings as well as
// zero failures. If a future check starts warning on a corpus font, that
// warning needs a comment beside it saying what is permitted about the font;
// an unexplained warning is a check that has stopped proving its claim.

import os
import harfara.font
import harfara.validate

const validation_font = 'NotoSansNKo-Regular.ttf'

fn validation_font_bytes(name string) []u8 {
	path := os.join_path('testdata/fonts', name)
	return os.read_bytes(path) or { panic('cannot read ${path}: ${err}') }
}

fn validation_table_offset(data []u8, tag string) int {
	sfnt := font.parse_sfnt(data) or { panic('cannot parse validation fixture: ${err}') }
	rec := sfnt.record(tag) or { panic('validation fixture has no ${tag}') }
	return rec.offset
}

fn validation_u32(data []u8, off int) u32 {
	return (u32(data[off]) << 24) | (u32(data[off + 1]) << 16) | (u32(data[off + 2]) << 8) | u32(data[off + 3])
}

fn validation_result(code string, data []u8) validate.Result {
	return validate.run_check(code, data) or { panic('unknown check ${code}') }
}

fn test_registry_codes_are_stable() {
	checks := validate.all_checks()
	expected := [
		validate.code_container
		validate.code_required_tables
		validate.code_outline_version
		validate.code_directory_checksums
		validate.code_whole_file_checksum
		validate.code_units_per_em
		validate.code_hmetrics_count
		validate.code_loca_length
		validate.code_cmap_formats
		validate.code_name_identity
		validate.code_mac_style,
	]
	assert checks.len == expected.len
	for i, check in checks {
		assert check.code == expected[i]
	}

	data := validation_font_bytes(validation_font)
	report := validate.validate(data)
	assert report.results.len == checks.len
	assert report.failures == 0, report.text()
	assert report.warnings == 0, report.text()
	assert report.passes == checks.len, report.text()
	for i, res in report.results {
		assert res.code == checks[i].code
		assert res.severity == validate.severity_pass, '${res.code}: ${res.message}'
		assert res.message != ''
	}
	assert !report.has_failures()
	assert !report.has_warnings()
	assert report.text().starts_with('0 failure(s), 0 warning(s), ${checks.len} pass(es)')
}

fn test_every_corpus_font_passes_error_severity() {
	entries := os.ls('testdata/fonts') or { panic('cannot list corpus: ${err}') }
	mut names := []string{}
	for entry in entries {
		if entry.ends_with('.ttf') || entry.ends_with('.otf') || entry.ends_with('.woff') || entry.ends_with('.woff2') {
			names << entry
		}
	}
	assert names.len >= 33, 'only ${names.len} corpus fonts found'
	for name in names {
		data := validation_font_bytes(name)
		report := validate.validate(data)
		assert report.failures == 0, '${name}: ${report.text()}'
		assert report.warnings == 0, '${name}: ${report.text()}'
	}
}

fn test_checksum_corruption_break_fix_control() {
	data := validation_font_bytes(validation_font)
	assert validation_result(validate.code_directory_checksums, data).severity == validate.severity_pass
	assert validation_result(validate.code_whole_file_checksum, data).severity == validate.severity_pass

	// Flip one byte of head's creation date, leaving the recorded table
	// checksum and the whole-file adjustment untouched. Both checksum checks
	// must now fail: this is the control that proves they are not decorative.
	mut broken := data.clone()
	head_at := validation_table_offset(data, font.tag_head)
	broken[head_at + 20] = broken[head_at + 20] ^ u8(1)
	directory := validation_result(validate.code_directory_checksums, broken)
	whole_file := validation_result(validate.code_whole_file_checksum, broken)
	assert directory.severity == validate.severity_fail, directory.message
	assert whole_file.severity == validate.severity_fail, whole_file.message
}

fn test_structural_checks_fire_on_corruption() {
	base := validation_font_bytes(validation_font)

	mut bad_upem := base.clone()
	upem_at := validation_table_offset(base, font.tag_head)
	bad_upem[upem_at + 18] = 0
	bad_upem[upem_at + 19] = 0
	assert validation_result(validate.code_units_per_em, bad_upem).severity == validate.severity_fail

	mut bad_hmetrics := base.clone()
	hhea_at := validation_table_offset(base, font.tag_hhea)
	bad_hmetrics[hhea_at + 34] = 0xff
	bad_hmetrics[hhea_at + 35] = 0xff
	assert validation_result(validate.code_hmetrics_count, bad_hmetrics).severity == validate.severity_fail

	mut bad_glyph_count := base.clone()
	maxp_at := validation_table_offset(base, font.tag_maxp)
	bad_glyph_count[maxp_at + 4] = 0
	bad_glyph_count[maxp_at + 5] = 0
	assert validation_result(validate.code_loca_length, bad_glyph_count).severity == validate.severity_fail

	mut bad_cmap := base.clone()
	cmap_at := validation_table_offset(base, font.tag_cmap)
	sub_at := int(validation_u32(bad_cmap, cmap_at + 4 + 4))
	bad_cmap[cmap_at + sub_at] = 0
	bad_cmap[cmap_at + sub_at + 1] = 99
	assert validation_result(validate.code_cmap_formats, bad_cmap).severity == validate.severity_fail

	mut bad_name := base.clone()
	name_at := validation_table_offset(base, font.tag_name)
	bad_name[name_at + 2] = 0
	bad_name[name_at + 3] = 0
	assert validation_result(validate.code_name_identity, bad_name).severity == validate.severity_fail

	mut bad_style := base.clone()
	os2_at := validation_table_offset(base, font.tag_os2)
	head_at := validation_table_offset(base, font.tag_head)
	mut fs_selection := (int(bad_style[os2_at + 62]) << 8) | int(bad_style[os2_at + 63])
	mac_style := (int(bad_style[head_at + 44]) << 8) | int(bad_style[head_at + 45])
	if (mac_style & 2) == 0 {
		fs_selection |= 1
	} else {
		fs_selection &= ~1
	}
	bad_style[os2_at + 62] = u8(fs_selection >> 8)
	bad_style[os2_at + 63] = u8(fs_selection & 0xff)
	assert validation_result(validate.code_mac_style, bad_style).severity == validate.severity_fail

	mut bad_version := base.clone()
	bad_version[0] = u8('O'[0])
	bad_version[1] = u8('T'[0])
	bad_version[2] = u8('T'[0])
	bad_version[3] = u8('O'[0])
	assert validation_result(validate.code_outline_version, bad_version).severity == validate.severity_fail
}

fn test_summary_counts_all_three_severities() {
	results := [
		validate.Result{ code: 'x', severity: validate.severity_pass, message: 'proved' }
		validate.Result{ code: 'y', severity: validate.severity_warn, message: 'permitted but odd' }
		validate.Result{ code: 'z', severity: validate.severity_fail, message: 'contradiction' },
	]
	summary := validate.summarize(results)
	assert summary.passes == 1
	assert summary.warnings == 1
	assert summary.failures == 1
	assert summary.has_failures()
	assert summary.has_warnings()
	assert summary.text().starts_with('1 failure(s), 1 warning(s), 1 pass(es)')
}

fn test_unparseable_input_fails_every_check() {
	report := validate.validate([]u8{len: 4})
	assert report.failures == validate.all_checks().len
	assert report.passes == 0
	for res in report.results {
		assert res.severity == validate.severity_fail, '${res.code}: ${res.message}'
	}
}
