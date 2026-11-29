module harfara

import harfara.font
import harfara.shape
import os

// IFT pins. The implementation lives in font/ift.v; every fixture here is
// synthetic and self-contained, because there is no second IFT implementation
// in this repository or in CI to compare bytes against. fontTools 4.66.1's
// I_F_T_ is a stub and neither hb-subset nor fontations is installed, so these
// tests pin the documented layout and the rebuild behaviour, not
// interoperability. The checksum helper deliberately duplicates the sfnt
// arithmetic rather than calling a font helper: the pin is the bytes.

fn ift_put_u16(mut b []u8, off int, v u16) {
	b[off] = u8(v >> 8)
	b[off + 1] = u8(v & 0xff)
}

fn ift_put_u32(mut b []u8, off int, v u32) {
	b[off] = u8(v >> 24)
	b[off + 1] = u8((v >> 16) & 0xff)
	b[off + 2] = u8((v >> 8) & 0xff)
	b[off + 3] = u8(v & 0xff)
}

// ift_file_sum sums a file as big-endian words; a self-consistent sfnt sums to
// 0xB1B0AFBA once head.checkSumAdjustment is patched.
fn ift_file_sum(data []u8) u32 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		i += 4
	}
	if i < data.len {
		mut last := u64(0)
		mut shift := u64(24)
		for i < data.len {
			last |= u64(data[i]) << shift
			shift -= 8
			i++
		}
		sum += last
	}
	return u32(sum & 0xffffffff)
}

fn ift_corpus_font() []u8 {
	return os.read_bytes('testdata/fonts/FiraCode-Variable.ttf') or {
		panic('no corpus font: ${err}')
	}
}

// The *_err helpers turn a refused operation into its reason text, so each
// pin can assert on the reason instead of only on "an error happened".
fn ift_header_err(data []u8) string {
	font.read_ift_header(data) or { return err.msg() }
	return ''
}

fn ift_iftp_err(data []u8) string {
	font.read_iftp(data) or { return err.msg() }
	return ''
}

fn ift_write_err(t font.IftpTable) string {
	font.write_iftp(t) or { return err.msg() }
	return ''
}

fn ift_apply_err(data []u8) string {
	font.apply_ift_patches(data) or { return err.msg() }
	return ''
}

// ift_font_with_tables adds IFT and IFTP tables to a corpus font using the
// Builder, so the all-in-one apply path sees a real directory.
fn ift_font_with_tables(base []u8, header []u8, patches []u8) []u8 {
	s := font.parse_sfnt(base) or { panic('base font did not parse: ${err}') }
	mut b := font.new_builder(s.sfnt_version)
	for tag in s.tables.keys() {
		b.set(tag, s.table_data(tag)) or { panic('cannot carry ${tag}: ${err}') }
	}
	b.set(font.tag_ift, header) or { panic('cannot set IFT: ${err}') }
	b.set(font.tag_iftp, patches) or { panic('cannot set IFTP: ${err}') }
	return b.build() or { panic('could not build fixture font: ${err}') }
}

// ift_valid_iftp is the canonical two-entry dictionary used by several pins:
// DATA is an addition (4 bytes) and cmap is a replacement (5 bytes, odd so the
// writer's 4-byte padding is exercised). Entries come out sorted by tag.
fn ift_valid_iftp() ([]u8, []u8, []u8) {
	data_add := [u8(1), 2, 3, 4]
	data_replace := [u8(9), 10, 11, 12, 13]
	t := font.IftpTable{
		format:  1
		entries: [
			font.IftPatchEntry{ tag: 'cmap', flags: font.ift_flag_replace, data: data_replace }
			font.IftPatchEntry{ tag: 'DATA', flags: font.ift_flag_add, data: data_add },
		]
	}
	bytes := font.write_iftp(t) or { panic('write_iftp refused valid table: ${err}') }
	return bytes, data_add, data_replace
}

fn test_ift_header_round_trip() {
	h := font.IftHeader{
		major_version: 1
		minor_version: 0
		format:        1
		reserved:      0
		patch_count:   3
	}
	b := font.write_ift_header(h) or { panic('write refused valid header: ${err}') }
	assert b.len == 12, 'header is ${b.len} bytes, want 12'
	// Hand-written fixture: major 1, minor 0, format 1, reserved 0, count 3.
	want := [u8(0), 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 3]
	assert b == want, 'header bytes differ from the spec fixture'
	got := font.read_ift_header(b) or { panic('read refused valid header: ${err}') }
	assert got.major_version == 1 && got.minor_version == 0, 'version did not round-trip'
	assert got.format == 1 && got.reserved == 0 && got.patch_count == 3, 'header fields did not round-trip'

	msg := ift_header_err(b[..11])
	assert msg.contains('need at least 12'), 'short header reason was "${msg}"'
}

fn test_iftp_round_trip() {
	bytes, data_add, data_replace := ift_valid_iftp()
	assert bytes.len == 56, 'fixture is ${bytes.len} bytes, want 56'
	// Canonical fixture: 12-byte header, two 16-byte entries at 12 and 28,
	// blobs at 44 and 48 (the 5-byte blob padded with 3 zeros to 8). Written
	// explicitly, not derived from the writer, so a writer regression cannot
	// hide behind a round-trip.
	mut want := []u8{}
	want << [u8(0), 1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0]
	want << 'DATA'.bytes()
	want << [u8(0), 0, 0, 2, 0, 0, 0, 44, 0, 0, 0, 4]
	want << 'cmap'.bytes()
	want << [u8(0), 0, 0, 1, 0, 0, 0, 48, 0, 0, 0, 5]
	want << data_add
	want << data_replace
	want << [u8(0), 0, 0]
	assert bytes == want, 'written IFTP bytes differ from the synthetic fixture'

	got := font.read_iftp(bytes) or { panic('read refused valid IFTP: ${err}') }
	assert got.format == 1, 'format did not round-trip'
	assert got.entries.len == 2, 'entry count did not round-trip'
	assert got.entries[0].tag == 'DATA' && got.entries[1].tag == 'cmap', 'entries are not sorted by tag'
	assert got.entries[0].flags == font.ift_flag_add, 'add flag did not round-trip'
	assert got.entries[1].flags == font.ift_flag_replace, 'replace flag did not round-trip'
	assert got.entries[0].data == data_add, 'addition bytes did not round-trip'
	assert got.entries[1].data == data_replace, 'replacement bytes did not round-trip'

	// Writing the decoded table again is byte-stable: the writer is canonical.
	again := font.write_iftp(got) or { panic('rewrite refused decoded table: ${err}') }
	assert again == bytes, 'write(read(x)) changed the bytes'
}

fn test_iftp_refuses_bad_formats_and_lengths() {
	good, _, _ := ift_valid_iftp()

	mut bad := good.clone()
	ift_put_u16(mut bad, 0, 2)
	mut msg := ift_iftp_err(bad)
	assert msg.contains('unsupported patch format 2'), 'format refusal was "${msg}"'
	assert msg.contains('only format 1'), 'format refusal did not name the supported format: "${msg}"'

	bad = good.clone()
	ift_put_u16(mut bad, 2, 1)
	msg = ift_iftp_err(bad)
	assert msg.contains('reserved field'), 'reserved-field refusal was "${msg}"'

	bad = good.clone()
	ift_put_u32(mut bad, 4, 1000)
	msg = ift_iftp_err(bad)
	assert msg.contains('cannot fit'), 'entry-count refusal was "${msg}"'

	// A count above 2^31 must be refused, not narrowed into an empty loop.
	bad = good.clone()
	ift_put_u32(mut bad, 4, 0xffffffff)
	msg = ift_iftp_err(bad)
	assert msg.contains('cannot fit'), 'wrapped entry-count refusal was "${msg}"'

	bad = good.clone()
	bad[12] = 0
	msg = ift_iftp_err(bad)
	assert msg.contains('non-printable tag'), 'tag refusal was "${msg}"'

	// Duplicate tag: point the second entry at the first one's tag.
	bad = good.clone()
	for k, ch in 'DATA'.bytes() {
		bad[28 + k] = ch
	}
	msg = ift_iftp_err(bad)
	assert msg.contains('duplicate patch entry'), 'duplicate refusal was "${msg}"'

	// Bit 2 (table removal) is recognised but deliberately unsupported.
	bad = good.clone()
	ift_put_u32(mut bad, 16, 4)
	msg = ift_iftp_err(bad)
	assert msg.contains('unsupported flags'), 'flag refusal was "${msg}"'
	assert msg.contains('0x00000004'), 'flag refusal did not show the offending bits: "${msg}"'

	bad = good.clone()
	ift_put_u32(mut bad, 16, 0)
	msg = ift_iftp_err(bad)
	assert msg.contains('no operation flags'), 'zero-flag refusal was "${msg}"'

	bad = good.clone()
	ift_put_u32(mut bad, 20, 8)
	msg = ift_iftp_err(bad)
	assert msg.contains('overlaps'), 'overlapping-offset refusal was "${msg}"'

	bad = good.clone()
	ift_put_u32(mut bad, 20, 0xfffffff0)
	msg = ift_iftp_err(bad)
	assert msg.contains('runs past'), 'out-of-range refusal was "${msg}"'

	msg = ift_iftp_err(good[..11])
	assert msg.contains('need at least 12'), 'short IFTP refusal was "${msg}"'

	// The writer refuses the same unsupported inputs.
	t_bad := font.IftpTable{ format: 2, entries: [] }
	msg = ift_write_err(t_bad)
	assert msg.contains('cannot write format 2'), 'writer format refusal was "${msg}"'
}

fn test_ift_apply_patches_rebuilds_font() {
	base := ift_corpus_font()
	header := font.write_ift_header(font.IftHeader{
		major_version: 1
		minor_version: 0
		format:        1
		reserved:      0
		patch_count:   2
	}) or { panic('write header failed: ${err}') }
	patches_bytes, add_bytes, replace_bytes := ift_valid_iftp()
	with_tables := ift_font_with_tables(base, header, patches_bytes)

	// Both tables are reachable through the directory helpers.
	h := font.ift_header_from_font(with_tables) or { panic('header not readable from font: ${err}') }
	assert h.patch_count == 2, 'header count was lost'
	p := font.ift_patches_from_font(with_tables) or { panic('patches not readable from font: ${err}') }
	assert p.entries.len == 2, 'patch dictionary was lost'

	built := font.apply_ift_patches(with_tables) or { panic('apply_ift_patches refused: ${err}') }
	s := font.parse_sfnt(built) or { panic('rebuilt font did not parse: ${err}') }
	assert s.table_data('DATA') == add_bytes, 'added table is not the patch bytes'
	assert s.table_data('cmap') == replace_bytes, 'replaced table is not the patch bytes'
	base_s := font.parse_sfnt(base) or { panic('base font did not parse: ${err}') }
	assert s.table_data('hhea') == base_s.table_data('hhea'), 'an unpatched table changed'

	loaded := shape.load_font_bytes(built) or { panic('rebuilt font does not load: ${err}') }
	base_loaded := shape.load_font_bytes(base) or { panic('base font does not load: ${err}') }
	assert loaded.num_glyphs() == base_loaded.num_glyphs(), 'glyph count changed'
	assert ift_file_sum(built) == u32(0xB1B0AFBA), 'rebuilt font fails the whole-file checksum'

	// A count mismatch is refused with a reason rather than applying a subset.
	bad_header := font.write_ift_header(font.IftHeader{
		major_version: 1
		minor_version: 0
		format:        1
		reserved:      0
		patch_count:   7
	}) or { panic('write bad header failed: ${err}') }
	bad_font := ift_font_with_tables(base, bad_header, patches_bytes)
	msg := ift_apply_err(bad_font)
	assert msg.contains('header declares 7 patches'), 'count-mismatch refusal was "${msg}"'
}

// test_ift_break_fix is the structural control: applying a patch must differ
// from rebuilding the same font with an empty dictionary. If apply stopped
// carrying patch bytes into the Builder, the two outputs would be identical
// and the earlier pins would fail for the right reason.
fn test_ift_break_fix() {
	base := ift_corpus_font()
	replacement := [u8(7), 8, 9, 10, 11]
	one := font.IftpTable{
		format:  1
		entries: [font.IftPatchEntry{
			tag:   'name'
			flags: font.ift_flag_replace
			data:  replacement
		}]
	}
	header := font.write_ift_header(font.IftHeader{
		major_version: 1
		minor_version: 0
		format:        1
		reserved:      0
		patch_count:   1
	}) or { panic('write header failed: ${err}') }
	iftp := font.write_iftp(one) or { panic('write patches failed: ${err}') }
	patched_font := ift_font_with_tables(base, header, iftp)

	with_patch := font.apply_ift_patches(patched_font) or { panic('apply failed: ${err}') }
	no_patch := font.apply_patches(base, font.IftpTable{ format: 1, entries: [] }) or {
		panic('empty apply failed: ${err}')
	}
	s_with := font.parse_sfnt(with_patch) or { panic('patched parse failed: ${err}') }
	s_without := font.parse_sfnt(no_patch) or { panic('unpatched parse failed: ${err}') }
	assert s_with.table_data('name') == replacement, 'break-fix: patch bytes did not reach the rebuilt table'
	base_s := font.parse_sfnt(base) or { panic('base parse failed: ${err}') }
	assert s_without.table_data('name') == base_s.table_data('name'), 'break-fix: empty apply changed a table'
	assert with_patch != no_patch, 'break-fix: dropping the patch rebuilt identical bytes'
	assert ift_file_sum(with_patch) == u32(0xB1B0AFBA), 'break-fix: patched font lost its checksum'
	assert ift_file_sum(no_patch) == u32(0xB1B0AFBA), 'break-fix: control font lost its checksum'
	_ = shape.load_font_bytes(with_patch) or { panic('break-fix: patched font does not load: ${err}') }
}
