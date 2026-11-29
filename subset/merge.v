module subset

// merge_fonts joins two sfnt files into one new sfnt. The rule is deliberately
// narrow: a tag that appears in only one input is carried over verbatim, and a
// tag present in both must carry identical bytes (with head.checkSumAdjustment
// ignored, because that field is derived from the whole file, not table data).
// A disagreement is refused with a reason rather than resolved by a silent
// winner: two different `cmap` or `glyf` bodies cannot both be right, and a
// merge that picked one would look successful while producing a font that
// draws something neither input drew.
//
// The result is assembled by the shared builder (font/builder.v): tags sorted
// alphabetically, search fields recomputed, bodies 4-aligned with zero padding,
// every per-table checksum recomputed, and head.checkSumAdjustment patched so
// the whole file sums to 0xB1B0AFBA. Because the builder is canonical, merging
// the same two inputs twice emits the same bytes.
//
// Refusals, each with a reason in the error text:
//
//	duplicate tag in one input, non-text tag, table outside the file,
//	overlapping tables, a missing/short head, a TTC or WOFF container,
//	an unknown sfnt version, a table over the per-table cap, an input or
//	output over the file cap, mismatched sfnt versions, a glyf/CFF or
//	CFF/CFF2 outline conflict, and a shared tag with different bytes.
//
// Unlike subset.v, this does not renumber glyph ids or rewrite any table body:
// a merge is a directory-level union of table bytes, nothing more.

import harfara.font

// merge_max_bytes caps each input and the assembled output. It matches the
// textfont and WOFF2 limits: a font past this size is outside the corpus and
// a directory claiming one is corrupt rather than merely large.
const merge_max_bytes = 64 << 20

// merge_max_tables caps the directory of each input. The corpus peaks at 23
// tables; hundreds of records are a corrupt count, not a font.
const merge_max_tables = 256

// merge_max_table_bytes caps one table body. No corpus table comes close; the
// cap stops a hostile length from driving a multi-gigabyte allocation.
const merge_max_table_bytes = 32 << 20

struct MergeTable {
	tag   string
	bytes []u8
}

struct MergeInput {
mut:
	version u32
	tables  []MergeTable
}

// MergeSlot pairs a table's physical position with its tag so the overlap
// walk can visit records in file order, independent of directory order.
struct MergeSlot {
	off int
	len int
	tag string
}

fn merge_be16(data []u8, off int) u16 {
	return (u16(data[off]) << 8) | u16(data[off + 1])
}

fn merge_be32(data []u8, off int) u32 {
	return (u32(data[off]) << 24) | (u32(data[off + 1]) << 16) | (u32(data[off + 2]) << 8) | u32(data[off + 3])
}

// merge_tag reads the four raw directory bytes. Tags are kept as text so a
// space-padded tag such as `CFF ` stays four bytes and sorts where the sfnt
// directory sorts it.
fn merge_tag(data []u8, off int) string {
	mut out := []u8{len: 4}
	for i in 0 .. 4 {
		out[i] = data[off + i]
	}
	return out.bytestr()
}

// parse_merge_input reads a plain sfnt's directory without relying on
// parse_sfnt's map: the map would silently keep one record when a tag is
// duplicated, and a duplicate is exactly the corruption this entry point must
// refuse. Tables are copied out so the caller can mutate its input afterwards.
fn parse_merge_input(data []u8, label string) !MergeInput {
	if data.len < 12 {
		return error('merge: ${label} is ${data.len} bytes, need at least 12 for an sfnt header')
	}
	if data.len > merge_max_bytes {
		return error('merge: ${label} is ${data.len} bytes, over the ${merge_max_bytes} limit')
	}
	if merge_tag(data, 0) == 'ttcf' {
		return error('merge: ${label} is a TTC collection; merge one plain sfnt at a time')
	}
	if font.is_woff(data) || font.is_woff2(data) {
		return error('merge: ${label} is a WOFF container; unwrap with font.woff_to_sfnt first')
	}
	version := merge_be32(data, 0)
	version_tag := merge_tag(data, 0)
	if version != font.sfnt_version_truetype && version_tag != 'OTTO' && version_tag != 'true' {
		return error('merge: ${label} has unrecognised sfnt version 0x${version:08x}')
	}
	num := int(merge_be16(data, 4))
	if num <= 0 {
		return error('merge: ${label} has no tables')
	}
	if num > merge_max_tables {
		return error('merge: ${label} has ${num} tables, over the ${merge_max_tables} limit')
	}
	if num > (data.len - 12) / 16 {
		return error('merge: ${label} claims ${num} tables that cannot fit in ${data.len} bytes')
	}
	mut out := MergeInput{
		version: version
		tables:  []MergeTable{cap: num}
	}
	mut slots := []MergeSlot{cap: num}
	mut seen := map[string]bool{}
	for i in 0 .. num {
		rec := 12 + i * 16
		tag := merge_tag(data, rec)
		for ch in tag.bytes() {
			if ch < 0x20 || ch > 0x7e {
				return error('merge: ${label} table ${i} has a non-text tag')
			}
		}
		if seen[tag] {
			return error('merge: ${label} has a duplicate table tag ${tag}')
		}
		seen[tag] = true
		off := int(merge_be32(data, rec + 8))
		length := int(merge_be32(data, rec + 12))
		if length > merge_max_table_bytes {
			return error('merge: ${label} table ${tag} is ${length} bytes, over the ${merge_max_table_bytes} limit')
		}
		if off > data.len || length > data.len - off {
			return error('merge: ${label} table ${tag} lies outside the file')
		}
		mut bytes := data[off..off + length]
		if tag == 'head' {
			// The adjustment is a function of the assembled file, so it is not
			// table data for conflict comparison. The builder zeroes it again
			// before taking the head checksum and patches it at the end.
			if bytes.len < 12 {
				return error('merge: ${label} head table is ${bytes.len} bytes, need 12 for checkSumAdjustment')
			}
			bytes = bytes.clone()
			for k in 8 .. 12 {
				bytes[k] = u8(0)
			}
		}
		out.tables << MergeTable{
			tag:   tag
			bytes: bytes
		}
		slots << MergeSlot{
			off: off
			len: length
			tag: tag
		}
	}
	slots.sort(a.off < b.off)
	for i in 1 .. slots.len {
		prev := slots[i - 1]
		cur := slots[i]
		if cur.off < prev.off + prev.len {
			return error('merge: ${label} table ${cur.tag} overlaps table ${prev.tag}')
		}
	}
	return out
}

fn merge_has(f MergeInput, tag string) bool {
	for t in f.tables {
		if t.tag == tag {
			return true
		}
	}
	return false
}

// check_outline_conflict refuses the combinations that cannot describe one
// face: glyf against either CFF form, or CFF against CFF2. The builder would
// happily lay them out side by side, which is why the check lives here.
fn check_outline_conflict(a MergeInput, b MergeInput) ! {
	a_glyf := merge_has(a, 'glyf')
	b_glyf := merge_has(b, 'glyf')
	a_cff := merge_has(a, 'CFF ')
	b_cff := merge_has(b, 'CFF ')
	a_cff2 := merge_has(a, 'CFF2')
	b_cff2 := merge_has(b, 'CFF2')
	if a_glyf && (b_cff || b_cff2) {
		return error('merge: a has glyf outlines but b has CFF/CFF2 outlines; outline formats cannot be merged')
	}
	if b_glyf && (a_cff || a_cff2) {
		return error('merge: b has glyf outlines but a has CFF/CFF2 outlines; outline formats cannot be merged')
	}
	if (a_cff && b_cff2) || (a_cff2 && b_cff) {
		return error('merge: one input has CFF outlines and the other CFF2 outlines; outline formats cannot be merged')
	}
}

fn merge_bytes_equal(x []u8, y []u8) bool {
	if x.len != y.len {
		return false
	}
	for i, v in x {
		if v != y[i] {
			return false
		}
	}
	return true
}

// merge_fonts returns one new sfnt built from the union of the two inputs'
// tables. Tables unique to an input are copied as-is; a tag shared by both
// inputs must carry the same bytes (head's derived adjustment excluded).
//
// The inputs are plain sfnt byte slices. TTC and WOFF containers are refused
// with the reason rather than silently taking their first member.
pub fn merge_fonts(a []u8, b []u8) ![]u8 {
	fa := parse_merge_input(a, 'a') or { return err }
	fb := parse_merge_input(b, 'b') or { return err }
	check_outline_conflict(fa, fb) or { return err }
	if fa.version != fb.version {
		return error('merge: sfnt version mismatch (a=0x${fa.version:08x}, b=0x${fb.version:08x})')
	}

	mut chosen := map[string][]u8{}
	for t in fa.tables {
		chosen[t.tag] = t.bytes
	}
	for t in fb.tables {
		if previous := chosen[t.tag] {
			if !merge_bytes_equal(previous, t.bytes) {
				return error('merge: conflicting table ${t.tag} has different bytes in a and b; refusing rather than guessing a winner')
			}
			continue
		}
		chosen[t.tag] = t.bytes
	}
	if chosen.len == 0 {
		return error('merge: no tables to write')
	}

	mut total := 12 + 16 * chosen.len
	for _, bytes in chosen {
		total += (bytes.len + 3) / 4 * 4
	}
	if total > merge_max_bytes {
		return error('merge: assembled font is ${total} bytes, over the ${merge_max_bytes} limit')
	}

	mut builder := font.new_builder(fa.version)
	for tag, bytes in chosen {
		builder.set(tag, bytes) or { return err }
	}
	return builder.build()
}
