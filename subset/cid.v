module subset

import harfara.font
import harfara.shape

// CID-keyed CFF1 subsetting and a CID-aware directory union.
//
// Honesty first: the corpus carries no committable CID-keyed CFF face. Every
// committed OTF here is name-keyed (Source Sans 3, Latin Modern Math), so none
// of the offsets, counts or FDSelect values below is a corpus measurement and
// no test in this file may claim corpus coverage. The carrier used to pin this
// code is generated at test time by fontTools 4.66.1 from the committed OFL
// Source Sans 3, lives only in TMPDIR, and is never committed. It is a real
// CID-keyed CFF table (ROS, FDArray, FDSelect, CIDs in the charset) built from
// real OFL glyph bytes, which is stronger than a hand-built fixture but is
// still a synthetic carrier, not an independent corpus face.
//
// Why CID needs its own reader: in a name-keyed CFF the CharStrings INDEX is
// GID-ordered, so entry i is glyph i. In a CID-keyed CFF the INDEX is
// CID-ordered: GID -> CID comes from the charset, and GID -> FD comes from
// FDSelect, while the Private DICT with the local subrs lives in the FDArray's
// Font DICTs rather than the Top DICT. Reading the INDEX by GID hands back the
// wrong glyph, which is why font/cff.v refuses CID with a reason and this file
// reads it explicitly instead of widening that reader.
//
// What the subset does: keep a chosen CID set (0, .notdef, is always kept),
// rewrite the CharStrings INDEX with an entry per CID (kept bytes verbatim,
// dropped CIDs as one endchar), rewrite the charset with the same CID per GID,
// rewrite FDSelect as format 0 with the same FD per GID, and rewrite the
// FDArray Font DICT Private offsets around the carried-through Private/Local
// Subrs blocks. CIDs and GIDs are both preserved, as in the other subsetters,
// so cmap, hmtx, GSUB, GPOS and GDEF stay byte for byte. Renumbering CIDs would
// make CIDCount differ from numGlyphs, and CID-keyed CFF1 readers derive the
// charset and FDSelect lengths from that count. The sfnt is assembled by
// font.Builder, the same canonical builder merge_fonts uses.

// CFF1 DICT operators this file reads and rewrites. Escaped operators are
// 1200+b, the convention the shared cff.v DICT reader uses too.
const cid_op_charset = 15
const cid_op_charstrings = 17
const cid_op_private = 18
const cid_op_local_subrs = 19
const cid_op_charset_type = 1206
const cid_op_ros = 1230
const cid_op_cid_count = 1234
const cid_op_fd_array = 1236
const cid_op_fd_select = 1237

// CidCff is one parsed CID-keyed CFF1 table. Every offset is CFF-relative and
// bounds-checked during the parse, so the rebuild can trust it.
pub struct CidCff {
pub:
	table            []u8
	header_size      int
	name_at          int
	name_end         int
	top_at           int
	top_end          int
	str_at           int
	str_end          int
	global_at        int
	global_end       int
	charstrings_at   int
	charset_at       int
	fd_array_at      int
	fd_select_at     int
	fd_select_format int
	fd_count         int
	cid_count        int
	registry_sid     int
	ordering_sid     int
	supplement       int
	// cid_by_gid is the charset: one CID per glyph id, GID 0 implicit CID 0.
	cid_by_gid []int
	// fd_by_gid is FDSelect: one FD index per glyph id.
	fd_by_gid []int
	// Each FD's Private DICT offset and length, in FDArray order.
	fd_private_off []int
	fd_private_len []int
}

// CidSubset is what the CID rebuild produced. cid_keep is indexed by CID,
// cid_map mirrors the preserved CID number (-1 when dropped), and glyph_keep is
// the same decision expressed per GID for callers that think in glyphs.
pub struct CidSubset {
pub:
	bytes            []u8
	sizes            map[string]int
	cid_keep         []bool
	cid_map          []int
	glyph_keep       []bool
	cid_count        int
	fd_count         int
	fd_select_format int
}

// CidDictEntry is one DICT operator with the integers that preceded it. Only
// integers are kept: reals are skipped with their byte length intact, which is
// enough for the offsets and counts this reader acts on.
struct CidDictEntry {
	op   int
	args []int
}

// parse_cid_cff reads one CID-keyed CFF1 table, or refuses with the reason.
// num_glyphs comes from maxp through shape.Font: FDSelect and the charset are
// both GID-indexed, so their lengths cannot be checked without it.
pub fn parse_cid_cff(table []u8, num_glyphs int) !CidCff {
	if table.len < 4 {
		return error('cid cff: the table is ${table.len} bytes, shorter than a header')
	}
	if int(table[0]) != 1 {
		return error('cid cff: major version ${int(table[0])} is not CFF 1.x; CID-keyed CFF2 uses a different format')
	}
	hdr_size := int(table[2])
	if hdr_size < 4 || hdr_size > table.len {
		return error('cid cff: header size ${hdr_size} is outside a ${table.len}-byte table')
	}
	if num_glyphs < 1 {
		return error('cid cff: a font with ${num_glyphs} glyphs has no charset')
	}
	name_count, _, _, name_end := cff_index_info(table, hdr_size) or { return err }
	if name_count < 1 {
		return error('cid cff: the Name INDEX names no font')
	}
	top_at := name_end
	top_count, _, _, top_end := cff_index_info(table, top_at) or { return err }
	if top_count < 1 {
		return error('cid cff: the Top DICT INDEX is empty')
	}
	top_start, top_stop := cff_index_range(table, top_at, 0) or { return err }
	top := cid_parse_dict(table[top_start..top_stop]) or { return err }
	// ROS is the defining operator. A name-keyed CFF has none: refusing here
	// with its name is what keeps this reader from misreading the GID-ordered
	// INDEX of an ordinary OTF as CID-ordered.
	ros := cid_dict_find(top, cid_op_ros) or {
		return error('cid cff: not a CID-keyed font: ROS (12 30) is missing')
	}
	if ros.len != 3 {
		return error('cid cff: ROS has ${ros.len} values, not a registry, ordering and supplement')
	}
	if tst := cid_dict_find(top, cid_op_charset_type) {
		if tst.len != 1 {
			return error('cid cff: CharstringType names ${tst.len} values, not one')
		}
		if tst[0] != 2 {
			return error('cid cff: CharstringType ${tst[0]} is not Type 2')
		}
	}
	cs_args := cid_dict_find(top, cid_op_charstrings) or {
		return error('cid cff: the Top DICT has no CharStrings offset')
	}
	if cs_args.len != 1 {
		return error('cid cff: CharStrings names ${cs_args.len} values, not one offset')
	}
	cs_at := cs_args[0]
	ch_args := cid_dict_find(top, cid_op_charset) or {
		return error('cid cff: the Top DICT has no charset offset')
	}
	if ch_args.len != 1 {
		return error('cid cff: charset names ${ch_args.len} values, not one offset')
	}
	charset_at := ch_args[0]
	fd_args := cid_dict_find(top, cid_op_fd_array) or {
		return error('cid cff: not a CID-keyed font: FDArray (12 36) is missing')
	}
	if fd_args.len != 1 {
		return error('cid cff: FDArray names ${fd_args.len} values, not one offset')
	}
	fd_at := fd_args[0]
	sel_args := cid_dict_find(top, cid_op_fd_select) or {
		return error('cid cff: not a CID-keyed font: FDSelect (12 37) is missing')
	}
	if sel_args.len != 1 {
		return error('cid cff: FDSelect names ${sel_args.len} values, not one offset')
	}
	sel_at := sel_args[0]
	count_args := cid_dict_find(top, cid_op_cid_count) or {
		return error('cid cff: the Top DICT has no CIDCount (12 34)')
	}
	if count_args.len != 1 {
		return error('cid cff: CIDCount names ${count_args.len} values, not one')
	}
	cid_count := count_args[0]
	if cid_count < 1 {
		return error('cid cff: CIDCount ${cid_count} is not positive')
	}
	// The four leading INDEXes are sequential. The String and Global Subrs
	// bytes are carried verbatim by the rebuild; their ends locate where the
	// rewritten Top DICT INDEX will sit.
	str_at := top_end
	_, _, _, str_end := cff_index_info(table, str_at) or { return err }
	global_at := str_end
	_, _, _, global_end := cff_index_info(table, global_at) or { return err }
	// A CID font's CharStrings INDEX is CID-ordered, so it must have exactly
	// CIDCount entries. This is the check a GID-ordered reader would skip.
	if cs_at < 0 || cs_at >= table.len {
		return error('cid cff: CharStrings offset ${cs_at} is outside a ${table.len}-byte table')
	}
	cs_count, _, _, _ := cff_index_info(table, cs_at) or { return err }
	if cs_count != cid_count {
		return error('cid cff: CharStrings has ${cs_count} entries for CIDCount ${cid_count}')
	}
	// The charset is GID-indexed but its values are CIDs here, not SIDs. The
	// shared reader decodes the same u16 values; the name is the only thing
	// that differs between the two formats.
	if charset_at < 0 || charset_at >= table.len {
		return error('cid cff: charset offset ${charset_at} is outside a ${table.len}-byte table')
	}
	cid_by_gid := cff_charset_sids(table, charset_at, num_glyphs) or { return err }
	for gid, cid in cid_by_gid {
		if cid < 0 || cid >= cid_count {
			return error('cid cff: GID ${gid} names CID ${cid}, outside 0..${cid_count}')
		}
	}
	if fd_at < 0 || fd_at >= table.len {
		return error('cid cff: FDArray offset ${fd_at} is outside a ${table.len}-byte table')
	}
	fd_count, _, _, _ := cff_index_info(table, fd_at) or { return err }
	if fd_count < 1 {
		return error('cid cff: the FDArray INDEX is empty')
	}
	mut fd_off := []int{cap: fd_count}
	mut fd_len := []int{cap: fd_count}
	for i in 0 .. fd_count {
		start, stop := cff_index_range(table, fd_at, i) or { return err }
		entries := cid_parse_dict(table[start..stop]) or { return err }
		pv := cid_dict_find(entries, cid_op_private) or {
			return error('cid cff: Font DICT ${i} has no Private entry')
		}
		if pv.len != 2 {
			return error('cid cff: Font DICT ${i} Private names ${pv.len} values, not a size and an offset')
		}
		plen := pv[0]
		poff := pv[1]
		if plen < 0 || poff < 0 || poff + plen > table.len {
			return error('cid cff: Font DICT ${i} Private at ${poff}+${plen} is outside a ${table.len}-byte table')
		}
		fd_off << poff
		fd_len << plen
	}
	if sel_at < 0 || sel_at >= table.len {
		return error('cid cff: FDSelect offset ${sel_at} is outside a ${table.len}-byte table')
	}
	sel_format, fd_by_gid := cid_read_fdselect(table, sel_at, num_glyphs) or { return err }
	for gid, fd in fd_by_gid {
		if fd < 0 || fd >= fd_count {
			return error('cid cff: GID ${gid} selects FD ${fd}, outside 0..${fd_count}')
		}
	}
	return CidCff{
		table:            table
		header_size:      hdr_size
		name_at:          hdr_size
		name_end:         name_end
		top_at:           top_at
		top_end:          top_end
		str_at:           str_at
		str_end:          str_end
		global_at:        global_at
		global_end:       global_end
		charstrings_at:   cs_at
		charset_at:       charset_at
		fd_array_at:      fd_at
		fd_select_at:     sel_at
		fd_select_format: sel_format
		fd_count:         fd_count
		cid_count:        cid_count
		registry_sid:     ros[0]
		ordering_sid:     ros[1]
		supplement:       ros[2]
		cid_by_gid:       cid_by_gid
		fd_by_gid:        fd_by_gid
		fd_private_off:   fd_off
		fd_private_len:   fd_len
	}
}

// cid_charstring_raw answers one CID's Type 2 bytes. The INDEX is CID-ordered,
// which is the whole difference from font.Cff.charstring_raw.
pub fn (c &CidCff) charstring_raw(cid int) ![]u8 {
	if cid < 0 || cid >= c.cid_count {
		return error('cid cff: CID ${cid} is outside 0..${c.cid_count}')
	}
	start, stop := cff_index_range(c.table, c.charstrings_at, cid) or { return err }
	return c.table[start..stop]
}

// cid_is_font reports whether an sfnt's CFF table is CID-keyed, for callers
// that need to route between the name-keyed and CID paths.
pub fn cid_is_font(f &shape.Font) bool {
	if !f.has_table('CFF ') {
		return false
	}
	data := f.data()
	spans := spans_of(f)
	span := spans['CFF ']
	table := data[span.offset..imin(span.offset + span.length, data.len)]
	// parse_cid_cff refuses a name-keyed CFF at the ROS operator, so a
	// successful parse is the CID answer. The newer compiler in CI will not
	// let an `or { return false }` stand in for a value of the struct type.
	_ = parse_cid_cff(table, f.num_glyphs()) or { return false }
	return true
}

// ---------------------------------------------------------------- FDSelect

// cid_read_fdselect decodes format 0 or format 3 into one FD per GID. Format 4
// is CFF2-only and is refused by name rather than read as a CFF1 table. The
// format-3 walk checks the first range, the sentry at nGlyphs, and that the
// ranges strictly increase: an unsorted or truncated tree would silently
// assign the wrong FD to whole blocks of glyphs.
fn cid_read_fdselect(table []u8, at int, n_glyphs int) !(int, []int) {
	format := int(table[at])
	if format == 0 {
		if at + 1 + n_glyphs > table.len {
			return error('cid cff: FDSelect format 0 needs ${n_glyphs} bytes but the table ends at ${table.len}')
		}
		mut out := []int{len: n_glyphs}
		for gid in 0 .. n_glyphs {
			out[gid] = int(table[at + 1 + gid])
		}
		return format, out
	}
	if format == 3 {
		if at + 3 > table.len {
			return error('cid cff: FDSelect format 3 header runs past a ${table.len}-byte table')
		}
		n_ranges := be16(table, at + 1)
		if n_ranges < 1 {
			return error('cid cff: FDSelect format 3 has no ranges')
		}
		if at + 3 + n_ranges * 3 + 2 > table.len {
			return error('cid cff: FDSelect format 3 ranges run past a ${table.len}-byte table')
		}
		mut out := []int{len: n_glyphs}
		mut prev_first := 0
		mut cur_fd := 0
		for r in 0 .. n_ranges {
			rec := at + 3 + r * 3
			first := be16(table, rec)
			fd := int(table[rec + 2])
			if r == 0 {
				if first != 0 {
					return error('cid cff: FDSelect format 3 first range starts at GID ${first}, not 0')
				}
			} else {
				if first <= prev_first || first > n_glyphs {
					return error('cid cff: FDSelect format 3 range starts at GID ${first} after ${prev_first}')
				}
				for gid in prev_first .. first {
					out[gid] = cur_fd
				}
			}
			prev_first = first
			cur_fd = fd
		}
		sentinel := be16(table, at + 3 + n_ranges * 3)
		if sentinel != n_glyphs {
			return error('cid cff: FDSelect format 3 sentinel is GID ${sentinel}, not ${n_glyphs}')
		}
		for gid in prev_first .. n_glyphs {
			out[gid] = cur_fd
		}
		return format, out
	}
	return error('cid cff: FDSelect format ${format} is not 0 or 3; format 4 needs CFF2')
}

// ---------------------------------------------------------------- DICT

// cid_parse_dict reads DICT integers and skips reals. Only offsets and counts
// are read, so a real can be skipped by walking its nibbles to the terminator
// instead of decoding a value nobody uses.
fn cid_parse_dict(data []u8) ![]CidDictEntry {
	mut out := []CidDictEntry{}
	mut args := []int{}
	mut i := 0
	for i < data.len {
		b := int(data[i])
		i++
		if b == 12 {
			if i >= data.len {
				return error('cid cff: truncated DICT escape operator')
			}
			op := 1200 + int(data[i])
			i++
			out << CidDictEntry{ op: op, args: args }
			args = []int{}
		} else if b >= 32 && b <= 246 {
			args << b - 139
		} else if b >= 247 && b <= 250 {
			if i >= data.len {
				return error('cid cff: truncated DICT number')
			}
			args << (b - 247) * 256 + int(data[i]) + 108
			i++
		} else if b >= 251 && b <= 254 {
			if i >= data.len {
				return error('cid cff: truncated DICT number')
			}
			args << -(b - 251) * 256 - int(data[i]) - 108
			i++
		} else if b == 28 {
			if i + 2 > data.len {
				return error('cid cff: truncated DICT number')
			}
			mut v := be16(data, i)
			if v >= 0x8000 {
				v -= 0x10000
			}
			args << v
			i += 2
		} else if b == 29 {
			if i + 4 > data.len {
				return error('cid cff: truncated DICT number')
			}
			v64 := be32(data, i)
			mut v := int(v64)
			if v64 >= i64(0x80000000) {
				v = int(v64 - i64(0x100000000))
			}
			args << v
			i += 4
		} else if b == 30 {
			i = cid_skip_real(data, i) or { return err }
		} else if b <= 31 {
			out << CidDictEntry{ op: b, args: args }
			args = []int{}
		} else {
			return error('cid cff: reserved DICT operator ${b}')
		}
	}
	return out
}

// cid_skip_real walks one nibble-encoded real to its terminating nibble.
fn cid_skip_real(data []u8, at int) !int {
	mut i := at
	for {
		if i >= data.len {
			return error('cid cff: truncated DICT real')
		}
		b := int(data[i])
		i++
		for n in 0 .. 2 {
			nib := if n == 0 { (b >> 4) & 0xf } else { b & 0xf }
			if nib == 0xf {
				return i
			}
			if nib == 0xd {
				return error('cid cff: reserved nibble 0xd in a DICT real')
			}
		}
	}
}

fn cid_dict_find(entries []CidDictEntry, op int) ?[]int {
	for e in entries {
		if e.op == op {
			return e.args
		}
	}
	return none
}

// cid_wide_ops are the operators whose values are offsets rewritten by this
// rebuild. They are encoded in a fixed five-byte DICT form, so the Top DICT
// and FDArray lengths cannot change when the offsets change: no fixed-point
// loop, and no chance of an offset drifting between passes. Every other value
// (FontBBox has negative numbers) keeps the shared shortest DICT encoding.
const cid_wide_ops = [
	cid_op_charset
	cid_op_charstrings
	cid_op_private
	cid_op_cid_count
	cid_op_fd_array
	cid_op_fd_select
]

fn cid_encode_dict(entries []CidDictEntry) ![]u8 {
	mut out := []u8{cap: entries.len * 8}
	for e in entries {
		for v in e.args {
			if e.op in cid_wide_ops {
				if v < 0 {
					return error('cid cff: a negative value ${v} cannot be a rewritten offset')
				}
				out << u8(29)
				out << u8((v >> 24) & 0xff)
				out << u8((v >> 16) & 0xff)
				out << u8((v >> 8) & 0xff)
				out << u8(v & 0xff)
			} else {
				out << cff_encode_dict_int(v)
			}
		}
		if e.op >= 1200 {
			out << u8(12)
			out << u8(e.op - 1200)
		} else {
			out << u8(e.op)
		}
	}
	return out
}

// ---------------------------------------------------------------- subsetting

// subset_cid_font keeps the named CIDs and rebuilds the font around them.
// CID 0 (.notdef) is always kept, for the same reason the other subsetters
// keep GID 0. CIDs outside the font are ignored rather than failing: a caller
// asking for CID 9999 of a 100-CID font is asking for no glyph, not corrupting
// one.
pub fn subset_cid_font(f &shape.Font, keep_cids []u16) !CidSubset {
	src := cid_carrier(f) or { return err }
	mut keep := []bool{len: src.cid_count}
	for cid in keep_cids {
		if int(cid) < keep.len {
			keep[int(cid)] = true
		}
	}
	keep[0] = true
	return cid_rebuild(f, src, keep)
}

// subset_cid_with_keep rebuilds around an explicit CID mask. The break-fix
// half of the API: dropping a kept CID here must change what fontTools
// decompiles from the rebuilt file, which is what proves the mask is load-bearing.
pub fn subset_cid_with_keep(f &shape.Font, keep []bool) !CidSubset {
	src := cid_carrier(f) or { return err }
	if keep.len != src.cid_count {
		return error('cid subset: keep holds ${keep.len} flags for ${src.cid_count} CIDs')
	}
	if !keep[0] {
		return error('cid subset: CID 0 (.notdef) must be kept')
	}
	return cid_rebuild(f, src, keep.clone())
}

// cid_carrier parses the CFF table of a loaded face, or refuses with a reason.
fn cid_carrier(f &shape.Font) !CidCff {
	if !f.has_table('CFF ') {
		return error('cid subset: the font has no CFF table')
	}
	if f.has_table('CFF2') || f.outlines() == 'CFF2' {
		return error('cid subset: CFF2 outlines need a CFF2 rebuild, not a CID-keyed CFF1 one')
	}
	data := f.data()
	spans := spans_of(f)
	span := spans['CFF ']
	table := data[span.offset..imin(span.offset + span.length, data.len)]
	return parse_cid_cff(table, f.num_glyphs())
}

// cid_top_with_offsets replaces the operators whose addresses move. Passing
// zeroes first measures the INDEX; passing the real addresses then writes it.
fn cid_top_with_offsets(top []CidDictEntry, charset_at int, fdselect_at int, strings_at int, fdarray_at int, cid_count int, private_len int, private_at int, has_private bool) []CidDictEntry {
	mut out := []CidDictEntry{cap: top.len}
	for e in top {
		if e.op == cid_op_charset {
			out << CidDictEntry{ op: cid_op_charset, args: [charset_at] }
		} else if e.op == cid_op_charstrings {
			out << CidDictEntry{ op: cid_op_charstrings, args: [strings_at] }
		} else if e.op == cid_op_fd_array {
			out << CidDictEntry{ op: cid_op_fd_array, args: [fdarray_at] }
		} else if e.op == cid_op_fd_select {
			out << CidDictEntry{ op: cid_op_fd_select, args: [fdselect_at] }
		} else if e.op == cid_op_cid_count {
			out << CidDictEntry{ op: cid_op_cid_count, args: [cid_count] }
		} else if e.op == cid_op_private && has_private {
			out << CidDictEntry{ op: cid_op_private, args: [private_len, private_at] }
		} else {
			out << e
		}
	}
	return out
}

// cid_rebuild writes the new CFF table, verifies it parses back consistently,
// then assembles the sfnt through font.Builder.
fn cid_rebuild(f &shape.Font, src CidCff, keep []bool) !CidSubset {
	// CIDs are preserved, the way the other subsetters preserve GIDs: the
	// CharStrings INDEX still has one entry per CID, and a dropped CID becomes
	// one endchar rather than renumbering its neighbours. Renumbering would
	// make CIDCount differ from the glyph count, and CID-keyed CFF1 readers
	// (fontTools included) derive the charset and format-0 FDSelect lengths
	// from that count — a compacted subset would decompile as a different
	// font rather than a smaller one.
	mut cid_map := []int{len: src.cid_count}
	mut entries := [][]u8{len: src.cid_count}
	for cid in 0 .. src.cid_count {
		if keep[cid] {
			cid_map[cid] = cid
			entries[cid] = src.charstring_raw(cid) or { return err }
		} else {
			cid_map[cid] = -1
			entries[cid] = [u8(14)]
		}
	}
	new_count := src.cid_count
	new_strings := cff_build_index(entries)
	// The charset values are CIDs, unchanged: every GID still names the CID it
	// named in the source. Only the wrapper is rewritten, as format 0.
	mut new_charset := []u8{cap: 1 + (src.cid_by_gid.len - 1) * 2}
	new_charset << u8(0)
	for gid in 1 .. src.cid_by_gid.len {
		cid := src.cid_by_gid[gid]
		new_charset << u8((cid >> 8) & 0xff)
		new_charset << u8(cid & 0xff)
	}
	// FDSelect stays GID-indexed and the FDArray is carried whole, so the FD
	// per GID is unchanged. Format 0 is rewritten explicitly rather than
	// copied: the format-3 trie of the carrier would still be valid, but a
	// rebuilt table should state its own mapping in the simplest form.
	if src.fd_count > 255 {
		return error('cid subset: FDArray has ${src.fd_count} FDs, past the 256 a format-0 FDSelect can name')
	}
	mut new_fdselect := []u8{cap: 1 + src.fd_by_gid.len}
	new_fdselect << u8(0)
	for gid, fd in src.fd_by_gid {
		new_fdselect << u8(fd)
	}
	// Private blocks: the Private DICT followed, at its original relative
	// offset, by its Local Subrs INDEX. Keeping the relative offset means no
	// callsubr operand changes and no bias drifts.
	mut fd_blocks := [][]u8{cap: src.fd_count}
	for i in 0 .. src.fd_count {
		fd_blocks << cid_private_block(src.table, src.fd_private_off[i], src.fd_private_len[i]) or { return err }
	}
	mut top_private_block := []u8{}
	mut top_has_private := false
	top_start, top_stop := cid_top_range(src) or { return err }
	if pv := cid_dict_find(cid_parse_dict(src.table[top_start..top_stop]) or { return err }, cid_op_private) {
		if pv.len != 2 {
			return error('cid subset: Top DICT Private names ${pv.len} values, not a size and an offset')
		}
		top_private_block = cid_private_block(src.table, pv[1], pv[0]) or { return err }
		top_has_private = true
	}
	// Rebuild the FDArray Font DICTs with their new Private offsets. Encoding
	// is fixed-width, so one pass gives the final INDEX length.
	mut fd_dicts := [][]u8{cap: src.fd_count}
	for i in 0 .. src.fd_count {
		start, stop := cff_index_range(src.table, src.fd_array_at, i) or { return err }
		fd_entries := cid_parse_dict(src.table[start..stop]) or { return err }
		mut updated := []CidDictEntry{cap: fd_entries.len}
		for e in fd_entries {
			if e.op == cid_op_private {
				updated << CidDictEntry{
					op:   cid_op_private
					args: [src.fd_private_len[i], 0]
				}
			} else {
				updated << e
			}
		}
		fd_dicts << cid_encode_dict(updated) or { return err }
	}
	fdarray_len_guess := cff_build_index(fd_dicts).len
	// Layout: leading INDEXes, Top DICT INDEX, then the four blocks the Top
	// DICT points at, the FDArray, and the Private blocks behind it.
	base_len := src.header_size + (src.name_end - src.name_at) + (src.str_end - src.str_at) + (src.global_end - src.global_at)
	top_entries := cid_parse_dict(src.table[top_start..top_stop]) or { return err }
	guess_top := cid_top_with_offsets(top_entries, 0, 0, 0, 0, 0, 0, 0, false)
	top_index_guess := cff_build_index([cid_encode_dict(guess_top) or { return err }]).len
	charset_at := base_len + top_index_guess
	fdselect_at := charset_at + new_charset.len
	strings_at := fdselect_at + new_fdselect.len
	fdarray_at := strings_at + new_strings.len
	mut priv_at := []int{cap: src.fd_count}
	mut cursor := fdarray_at + fdarray_len_guess
	for i in 0 .. src.fd_count {
		priv_at << cursor
		cursor += fd_blocks[i].len
	}
	top_private_at := cursor
	if top_has_private {
		cursor += top_private_block.len
	}
	// Now the real Top DICT and FDArray, with the offsets just computed.
	new_top := cid_top_with_offsets(top_entries, charset_at, fdselect_at, strings_at, fdarray_at, new_count, top_private_block.len, top_private_at, top_has_private)
	top_bytes := cid_encode_dict(new_top) or { return err }
	top_index := cff_build_index([top_bytes])
	if top_index.len != top_index_guess {
		return error('cid subset: the Top DICT INDEX changed size while offsets were written')
	}
	mut final_fd_dicts := [][]u8{cap: src.fd_count}
	for i in 0 .. src.fd_count {
		start, stop := cff_index_range(src.table, src.fd_array_at, i) or { return err }
		fd_entries := cid_parse_dict(src.table[start..stop]) or { return err }
		mut updated := []CidDictEntry{cap: fd_entries.len}
		for e in fd_entries {
			if e.op == cid_op_private {
				updated << CidDictEntry{
					op:   cid_op_private
					args: [src.fd_private_len[i], priv_at[i]]
				}
			} else {
				updated << e
			}
		}
		final_fd_dicts << cid_encode_dict(updated) or { return err }
	}
	fdarray_index := cff_build_index(final_fd_dicts)
	if fdarray_index.len != fdarray_len_guess {
		return error('cid subset: the FDArray INDEX changed size while Private offsets were written')
	}
	mut out := []u8{cap: cursor}
	for i in 0 .. src.header_size {
		out << src.table[i]
	}
	for i in src.name_at .. src.name_end {
		out << src.table[i]
	}
	for b in top_index {
		out << b
	}
	for i in src.str_at .. src.str_end {
		out << src.table[i]
	}
	for i in src.global_at .. src.global_end {
		out << src.table[i]
	}
	for b in new_charset {
		out << b
	}
	for b in new_fdselect {
		out << b
	}
	for b in new_strings {
		out << b
	}
	for b in fdarray_index {
		out << b
	}
	for block in fd_blocks {
		for b in block {
			out << b
		}
	}
	for b in top_private_block {
		out << b
	}
	// Self-check before an sfnt is built: an offset mistake here would still
	// load as a font but would hand fontTools the wrong glyph. Refuse instead.
	verify := parse_cid_cff(out, src.cid_by_gid.len) or { return err }
	if verify.cid_count != new_count || verify.fd_count != src.fd_count {
		return error('cid subset: the rebuilt table has ${verify.cid_count} CIDs / ${verify.fd_count} FDs, expected ${new_count} / ${src.fd_count}')
	}
	if verify.registry_sid != src.registry_sid || verify.ordering_sid != src.ordering_sid || verify.supplement != src.supplement {
		return error('cid subset: the rebuilt ROS does not match the source')
	}
	for gid, cid in verify.cid_by_gid {
		if cid >= new_count {
			return error('cid subset: rebuilt GID ${gid} names CID ${cid}, outside ${new_count}')
		}
	}
	for gid, fd in verify.fd_by_gid {
		if fd != src.fd_by_gid[gid] {
			return error('cid subset: rebuilt GID ${gid} selects FD ${fd}, not ${src.fd_by_gid[gid]}')
		}
	}
	bytes := cid_build_sfnt(f, out) or { return err }
	mut glyph_keep := []bool{len: src.cid_by_gid.len}
	for gid, cid in src.cid_by_gid {
		glyph_keep[gid] = keep[cid]
	}
	mut sizes := map[string]int{}
	sfnt := font.parse_sfnt(bytes) or { return err }
	for tag, rec in sfnt.tables {
		sizes[tag] = rec.length
	}
	return CidSubset{
		bytes:            bytes
		sizes:            sizes
		cid_keep:         keep.clone()
		cid_map:          cid_map
		glyph_keep:       glyph_keep
		cid_count:        new_count
		fd_count:         src.fd_count
		fd_select_format: verify.fd_select_format
	}
}

// cid_top_range returns the raw Top DICT bytes' bounds.
fn cid_top_range(src CidCff) !(int, int) {
	return cff_index_range(src.table, src.top_at, 0)
}

// cid_private_block copies a Private DICT and the Local Subrs it names, at the
// same offset from the start of the Private DICT. A callsubr operand and its
// bias then mean exactly what they meant in the source font.
fn cid_private_block(table []u8, off int, len int) ![]u8 {
	if off < 0 || len < 0 || off + len > table.len {
		return error('cid cff: Private at ${off}+${len} is outside a ${table.len}-byte table')
	}
	mut block := []u8{cap: len}
	for i in off .. off + len {
		block << table[i]
	}
	entries := cid_parse_dict(table[off..off + len]) or { return err }
	if sub := cid_dict_find(entries, cid_op_local_subrs) {
		if sub.len != 1 {
			return error('cid cff: Local Subrs names ${sub.len} values, not one offset')
		}
		rel := sub[0]
		// rel == len means the subrs start immediately after the DICT, which
		// is exactly how fontTools writes it in the generated carrier.
		if rel < 0 || rel > len {
			return error('cid cff: Local Subrs offset ${rel} lies inside a ${len}-byte Private DICT')
		}
		at := off + rel
		if at < 0 || at >= table.len {
			return error('cid cff: Local Subrs offset ${rel} is outside a ${table.len}-byte table')
		}
		_, _, _, sub_end := cff_index_info(table, at) or { return err }
		for block.len < rel {
			block << u8(0)
		}
		for i in at .. sub_end {
			block << table[i]
		}
	}
	return block
}

// cid_build_sfnt assembles the subset through font.Builder. Every table but
// CFF is copied byte for byte, so the directory union and the canonical layout
// (sorted tags, recomputed search fields and checksums, patched head) are the
// builder's, not a second implementation here.
fn cid_build_sfnt(f &shape.Font, new_cff []u8) ![]u8 {
	data := f.data()
	sfnt := font.parse_sfnt(data) or { return err }
	spans := spans_of(f)
	mut builder := font.new_builder(sfnt.sfnt_version)
	for tag, span in spans {
		if tag == 'CFF ' {
			continue
		}
		raw := data[span.offset..imin(span.offset + span.length, data.len)]
		builder.set(tag, raw) or { return err }
	}
	builder.set('CFF ', new_cff) or { return err }
	return builder.build()
}

// ---------------------------------------------------------------- merge

// merge_cid_fonts is the merge_fonts directory union with an explicit CID
// contract: each input's CFF table must parse as CID-keyed, and the two sfnt
// versions must agree. Tables unique to an input are carried as-is; a shared
// tag must carry identical bytes, with head's derived adjustment excluded by
// parse_merge_input. The output is assembled by font.Builder.
//
// It deliberately does not renumber CIDs or rewrite any table body: two CID
// subsets with different CharStrings hold different CFF bytes, so they are a
// conflict and are refused, not guessed between.
pub fn merge_cid_fonts(a []u8, b []u8) ![]u8 {
	fa := parse_merge_input(a, 'a') or { return err }
	fb := parse_merge_input(b, 'b') or { return err }
	check_outline_conflict(fa, fb) or { return err }
	if fa.version != fb.version {
		return error('cid merge: sfnt version mismatch (a=0x${fa.version:08x}, b=0x${fb.version:08x})')
	}
	mut found := false
	for input in [fa, fb] {
		if table := cid_merge_table(input, 'CFF ') {
			glyphs := cid_merge_glyph_count(input) or { return err }
			c := parse_cid_cff(table.bytes, glyphs) or {
				return error('cid merge: a CFF table is not CID-keyed: ${err.msg()}')
			}
			if c.cid_count < 1 {
				return error('cid merge: a CFF table has no CIDs')
			}
			found = true
		}
	}
	if !found {
		return error('cid merge: neither input has a CID-keyed CFF table; use subset.merge_fonts for name-keyed faces')
	}
	mut chosen := map[string][]u8{}
	for t in fa.tables {
		chosen[t.tag] = t.bytes
	}
	for t in fb.tables {
		if previous := chosen[t.tag] {
			if !merge_bytes_equal(previous, t.bytes) {
				return error('cid merge: conflicting table ${t.tag} has different bytes in a and b; refusing rather than guessing a winner')
			}
			continue
		}
		chosen[t.tag] = t.bytes
	}
	mut builder := font.new_builder(fa.version)
	for tag, bytes in chosen {
		builder.set(tag, bytes) or { return err }
	}
	return builder.build()
}

fn cid_merge_table(input MergeInput, tag string) ?MergeTable {
	for t in input.tables {
		if t.tag == tag {
			return t
		}
	}
	return none
}

fn cid_merge_glyph_count(input MergeInput) !int {
	mp := cid_merge_table(input, 'maxp') or {
		return error('cid merge: an input has no maxp table, so FDSelect cannot be bounds-checked')
	}
	if mp.bytes.len < 6 {
		return error('cid merge: maxp is ${mp.bytes.len} bytes, too short for numGlyphs')
	}
	return int(be16(mp.bytes, 4))
}
