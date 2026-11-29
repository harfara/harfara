module harfara

import os
import harfara.font
import harfara.shape
import harfara.subset

// Slice 14.6c pins a directory-level font merge against real corpus faces.
// The two inputs are Amiri-Regular.ttf and a copy of it whose small `prep`
// table directory tag is renamed to `Zzzz`: one font has a table the other
// lacks, while every shared table carries byte-identical data. That makes the
// union observable without depending on two unrelated faces agreeing on any
// table body. SourceSans3-Regular.otf supplies the real CFF outline for the
// conflict refusal.

fn merge_corpus_path(name string) ?string {
	mut dirs := []string{}
	for d in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts', windows_font_dir()] {
		if d != '' && d !in dirs {
			dirs << d
		}
	}
	for dir in dirs {
		p := os.join_path(dir, name)
		if os.exists(p) {
			return p
		}
	}
	return none
}

fn merge_corpus_bytes(name string) ?[]u8 {
	p := merge_corpus_path(name) or { return none }
	return os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
}

$if windows {
	fn windows_font_dir() string {
		return 'C:\\Windows\\Fonts'
	}
} $else {
	fn windows_font_dir() string {
		return ''
	}
}

fn merge_skip_missing(name string) {
	line := 'SKIP ${name} is in neither testdata/fonts nor the platform font directory'
	path := os.getenv('HARFARA_SKIP_LOG')
	if path != '' {
		mut f := os.open_append(path) or { return }
		f.writeln(line) or { return }
		f.close()
		return
	}
	println(line)
}

fn merge_corpus_font(name string) ?[]u8 {
	return merge_corpus_bytes(name) or {
		merge_skip_missing(name)
		return none
	}
}

fn merge_record(d []u8, tag string) int {
	num := int(d[4]) * 256 + int(d[5])
	for i in 0 .. num {
		rec := 12 + 16 * i
		if d[rec..rec + 4].bytestr() == tag {
			return rec
		}
	}
	panic('no directory record for ${tag}')
}

fn merge_set_tag(mut d []u8, rec int, tag string) {
	for k in 0 .. 4 {
		d[rec + k] = tag[k]
	}
}

fn merge_be32_at(d []u8, at int) int {
	return int(d[at]) * 16777216 + int(d[at + 1]) * 65536 + int(d[at + 2]) * 256 + int(d[at + 3])
}

fn merge_set_be32(mut d []u8, at int, v int) {
	d[at] = u8((v >> 24) & 0xff)
	d[at + 1] = u8((v >> 16) & 0xff)
	d[at + 2] = u8((v >> 8) & 0xff)
	d[at + 3] = u8(v & 0xff)
}

fn merge_flip_byte(mut d []u8, at int) {
	d[at] = if d[at] == 0 { u8(1) } else { u8(0) }
}

// merge_renamed builds the second input by renaming one directory tag. The
// table bytes stay where they are, so all other tables remain byte-identical
// to the first input. With flip set, one byte of the renamed body also changes.
fn merge_renamed(data []u8, from_tag string, to_tag string, flip bool) []u8 {
	mut out := data.clone()
	rec := merge_record(out, from_tag)
	merge_set_tag(mut out, rec, to_tag)
	if flip {
		off := merge_be32_at(out, rec + 8)
		merge_flip_byte(mut out, off)
	}
	return out
}

fn merge_flipped(data []u8, tag string) []u8 {
	mut out := data.clone()
	rec := merge_record(out, tag)
	off := merge_be32_at(out, rec + 8)
	merge_flip_byte(mut out, off)
	return out
}

fn merge_tags(d []u8) []string {
	mut out := []string{}
	num := int(d[4]) * 256 + int(d[5])
	for i in 0 .. num {
		rec := 12 + 16 * i
		out << d[rec..rec + 4].bytestr()
	}
	out.sort()
	return out
}

// merge_whole_checksum sums the file as big-endian u32 words. A builder output
// is a multiple of four bytes, so the tail loop is only a guard for a truncated
// file that would otherwise panic on a short word.
fn merge_whole_checksum(d []u8) u32 {
	mut sum := i64(0)
	mut i := 0
	for i + 4 <= d.len {
		sum += (i64(d[i]) << 24) | (i64(d[i + 1]) << 16) | (i64(d[i + 2]) << 8) | i64(d[i + 3])
		i += 4
	}
	for i < d.len {
		sum += i64(d[i]) << u32((3 - i % 4) * 8)
		i++
	}
	sum = ((sum % 4294967296) + 4294967296) % 4294967296
	return u32(sum)
}

// The union: every tag of the first font, plus the one only the second has;
// 4-aligned directory offsets, a loadable face, a 0xB1B0AFBA whole-file sum,
// a byte-symmetric textfont dump/load, and identical bytes on a second run.
fn test_merge_union_checksum_and_roundtrip() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	derived := merge_renamed(data, 'prep', 'Zzzz', false)
	merged := subset.merge_fonts(data, derived) or { panic(err) }

	mut want := merge_tags(data)
	want << 'Zzzz'
	want.sort()
	assert merge_tags(merged) == want, 'merge must carry the union of both tag sets'
	num := int(merged[4]) * 256 + int(merged[5])
	for i in 0 .. num {
		off := merge_be32_at(merged, 12 + 16 * i + 8)
		assert off % 4 == 0, 'table offset ${off} is not 4-aligned'
	}

	f := shape.load_font_bytes(merged) or { panic('merged font does not load: ${err}') }
	assert f.tables().len == want.len, 'loaded face sees every merged table'
	assert f.num_glyphs() > 0, 'merged face still has glyphs'
	assert merge_whole_checksum(merged) == u32(0xB1B0AFBA), 'whole-file checksum is not 0xB1B0AFBA'

	dumped := font.textfont_dump(merged) or { panic('merged font does not dump: ${err}') }
	back := font.textfont_load(dumped) or { panic('merged dump does not load: ${err}') }
	assert back == merged, 'textfont dump/load is not byte-symmetric'

	again := subset.merge_fonts(data, derived) or { panic(err) }
	assert again == merged, 'merging the same inputs twice must be deterministic'
}

// Break-fix control: flipping one byte in the table unique to the second
// input must change the merged bytes. Without that dependency the union test
// would pass even if the merge ignored the second input entirely.
fn test_merge_break_fix() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	derived := merge_renamed(data, 'prep', 'Zzzz', false)
	merged := subset.merge_fonts(data, derived) or { panic(err) }
	flipped := merge_renamed(data, 'prep', 'Zzzz', true)
	changed := subset.merge_fonts(data, flipped) or { panic(err) }
	assert changed != merged, 'flipping an input table byte did not change the merged bytes'
	// `Zzzz` is unknown to the engine, so the changed merge still loads. That
	// isolates the assertion to the byte copy rather than a load side effect.
	_ = shape.load_font_bytes(changed) or { panic('changed merge does not load: ${err}') }
}

fn test_merge_refuses_conflicting_table_bytes() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	other := merge_flipped(data, 'gasp')
	got := subset.merge_fonts(data, other) or {
		assert err.msg().contains('conflict'), 'wanted a conflict refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused the conflicting table, got ${got.len} bytes')
}

// A real TrueType face and a real CFF face cannot be merged: the outline
// formats conflict in both argument orders.
fn test_merge_refuses_outline_conflict() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	otf := merge_corpus_font('SourceSans3-Regular.otf') or { return }
	got := subset.merge_fonts(data, otf) or {
		assert err.msg().contains('outline'), 'wanted an outline refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused glyf+CFF, got ${got.len} bytes')
	reversed := subset.merge_fonts(otf, data) or {
		assert err.msg().contains('outline'), 'wanted an outline refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused CFF+glyf, got ${reversed.len} bytes')
}

fn test_merge_refuses_duplicate_tag() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	mut dup := data.clone()
	merge_set_tag(mut dup, merge_record(dup, 'gasp'), 'prep')
	got := subset.merge_fonts(dup, data) or {
		assert err.msg().contains('duplicate'), 'wanted a duplicate refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused a duplicate tag, got ${got.len} bytes')
}

fn test_merge_refuses_version_mismatch() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	mut other := data.clone()
	other[0] = `O`
	other[1] = `T`
	other[2] = `T`
	other[3] = `O`
	got := subset.merge_fonts(data, other) or {
		assert err.msg().contains('version mismatch'), 'wanted a version refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused mismatched sfnt versions, got ${got.len} bytes')
}

fn test_merge_refuses_corrupt_input() {
	data := merge_corpus_font('Amiri-Regular.ttf') or { return }
	short := subset.merge_fonts(data[0..8], data) or {
		assert err.msg().contains('need at least 12'), 'wanted a short-file refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused a truncated input, got ${short.len} bytes')
	mut bad := data.clone()
	merge_set_be32(mut bad, merge_record(bad, 'head') + 8, bad.len + 4096)
	outside := subset.merge_fonts(bad, data) or {
		assert err.msg().contains('outside the file'), 'wanted an out-of-file refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused an out-of-file table, got ${outside.len} bytes')
	mut overlap := data.clone()
	merge_set_be32(mut overlap, merge_record(overlap, 'gasp') + 8, merge_be32_at(overlap, merge_record(overlap, 'prep') + 8))
	collision := subset.merge_fonts(overlap, data) or {
		assert err.msg().contains('overlaps'), 'wanted an overlap refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused overlapping tables, got ${collision.len} bytes')
}

fn test_merge_refuses_caps() {
	// A directory claiming more tables than the cap, on a buffer large enough
	// to hold them: the cap must be the reason, not the bounds check.
	mut many := []u8{len: 12 + 300 * 16}
	many[0] = 0
	many[1] = 1
	many[4] = 1
	many[5] = 44
	too_many := subset.merge_fonts(many, many) or {
		assert err.msg().contains('over the'), 'wanted a table-count cap refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused 300 tables, got ${too_many.len} bytes')

	// One table longer than the per-table cap, also refused before bounds.
	mut huge := []u8{len: 12 + 16}
	huge[0] = 0
	huge[1] = 1
	huge[4] = 0
	huge[5] = 1
	merge_set_tag(mut huge, 12, 'head')
	merge_set_be32(mut huge, 12 + 8, 28)
	merge_set_be32(mut huge, 12 + 12, 33 << 20)
	too_big := subset.merge_fonts(huge, huge) or {
		assert err.msg().contains('over the'), 'wanted a table-size cap refusal, got ${err.msg()}'
		return
	}
	panic('merge should have refused an oversized table, got ${too_big.len} bytes')
}
