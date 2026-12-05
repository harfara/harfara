module harfara

import harfara.shape
import harfara.layout
import harfara.font
import os

// Tests for opt-in legacy `kern` support (the pre-OpenType kerning table).
//
// No corpus font carries a `kern` table (all thirty shape from GPOS alone),
// so there is no real font to pin against the way the cursive tests pin
// Nastaliq. What is pinned instead is three separate things, each checking
// the others: the parser against hand-built tables in the
// gpos_cursive_test.v bytes_of tradition; the load path by grafting a
// hand-built table onto a real font's own bytes; and the merge rule by
// shaping that grafted font with the flag off and on.
//
// The merge rule under test is GPOS-first: a pair GPOS kerns keeps its GPOS
// value with the flag on, and the legacy table fills only the pairs GPOS
// leaves alone (or every pair of a font with no GPOS at all). That priority
// is the specified rule; what is measured is the other half, that HarfBuzz
// applies the legacy value where GPOS is pair-silent (Arial AV/To, checked
// dev-side against uharfbuzz: advances equal hmtx plus the kern value).

// kwords packs ints as big-endian 16-bit words: every number in the tables
// below is one word, and a negative FWORD value keeps its two's complement
// through the mask.
fn kwords(words []int) []u8 {
	mut b := []u8{len: words.len * 2}
	for i, w in words {
		b[i * 2] = u8((w >> 8) & 0xff)
		b[i * 2 + 1] = u8(w & 0xff)
	}
	return b
}

// kern_subtable builds one Microsoft format-0 subtable for pairs of
// [left, right, value], with the binary-search accelerator filled in the
// way a real font writes it (the parser ignores those three words and reads
// straight through them).
fn kern_subtable(coverage int, pairs [][]int) []u8 {
	n := pairs.len
	mut hi := 1
	for hi * 2 <= n {
		hi *= 2
	}
	mut es := 0
	mut q := hi
	for q > 1 {
		q /= 2
		es++
	}
	mut w := [0, 0, coverage, n, hi * 6, es, n * 6 - hi * 6]
	for p in pairs {
		w << p[0]
		w << p[1]
		w << p[2]
	}
	w[1] = 14 + 6 * n
	return kwords(w)
}

// kern_table wraps subtables in a version-0 `kern` header.
fn kern_table(subtables [][]u8) []u8 {
	mut out := kwords([0, subtables.len])
	for s in subtables {
		out << s
	}
	return out
}

// kern_two_pairs is the shared fixture: (10, 20) tightens by 50, (20, 30)
// opens by 40.
fn kern_two_pairs() []u8 {
	return kern_table([kern_subtable(0x0001, [[10, 20, -50], [20, 30, 40]])])
}

fn test_legacy_kern_parses_format_zero() {
	t := font.new_kern(kern_two_pairs()) or { panic('a format-0 table was refused') }
	assert t.pairs.len == 2, 'two pairs, got ${t.pairs.len}'
	assert t.offset_for(10, 20) or { panic('no value for (10, 20)') } == -50
	assert t.offset_for(20, 30) or { panic('no value for (20, 30)') } == 40
	assert t.offset_for(10, 30) == none, 'an unnamed pair is none, not zero'
	assert t.offset_for(20, 20) == none, 'a self pair is none'
	assert t.offset_for(0, 0) == none, 'glyph zero is none'
}

fn test_legacy_kern_sorts_file_order_out() {
	// Pairs arrive (20, 30) first; lookup still finds both, and the-first-
	// wins rule is about subtables, not file order within one.
	t := font.new_kern(kern_table([kern_subtable(0x0001, [[20, 30, 40], [10, 20, -50]])])) or {
		panic('an unsorted pair list was refused')
	}
	assert t.offset_for(10, 20) or { panic('no value') } == -50
	assert t.offset_for(20, 30) or { panic('no value') } == 40
}

fn test_legacy_kern_first_subtable_wins_duplicates() {
	first := kern_subtable(0x0001, [[10, 20, -50]])
	second := kern_subtable(0x0001, [[10, 20, -60], [20, 30, 40]])
	t := font.new_kern(kern_table([first, second])) or { panic('two subtables were refused') }
	assert t.pairs.len == 2, 'the duplicate collapses, got ${t.pairs.len}'
	assert t.offset_for(10, 20) or { panic('no value') } == -50
	assert t.offset_for(20, 30) or { panic('no value') } == 40
}

fn test_legacy_kern_refuses_what_it_does_not_read() {
	// A table version it does not speak (Apple's 1.0 layout).
	assert font.new_kern(kwords([1, 1, 0, 6, 0x0001])) == none, 'version 1 is refused'
	// An empty table and a header with no subtables.
	assert font.new_kern([]u8{}) == none, 'empty is none'
	assert font.new_kern(kwords([0, 0])) == none, 'no subtables is none'
	// A sole subtable that names nothing usable: vertical, minimum,
	// cross-stream, Apple's override bit, and a format it does not read.
	for coverage in [0x0000, 0x0002, 0x0004, 0x0008, 0x0101, 0x0201] {
		raw := kern_table([kern_subtable(coverage, [[10, 20, -50]])])
		assert font.new_kern(raw) == none, 'coverage ${coverage} is refused'
	}
	// A subtable version it does not speak.
	mut bad := kern_two_pairs().clone()
	bad[2] = 1
	assert font.new_kern(bad) == none, 'subtable version 1 is refused'
	// A format-0 subtable with no pairs is an empty promise, not a table.
	assert font.new_kern(kern_table([kern_subtable(0x0001, [])])) == none, 'no pairs is none'
	// Truncations: cut mid-pair, a length that runs past the table, a pair
	// count that overruns its own subtable, and a length too short to hold
	// the fixed part.
	full := kern_two_pairs()
	assert font.new_kern(full[..full.len - 3]) == none, 'a cut pair is refused'
	mut long := full.clone()
	long[3] = long[3] + 20
	assert font.new_kern(long) == none, 'an overrunning length is refused'
	mut many := full.clone()
	many[5] = 9
	assert font.new_kern(many) == none, 'an overrunning pair count is refused'
	mut short := full.clone()
	short[3] = 10
	assert font.new_kern(short) == none, 'a short length is refused'
}

// graft_kern returns raw with kern_bytes appended as a `kern` table: the
// directory is rebuilt with one more entry and every old table's bytes are
// copied verbatim under recomputed file-absolute offsets. Checksums are
// zeroed and tables 4-aligned; the parser reads neither.
//
// Grafting is what lets a real font stand in for the kern-only sample the
// corpus does not carry: no corpus font has a `kern` table, and committing
// a binary for one test would violate the no-committed-artifacts rule, so
// the table travels as code instead.
fn graft_kern(raw []u8, kern_bytes []u8) []u8 {
	n := (int(raw[4]) << 8) | int(raw[5])
	mut tags := [][]u8{}
	mut datas := [][]u8{}
	for i in 0 .. n {
		at := 12 + i * 16
		tag := raw[at..at + 4].clone()
		off := (int(raw[at + 8]) << 24) | (int(raw[at + 9]) << 16) | (int(raw[at + 10]) << 8) | int(raw[at + 11])
		length := (int(raw[at + 12]) << 24) | (int(raw[at + 13]) << 16) | (int(raw[at + 14]) << 8) | int(raw[at + 15])
		end := if off + length <= raw.len { off + length } else { raw.len }
		tags << tag
		datas << (if off < end { raw[off..end].clone() } else { []u8{} })
	}
	tags << 'kern'.bytes()
	datas << kern_bytes.clone()
	// Pass one lays the tables out: every offset is computed before any byte
	// of the directory is written, because entries name file-absolute offsets
	// and the directory itself occupies the head of the file.
	mut offs := []int{}
	mut at := 12 + 16 * (n + 1)
	for data in datas {
		at += (4 - at % 4) % 4
		offs << at
		at += data.len
	}
	// Pass two writes the header and the whole directory.
	mut out := []u8{}
	out << raw[0..4]
	m := n + 1
	out << u8((m >> 8) & 0xff)
	out << u8(m & 0xff)
	mut hi := 1
	for hi * 2 <= m {
		hi *= 2
	}
	mut es := 0
	mut qq := hi
	for qq > 1 {
		qq /= 2
		es++
	}
	for v in [hi * 16, es, m * 16 - hi * 16] {
		out << u8((v >> 8) & 0xff)
		out << u8(v & 0xff)
	}
	for i, tag in tags {
		out << tag
		for _ in 0 .. 4 {
			out << u8(0)
		}
		o := offs[i]
		out << u8((o >> 24) & 0xff)
		out << u8((o >> 16) & 0xff)
		out << u8((o >> 8) & 0xff)
		out << u8(o & 0xff)
		l := datas[i].len
		out << u8(0)
		out << u8(0)
		out << u8((l >> 8) & 0xff)
		out << u8(l & 0xff)
	}
	// Pass three writes the tables under the offsets pass one promised.
	for i, data in datas {
		for _ in 0 .. (4 - out.len % 4) % 4 {
			out << u8(0)
		}
		assert out.len == offs[i], 'the data lands where its entry says'
		out << data
	}
	return out
}

// legacy_test_font loads DoulosSIL with kern_bytes grafted on: DoulosSIL's
// GPOS carries no pair lookups at all (types 4, 3 and 6 only), so every
// legacy pair is a gap GPOS leaves, whatever the flag.
fn legacy_test_font(kern_bytes []u8) &shape.Font {
	raw := os.read_bytes(os.join_path('testdata', 'fonts', 'DoulosSIL-Regular.ttf')) or {
		panic('cannot read DoulosSIL-Regular.ttf: ${err}')
	}
	return shape.load_font_bytes(graft_kern(raw, kern_bytes)) or {
		panic('the grafted font does not load: ${err}')
	}
}

fn legacy_doulos_pair() (u16, u16) {
	f := shape.load_font_file(os.join_path('testdata', 'fonts', 'DoulosSIL-Regular.ttf')) or {
		panic(err)
	}
	return f.glyph_index(`A`), f.glyph_index(`V`)
}

// legacy_shape lays the text out at one design unit per pixel, so advances
// read back as whole design units and the assertions below need no epsilon.
fn legacy_shape(f &shape.Font, text string, enabled bool) layout.Line {
	ctx := shape.new_context()
	fs := shape.new_font_set_of(f)
	em := f64(f.units_per_em())
	mut opts := layout.LayoutOptions{}
	opts.legacy_kern.use_legacy_kern = enabled
	return layout.layout_paragraph_with(ctx, text.runes(), .ltr, fs, em, &opts)
}

fn test_legacy_kern_off_by_default() {
	// A font with no `kern` table anywhere draws the same with the flag on
	// as with it off: the flag without a table is a no-op, and the table
	// is absent from every corpus font, DoulosSIL included.
	f := shape.load_font_file(os.join_path('testdata', 'fonts', 'DoulosSIL-Regular.ttf')) or {
		panic(err)
	}
	assert !f.has_legacy_kern(), 'no corpus font carries a kern table'
	assert f.legacy_kern_offset(f.glyph_index(`A`), f.glyph_index(`V`)) == none, 'no table means no pair'
	off := legacy_shape(f, 'AV', false)
	on := legacy_shape(f, 'AV', true)
	assert on.glyphs.len == off.glyphs.len, 'same glyphs'
	for i in 0 .. on.glyphs.len {
		assert on.glyphs[i].gid == off.glyphs[i].gid, 'gid ${i}'
		assert on.glyphs[i].advance == off.glyphs[i].advance, 'advance ${i}'
		assert on.glyphs[i].x == off.glyphs[i].x, 'x ${i}'
		assert on.glyphs[i].y == off.glyphs[i].y, 'y ${i}'
	}
}

fn test_legacy_kern_kern_only_font() {
	// The closest the corpus comes to a kern-only font: DoulosSIL grafted
	// with a kern table and its GPOS stripped, so the legacy pairs are the
	// only kerning the line can possibly apply.
	ga, gv := legacy_doulos_pair()
	raw_kern := kern_table([kern_subtable(0x0001, [[int(ga), int(gv), -100], [int(gv), int(ga),
		-70]])])
	mut f := legacy_test_font(raw_kern)
	assert f.has_legacy_kern(), 'the grafted table parses'
	assert f.legacy_kern_offset(ga, gv) or { panic('no value') } == -100
	assert f.legacy_kern_offset(gv, ga) or { panic('no value') } == -70
	assert f.legacy_kern_offset(ga, ga) == none, 'an unnamed pair is none'
	f.face.gpos = none
	off := legacy_shape(f, 'AV', false)
	on := legacy_shape(f, 'AV', true)
	em := f64(f.units_per_em())
	nat_a := f64(f.face.glyph_advance_units(ga)) / f64(f.face.units_per_em) * em
	nat_v := f64(f.face.glyph_advance_units(gv)) / f64(f.face.units_per_em) * em
	assert off.glyphs.map(it.gid) == [ga, gv], 'AV shapes to A then V'
	assert off.glyphs[0].advance == nat_a, 'no legacy without the flag'
	assert off.glyphs[1].advance == nat_v, 'the second advance never moves (LTR folds into the first)'
	assert on.glyphs[0].advance == nat_a - 100.0, 'the legacy value tightens A, got ${on.glyphs[0].advance}'
	assert on.glyphs[1].advance == nat_v, '...and nothing else moves'
	assert on.glyphs[0].y == off.glyphs[0].y, 'legacy kern is advance-only: no placement'
	assert on.width == off.width - 100.0, 'the line narrows by exactly the pair value'
	// And the reverse pair through the same table.
	back := legacy_shape(f, 'VA', true)
	assert back.glyphs[0].advance == nat_v - 70.0, 'VA tightens V, got ${back.glyphs[0].advance}'
}

fn test_legacy_kern_fills_gpos_gaps() {
	// The same graft with GPOS intact: DoulosSIL's GPOS names no pair at
	// all, so the legacy table still applies — the flag is a gap-filler,
	// not a GPOS-missing-only switch.
	ga, gv := legacy_doulos_pair()
	raw_kern := kern_table([kern_subtable(0x0001, [[int(ga), int(gv), -100]])])
	f := legacy_test_font(raw_kern)
	assert f.face.gpos != none, 'GPOS is intact here'
	on := legacy_shape(f, 'AV', true)
	em := f64(f.units_per_em())
	nat_a := f64(f.face.glyph_advance_units(ga)) / f64(f.face.units_per_em) * em
	assert on.glyphs[0].advance == nat_a - 100.0, 'a GPOS-silent pair kerns legacy, got ${on.glyphs[0].advance}'
}

fn test_legacy_kern_yields_to_gpos() {
	// Amiri kerns Latin AV through GPOS (-62, pinned by gpos_kern_test.v);
	// a conflicting legacy value for the same pair must lose.
	mut f := shape.load_font_file(os.join_path('testdata', 'fonts', 'Amiri-Regular.ttf')) or {
		panic(err)
	}
	agid := f.glyph_index(`A`)
	vgid := f.glyph_index(`V`)
	gpos_val := f.kern_offset(agid, vgid, 'latn', '') or {
		panic('Amiri lost its GPOS kern for AV under latn')
	}
	assert gpos_val.x == -62, 'Amiri AV is -62, got ${gpos_val.x}'
	conflict := kern_table([kern_subtable(0x0001, [[int(agid), int(vgid), -500]])])
	f.face.kern = font.new_kern(conflict) or { panic('the injected table did not parse') }
	assert f.has_legacy_kern(), 'the injected table reads'
	assert f.legacy_kern_offset(agid, vgid) or { panic('no value') } == -500
	on := legacy_shape(f, 'AV', true)
	em := f64(f.units_per_em())
	nat_a := f64(f.face.glyph_advance_units(agid)) / f64(f.face.units_per_em) * em
	assert on.glyphs[0].advance == nat_a + f64(gpos_val.x), 'GPOS wins over a conflicting legacy value, got ${on.glyphs[0].advance}'
}
