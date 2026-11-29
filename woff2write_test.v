module harfara

import harfara.brotli
import harfara.font
import harfara.shape
import os

// Every helper here is prefixed ww_test_ so this file compiles both alone
// (`v test woff2write_test.v`) and in the full suite alongside woff2_test.v.

fn ww_test_font_bytes(name string) ?[]u8 {
	for dir in ['testdata/fonts', 'C:\\Windows\\Fonts'] {
		p := os.join_path(dir, name)
		if os.exists(p) {
			return os.read_bytes(p) or { panic(err) }
		}
	}
	return none
}

fn ww_test_skip(name string) {
	println('SKIP ${name} is in neither testdata/fonts nor the platform font directory')
}

fn ww_test_dump(name string, woff2 []u8) {
	dir := os.getenv('HARFARA_WOFF2_OUT')
	if dir == '' {
		return
	}
	os.mkdir_all(dir) or { panic(err) }
	p := os.join_path(dir, name + '.woff2')
	os.write_file_array(p, woff2) or { panic(err) }
}

// The pure-V encoder must produce streams the vendored decoder accepts — not
// just bytes that look plausible. These are fixed vectors from the encoder.
fn test_brotli_encoder_round_trip() {
	for src in ['hello woff2 write', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'] {
		enc := brotli.compress(src.bytes(), brotli.CompressParams{}) or { panic(err) }
		dec := brotli.decompress(enc, brotli.DecompressParams{}) or { panic(err) }
		assert dec.bytestr() == src, 'brotli round trip differs'
	}
	// Larger input exercises multi-byte meta-block lengths and LZ commands.
	mut big := []u8{}
	for i in 0 .. 5000 {
		big << u8((i * 7) & 0xff)
	}
	enc := brotli.compress(big, brotli.CompressParams{}) or { panic(err) }
	dec := brotli.decompress(enc, brotli.DecompressParams{}) or { panic(err) }
	assert dec == big, 'large brotli round trip differs'
}

// Refusals carry reasons: neither a container that is already compressed nor
// a malformed sfnt is silently wrapped.
fn test_woff2write_refuses_unsupported() {
	if _ := font.woff2_write([]u8{}) {
		assert false, 'empty input was written'
	}
	if _ := font.woff2_write('wOFF'.bytes()) {
		assert false, 'WOFF1 input was written'
	}
	if _ := font.woff2_write('wOF2'.bytes()) {
		assert false, 'WOFF2 input was written'
	}
	if _ := font.woff2_write('ttcf'.bytes()) {
		assert false, 'TrueType collection was written'
	}
	bad := [u8(0), 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	if _ := font.woff2_write(bad) {
		assert false, 'sfnt with an empty directory was written'
	}
	mut cut := [u8(0), 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]
	if _ := font.woff2_write(cut) {
		assert false, 'sfnt with a truncated directory was written'
	}
}

// ww_test_glyph_rec reads one glyph's contour count, box and absolute points.
// Byte length is deliberately not compared: the transform legitimately
// re-encodes flags and padds records, so the semantic pin is what matters.
fn ww_test_glyph_rec(glyf []u8, loca []u8, index_format int, gid int) (int, string, string) {
	mut off := 0
	mut next := 0
	if index_format == 0 {
		off = int(ww_test_u16(loca, gid * 2)) * 2
		next = int(ww_test_u16(loca, gid * 2 + 2)) * 2
	} else {
		off = int(ww_test_u32(loca, gid * 4))
		next = int(ww_test_u32(loca, gid * 4 + 4))
	}
	length := next - off
	if length <= 0 || off + length > glyf.len {
		return 0, '', ''
	}
	rec := glyf[off..off + length]
	n := int(ww_test_i16(rec, 0))
	if n == -1 {
		return n, rec[2..10].hex(), ''
	}
	if n == 0 {
		return 0, '', ''
	}
	npoints := int(ww_test_u16(rec, 10 + 2 * (n - 1))) + 1
	mut at := 10 + 2 * n
	ilen := int(ww_test_u16(rec, at))
	at += 2 + ilen
	mut flags := []int{}
	for flags.len < npoints {
		f := int(rec[at])
		at++
		flags << f
		if f & 0x08 != 0 {
			r := int(rec[at])
			at++
			for _ in 0 .. r {
				flags << f
			}
		}
	}
	mut xs := []string{cap: npoints}
	mut ys := []string{cap: npoints}
	mut x := 0
	for f in flags {
		mut dx := 0
		if f & 0x02 != 0 {
			dx = int(rec[at])
			at++
			if f & 0x10 == 0 {
				dx = -dx
			}
		} else if f & 0x10 == 0 {
			dx = int(ww_test_i16(rec, at))
			at += 2
		}
		x += dx
		xs << x.str()
	}
	mut y := 0
	for f in flags {
		mut dy := 0
		if f & 0x04 != 0 {
			dy = int(rec[at])
			at++
			if f & 0x20 == 0 {
				dy = -dy
			}
		} else if f & 0x20 == 0 {
			dy = int(ww_test_i16(rec, at))
			at += 2
		}
		y += dy
		ys << y.str()
	}
	return n, rec[2..10].hex(), xs.join(',') + '|' + ys.join(',')
}

fn ww_test_u16(b []u8, at int) u16 {
	return (u16(b[at]) << 8) | u16(b[at + 1])
}

fn ww_test_u32(b []u8, at int) u32 {
	return (u32(b[at]) << 24) | (u32(b[at + 1]) << 16) | (u32(b[at + 2]) << 8) | u32(b[at + 3])
}

fn ww_test_i16(b []u8, at int) i16 {
	v := (int(b[at]) << 8) | int(b[at + 1])
	if v & 0x8000 != 0 {
		return i16(v - 0x10000)
	}
	return i16(v)
}

fn ww_test_file_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		sum &= 0xffffffff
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
	return sum & 0xffffffff
}

// ww_test_check_font is the full pin for one committed font: the WOFF2 our
// writer emits must load through the same path as the TTF and agree on tables,
// outlines, metrics, cmap and raster ink.
fn ww_test_check_font(name string, codepoints []rune, gids []u16) {
	ttf := ww_test_font_bytes(name) or {
		ww_test_skip(name)
		return
	}
	woff2 := font.woff2_write(ttf) or { panic(err) }
	ww_test_dump(name, woff2)
	assert font.is_woff2(woff2), '${name}: output has no wOF2 signature'
	assert int(ww_test_u32(woff2, 8)) == woff2.len, '${name}: header length disagrees'
	back := font.woff2_to_sfnt(woff2) or { panic(err) }
	assert ww_test_file_sum(back) == u64(0xB1B0AFBA), '${name}: rebuilt sfnt checksum is wrong'
	a := shape.load_font_bytes(ttf) or { panic(err) }
	b := shape.load_font_bytes(woff2) or { panic(err) }
	c := shape.load_font_bytes(back) or { panic(err) }
	assert b.num_glyphs() == a.num_glyphs(), '${name}: glyph count differs'
	assert c.num_glyphs() == a.num_glyphs(), '${name}: unwrapped sfnt glyph count differs'
	assert b.units_per_em() == a.units_per_em(), '${name}: units per em differs'
	for tag in ['maxp', 'hhea', 'hmtx', 'cmap', 'OS/2', 'GSUB', 'GPOS', 'fvar', 'gvar'] {
		if tag in a.face.sfnt.tables {
			assert tag in b.face.sfnt.tables, '${name}: WOFF2 lost ${tag}'
			assert b.face.sfnt.table_data(tag) == a.face.sfnt.table_data(tag), '${name}: ${tag} differs'
		}
	}
	for cp in codepoints {
		assert b.face.glyph_index(cp) == a.face.glyph_index(cp), '${name}: U+${cp:04X} maps differently'
	}
	tglyf := a.face.sfnt.table_data('glyf')
	tloca := a.face.sfnt.table_data('loca')
	tfmt := if tglyf.len > 0 { int(ww_test_u16(a.face.sfnt.table_data('head'), 50)) } else { 0 }
	wglyf := b.face.sfnt.table_data('glyf')
	wloca := b.face.sfnt.table_data('loca')
	wfmt := if wglyf.len > 0 { int(ww_test_u16(b.face.sfnt.table_data('head'), 50)) } else { 0 }
	for gid in 0 .. a.num_glyphs() {
		tn, tb, tp := ww_test_glyph_rec(tglyf, tloca, tfmt, gid)
		wn, wb, wp := ww_test_glyph_rec(wglyf, wloca, wfmt, gid)
		assert wn == tn, '${name}: gid ${gid} contour count differs (${wn} vs ${tn})'
		assert wb == tb, '${name}: gid ${gid} box differs'
		assert wp == tp, '${name}: gid ${gid} points differ'
	}
	for gid in gids {
		if int(gid) < a.num_glyphs() {
			assert b.face.glyph_advance_units(gid) == a.face.glyph_advance_units(gid), '${name}: advance of ${gid} differs'
			x := a.rasterize(gid, 32.0, 0, 0)
			y := b.rasterize(gid, 32.0, 0, 0)
			assert y.width == x.width && y.height == x.height, '${name}: gid ${gid} bitmap size differs'
			assert y.coverage_sum() == x.coverage_sum(), '${name}: gid ${gid} ink differs'
		}
	}
}

fn test_woff2write_amiri() {
	ww_test_check_font('Amiri-Regular.ttf', [`A`, `a`, ` `, `ب`, `س`, `ل`],
		[u16(0), u16(1), u16(2), u16(10), u16(100), u16(500), u16(1000), u16(3000), u16(6000)])
}

fn test_woff2write_nko_instructions() {
	ww_test_check_font('NotoSansNKo-Regular.ttf', [`A`, `a`],
		[u16(0), u16(1), u16(2), u16(10), u16(100)])
}

fn test_woff2write_variable_font() {
	ww_test_check_font('NotoSansDevanagari-Variable.ttf', [`A`, `क`],
		[u16(0), u16(1), u16(2), u16(10), u16(100)])
}

fn test_woff2write_cff_font() {
	ttf := ww_test_font_bytes('SourceSans3-Regular.otf') or {
		ww_test_skip('SourceSans3-Regular.otf')
		return
	}
	woff2 := font.woff2_write(ttf) or { panic(err) }
	ww_test_dump('SourceSans3-Regular.otf', woff2)
	back := font.woff2_to_sfnt(woff2) or { panic(err) }
	a := shape.load_font_bytes(ttf) or { panic(err) }
	b := shape.load_font_bytes(woff2) or { panic(err) }
	assert b.num_glyphs() == a.num_glyphs(), 'CFF: glyph count differs'
	for tag in ['maxp', 'hhea', 'hmtx', 'cmap', 'CFF '] {
		if tag in a.face.sfnt.tables {
			assert b.face.sfnt.table_data(tag) == a.face.sfnt.table_data(tag), 'CFF: ${tag} differs'
		}
	}
	assert back.len > 0
}

fn ww_test_base128(data []u8) (int, int) {
	mut v := u64(0)
	for i in 0 .. 5 {
		c := data[i]
		v = (v << 7) | u64(c & 0x7f)
		if c & 0x80 == 0 {
			return int(v), i + 1
		}
	}
	panic('bad UIntBase128 in test input')
	return 0, 0
}

// ww_test_stream_off walks the directory to the single brotli stream. It is
// where the break-fix control bites: corrupt the window-bits byte and the
// reader must refuse, proving the bytes really are a compressed stream.
fn ww_test_stream_off(woff2 []u8) int {
	mut at := 48
	num := int(ww_test_u16(woff2, 12))
	for _ in 0 .. num {
		flags := woff2[at]
		at++
		idx := int(flags & 0x3f)
		if idx == 0x3f {
			at += 4
		}
		_, n := ww_test_base128(woff2[at..])
		at += n
		// glyf and loca are known-tag indices 10 and 11.
		if (idx == 10 || idx == 11) && flags >> 6 == 0 {
			_, n2 := ww_test_base128(woff2[at..])
			at += n2
		}
	}
	return at
}

// A corrupt brotli stream is refused, not decoded into silent garbage. This
// is the break-fix control for the writer/reader pair: if the writer stopped
// wrapping its stream, the reader would not fail on this mutation.
fn test_woff2write_corrupt_stream_refused() {
	ttf := ww_test_font_bytes('NotoSansNKo-Regular.ttf') or {
		ww_test_skip('NotoSansNKo-Regular.ttf')
		return
	}
	woff2 := font.woff2_write(ttf) or { panic(err) }
	off := ww_test_stream_off(woff2)
	assert off > 48 && off < woff2.len, 'writer produced no brotli stream'
	mut bad := woff2.clone()
	bad[off] ^= 0xff
	if _ := font.woff2_to_sfnt(bad) {
		assert false, 'corrupt WOFF2 brotli stream decoded without error'
	}
}

// Opt-in corpus sweep: same pin on every committed TTF. It is gated because
// the two large CJK variable fonts take minutes to compress on one job.
fn test_woff2write_all_committed_ttfs() {
	if os.getenv('HARFARA_WOFF2_ALL') == '' {
		return
	}
	files := os.ls('testdata/fonts') or { panic(err) }
	for f in files {
		if f.ends_with('.ttf') {
			ww_test_check_font(f, [`A`, `a`, ` `], [u16(0), u16(1), u16(2), u16(100)])
		}
	}
}
