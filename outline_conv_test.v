module harfara

import harfara.font
import harfara.shape
import os

// OcCase is one fixture's expected decompiler signature.
struct OcCase {
	name string
	o    font.GlyfOutline
	want string
}

// Tests for font/outline_conv.v (14.5a) against tools/outline_convert_ref.py.
// Every byte string, point and box below was measured there with fontTools
// 4.66.1 (Qu2CuPen all_cubic + T2CharStringPen optimize=False + decompiler),
// FreeType 2.13.2 and harfara's own stb path. This file never calls Python —
// it is self-contained, so `v test outline_conv_test.v` compiles alone.

fn oc_hex(bytes []u8) string {
	digits := ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f']
	mut out := ''
	for b in bytes {
		out += digits[b >> 4] + digits[b & 0xf]
	}
	return out
}

// oc_name reads one ASCII name record the same way a name-table reader does:
// the record's offset is from stringOffset, not from the table start.
fn oc_name(table []u8, id int) string {
	r := font.new_reader(table)
	count := int(r.u16_at(2))
	strings_at := int(r.u16_at(4))
	for i in 0 .. count {
		rec := 6 + i * 12
		if int(r.u16_at(rec + 6)) != id {
			continue
		}
		nlen := int(r.u16_at(rec + 8))
		off := strings_at + int(r.u16_at(rec + 10))
		mut s := ''
		for k in 0 .. nlen / 2 {
			if r.u8_at(off + k * 2) == 0 {
				s += r.u8_at(off + k * 2 + 1).ascii_str()
			}
		}
		return s
	}
	return ''
}

fn oc_sum(c []u8) u64 {
	mut h := u64(2166136261)
	for b in c {
		h = (h ^ u64(b)) * u64(16777619)
	}
	return h & 0xffffffff
}

// oc_ops renders one CffOutline as a comparable signature, in the same
// M/L/C/Z order the reference leg records.
fn oc_ops(out &font.CffOutline) string {
	mut s := ''
	for op in out.ops {
		match op.kind {
			.move_to {
				s += 'M(${int(op.pts[0])},${int(op.pts[1])})'
			}
			.line_to {
				s += 'L(${int(op.pts[0])},${int(op.pts[1])})'
			}
			.curve_to {
				s += 'C(${int(op.pts[0])},${int(op.pts[1])},${int(op.pts[2])},${int(op.pts[3])},${int(op.pts[4])},${int(op.pts[5])})'
			}
			.close_path {
				s += 'Z'
			}
		}
	}
	return s
}

fn oc_tri() font.GlyfOutline {
	return font.GlyfOutline{ xs: [0, 100, 50], ys: [0, 0, 80], on_curve: [true, true, true], end_pts: [2] }
}

fn oc_bowl() font.GlyfOutline {
	return font.GlyfOutline{ xs: [0, 50, 100], ys: [0, 100, 0], on_curve: [true, false, true], end_pts: [2] }
}

fn oc_lead() font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [40, 100, 50, 40]
		ys:       [40, 0, 90, 40]
		on_curve: [
			false,
			true,
			false,
			false,
		]
		end_pts:  [3]
	}
}

fn oc_two() font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [0, 100, 50, 20, 80, 50]
		ys:       [0, 0, 80, 20, 20, 60]
		on_curve: [true, true, true, true, true, true]
		end_pts:  [2, 5]
	}
}

fn oc_empty() font.GlyfOutline {
	return font.GlyfOutline{}
}

fn oc_run2() font.GlyfOutline {
	return font.GlyfOutline{
		xs:       [0, 30, 70, 100]
		ys:       [0, 90, 90, 0]
		on_curve: [true, false, false, true]
		end_pts:  [3]
	}
}

fn oc_charstring(o &font.GlyfOutline) ![]u8 {
	ops := font.quad_to_cubic(o) or { return err }
	return font.encode_charstring(ops)
}

// Pin (b): byte-for-byte equality with T2CharStringPen(optimize=False) on the
// fixtures where both pens pick rmoveto/rlineto/rrcurveto and the same curve
// segmentation. run2 is the recorded residual (one merged fontTools curve).
fn test_oc_charstring_bytes_match_fonttools() {
	assert oc_hex(oc_charstring(oc_tri()) or { panic(err) }) == '8b8b15ef8b0559db050e'
	assert oc_hex(oc_charstring(oc_bowl()) or { panic(err) }) == '8b8b15accead8bac48080e'
	assert oc_hex(oc_charstring(oc_lead()) or { panic(err) }) == 'ef8b156ac778a1887a08887a89838b8b088b8b9f7eb370080e'
	assert oc_hex(oc_charstring(oc_two()) or { panic(err) }) == '8b8b15ef8b0559db056d4f15c78b056db3050e'
	assert oc_hex(oc_charstring(oc_empty()) or { panic(err) }) == '0e'
	// Residual, recorded rather than tuned away.
	assert oc_hex(oc_charstring(oc_run2()) or { panic(err) }) == '8b8b159fc79ca9988b08988b9c6d9f4f080e'
}

// Pin (a): our CFF reader decompiles the emitted bytes to exactly the points
// the fontTools decompiler reports for the same pen output.
fn test_oc_outline_ops_match_decompiler() {
	cases := [
		OcCase{'tri', oc_tri(), 'M(0,0)L(100,0)L(50,80)Z'},
		OcCase{'bowl', oc_bowl(), 'M(0,0)C(33,67,67,67,100,0)Z'},
		OcCase{'lead', oc_lead(), 'M(100,0)C(67,60,48,82,45,65)C(42,48,40,40,40,40)C(40,40,60,27,100,0)Z'},
		OcCase{'two', oc_two(), 'M(0,0)L(100,0)L(50,80)ZM(20,20)L(80,20)L(50,60)Z'},
		OcCase{'empty', oc_empty(), ''},
	]
	for case in cases {
		table := font.build_cff_table([case.o], 1, 'Probe') or { panic('${case.name}: ${err}') }
		c := font.parse_cff(table) or { panic('${case.name}: parse: ${err}') }
		out := c.outline(0) or { panic('${case.name}: outline: ${err}') }
		assert oc_ops(out) == case.want, '${case.name}: got ${oc_ops(out)}, want ${case.want}'
		// The reader marks the default width as "seen" even when no operand
		// named one, so the pin is a zero width, not has_width == false.
		assert out.width == 0.0, '${case.name}: width ${out.width}'
	}
	// The run2 residual: two curves here, one in fontTools, same end point.
	t := font.build_cff_table([oc_run2()], 1, 'Probe') or { panic(err) }
	c2 := font.parse_cff(t) or { panic(err) }
	r := c2.outline(0) or { panic(err) }
	assert oc_ops(r) == 'M(0,0)C(20,60,37,90,50,90)C(63,90,80,60,100,0)Z', 'run2: ${oc_ops(r)}'
}

// The CFF table shape itself: header, INDEX counts, charset format, the
// single DICT, no subrs, bias 107, and the DICT number encodings.
fn test_oc_cff_table_shape() {
	mut outlines := []font.GlyfOutline{len: 5, init: font.GlyfOutline{}}
	outlines[0] = oc_bowl()
	t := font.build_cff_table(outlines, 5, 'Probe') or { panic(err) }
	assert t[0] == 1 && t[1] == 0 && t[2] == 4 && t[3] == 1, 'CFF header ${t[0..4]}'
	c := font.parse_cff(t) or { panic(err) }
	assert c.num_charstrings == 5, 'charstrings ${c.num_charstrings}'
	assert c.num_global_subrs == 0 && c.num_local_subrs == 0, 'the writer emitted subrs'
	assert c.global_bias == 107 && c.local_bias == 107, 'bias ${c.global_bias}/${c.local_bias}'
	assert c.nominal_width == 0.0 && c.default_width == 0.0, 'width defaults are nonzero'
	assert c.charset_at > 0 && c.charstrings_at > c.charset_at, 'charset ${c.charset_at}, charstrings ${c.charstrings_at}'
	assert t[c.charset_at] == 0, 'charset format ${t[c.charset_at]} is not 0'
	for gid in 1 .. 5 {
		assert (c.charstring_raw(gid) or { panic(err) }) == [u8(14)], 'gid ${gid} is not endchar'
	}
	// INDEX writer: empty, one entry, and two entries with 1-based offsets.
	assert oc_hex(font.cff_write_index([][]u8{}) or { panic(err) }) == '0000'
	one := font.cff_write_index([[u8(14)]]) or { panic(err) }
	assert oc_hex(one) == '00010101020e', 'one-entry INDEX ${oc_hex(one)}'
	two := font.cff_write_index([[u8(1), 2], [u8(3)]]) or { panic(err) }
	assert oc_hex(two) == '000201010304010203', 'two-entry INDEX ${oc_hex(two)}'
	// DICT number forms: one-byte, short and long, including the negative
	// boundary that must use 28+int16.
	mut d := []u8{}
	font.cff_dict_int(mut d, 0) or { panic(err) }
	font.cff_dict_int(mut d, 107) or { panic(err) }
	font.cff_dict_int(mut d, 108) or { panic(err) }
	font.cff_dict_int(mut d, -108) or { panic(err) }
	font.cff_dict_int(mut d, 70000) or { panic(err) }
	assert oc_hex(d) == '8bf61c006c1cff941d00011170', 'DICT numbers ${oc_hex(d)}'
}

// Break-fix one: shift one cubic control by one unit. The signature is the
// exact changed byte string — 0xac becomes 0xad at byte 3 — not a vague
// "output changed".
fn test_oc_breakfix_control_shift() {
	mut o := oc_bowl()
	o.xs[1] = 51 // Q.x 50 -> 51
	assert oc_hex(oc_charstring(o) or { panic(err) }) == '8b8b15adceac8bac48080e', 'a one-unit control shift did not change the recorded byte'
}

// Break-fix two: a charstring with only four operands before rrcurveto must
// be refused by the reader with its exact operand-count signature.
fn test_oc_breakfix_rrcurveto_count() {
	mut t := font.build_cff_table([oc_bowl()], 1, 'Probe') or { panic(err) }
	c := font.parse_cff(t) or { panic(err) }
	start, stop := c.charstring_range(0) or { panic(err) }
	bad := [u8(139), 139, 21, 139, 139, 139, 139, 8, 14, 14, 14]
	assert bad.len == stop - start, 'the patch length must match the charstring'
	for i, b in bad {
		t[start + i] = b
	}
	c2 := font.parse_cff(t) or { panic(err) }
	if _ := c2.outline(0) {
		assert false, 'rrcurveto with four values was accepted'
	} else {
		assert err.msg() == 'cff: rrcurveto with 4 values', 'unexpected refusal: ${err.msg()}'
	}
}

// Break-fix three: point the Top DICT charset at the Private DICT. Its first
// byte is 139, which is not a charset format, so the reader must name 139.
fn test_oc_breakfix_charset_offset() {
	mut t := font.build_cff_table([oc_bowl()], 1, 'Probe') or { panic(err) }
	c := font.parse_cff(t) or { panic(err) }
	want := u8(c.charset_at + 139)
	target := u8(c.private_off + 139)
	mut at := -1
	for i in 0 .. t.len - 1 {
		if t[i] == want && t[i + 1] == 15 {
			at = i
			break
		}
	}
	assert at >= 0, 'could not find the charset operand in the Top DICT'
	t[at] = target
	if _ := font.parse_cff(t) {
		assert false, 'a charset offset into the Private DICT was accepted'
	} else {
		assert err.msg() == 'cff: charset format 139 is not 0, 1 or 2', 'unexpected refusal: ${err.msg()}'
	}
}

fn oc_source_bytes() ?[]u8 {
	p := os.join_path('testdata/fonts', 'NotoSansNKo-Regular.ttf')
	if !os.exists(p) {
		return none
	}
	return os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
}

fn oc_converted() ?[]u8 {
	raw := oc_source_bytes() or { return none }
	return font.glyf_to_cff(raw) or { panic('conversion failed: ${err}') }
}

// Pin (d) plus the real-font pins: an OTTO with exactly the seven tables, an
// outline the reader agrees with fontTools on, and a textfont round trip that
// returns the same bytes.
fn test_oc_real_font_conversion() {
	converted := oc_converted() or { return }
	sfnt := font.parse_sfnt(converted) or { panic(err) }
	assert sfnt.sfnt_version == 0x4f54544f, 'sfnt version is not OTTO'
	want_tags := ['CFF ', 'cmap', 'head', 'hhea', 'hmtx', 'maxp', 'name']
	assert sfnt.tables.len == want_tags.len, 'tables ${sfnt.tables.keys()}'
	for tag in want_tags {
		assert sfnt.has(tag), 'missing ${tag}'
	}
	assert !sfnt.has(font.tag_glyf) && !sfnt.has(font.tag_loca), 'glyf/loca survived the conversion'
	c := font.parse_cff_from_sfnt(&sfnt) or { panic(err) }
	assert c.num_charstrings == 516, 'charstrings ${c.num_charstrings}'
	assert c.charstrings_at == 1081, 'CharStrings at ${c.charstrings_at}'
	assert c.charset_at == 50, 'charset at ${c.charset_at}'
	assert c.private_off == 72824 && c.private_len == 4, 'Private ${c.private_off}+${c.private_len}'
	// The name table carries the source family/style through the conversion.
	assert oc_name(sfnt.table_data(font.tag_name), 1) == 'Noto Sans NKo', 'family was not carried'
	assert oc_name(sfnt.table_data(font.tag_name), 2) == 'Regular', 'style was not carried'
	for gid in [0, 1, 3, 12, 184] {
		out := c.outline(gid) or { panic('gid ${gid}: ${err}') }
		first := if out.ops.len > 0 { oc_ops(out).before(')') + ')' } else { '' }
		match gid {
			0 {
				assert out.count_kind(.move_to) == 2 && out.count_kind(.line_to) == 6
				assert first == 'M(94,0)', '.notdef first ${first}'
			}
			1, 3 {
				assert out.ops.len == 0, 'gid ${gid} drew ${out.ops.len} ops'
			}
			12 {
				assert out.count_kind(.move_to) == 1 && out.count_kind(.line_to) == 9
				assert first == 'M(99,0)', 'gid 12 first ${first}'
			}
			184 {
				assert out.count_kind(.move_to) == 2 && out.count_kind(.line_to) == 9
				// fontTools merges two of these curves into one; see the
				// residual in tools/outline_convert_ref.py.
				assert out.count_kind(.curve_to) == 5, 'A curves ${out.count_kind(.curve_to)}'
				assert first == 'M(545,0)', 'A first ${first}'
			}
			else {}
		}
	}
	text := font.textfont_dump(converted) or { panic('dump: ${err}') }
	back := font.textfont_load(text) or { panic('load: ${err}') }
	assert back == converted, 'textfont round trip is not byte-symmetric'
	text2 := font.textfont_dump(back) or { panic('re-dump: ${err}') }
	assert text2 == text, 'textfont dump is not idempotent'
}

// Pin (c): exact ink boxes and bounded alpha dust at 16/32/64px, comparing
// the original TTF with the converted OTTO through one rasterizer.
fn test_oc_ink_parity_at_three_sizes() {
	raw := oc_source_bytes() or { return }
	converted := oc_converted() or { return }
	orig := shape.load_font_bytes(raw) or { panic(err) }
	new := shape.load_font_bytes(converted) or { panic('converted font refused: ${err}') }
	for px in [16.0, 32.0, 64.0] {
		for gid in [0, 12, 184] {
			a := orig.rasterize(u16(gid), px, 0, 0)
			b := new.rasterize(u16(gid), px, 0, 0)
			key := '${int(px)}:${gid}'
			box := if px == 16.0 {
				if gid == 0 {
					[-1, 12, 8, 12]
				} else if gid == 12 {
					[-1, 12, 6, 12]
				} else {
					[0, 12, 11, 12]
				}
			} else if px == 32.0 {
				if gid == 0 {
					[-3, 23, 14, 23]
				} else if gid == 12 {
					[-3, 23, 10, 23]
				} else {
					[0, 23, 21, 23]
				}
			} else if gid == 0 {
				[-6, 46, 27, 46]
			} else if gid == 12 {
				[-6, 46, 20, 46]
			} else {
				[0, 46, 41, 46]
			}
			assert [a.left, a.top, a.width, a.height] == box, '${key} box ${[a.left, a.top, a.width,
				a.height]}'
			assert [b.left, b.top, b.width, b.height] == box, '${key} converted box ${[
				b.left,
				b.top,
				b.width,
				b.height,
			]}'
			mut sum := u64(0)
			if key == '16:0' {
				sum = 4175529106
			} else if key == '16:12' {
				sum = 2631609028
			} else if key == '16:184' {
				sum = 2833722231
			} else if key == '32:0' {
				sum = 1662864627
			} else if key == '32:12' {
				sum = 3177781908
			} else if key == '32:184' {
				sum = 426099888
			} else if key == '64:0' {
				sum = 3718799265
			} else if key == '64:12' {
				sum = 895029638
			} else {
				sum = 102694731
			}
			assert oc_sum(a.coverage) == sum, '${key} coverage sum ${oc_sum(a.coverage)}'
			if gid != 184 {
				assert a.coverage == b.coverage, '${key} line-only glyph alpha changed'
				continue
			}
			assert a.coverage.len == b.coverage.len, '${key} coverage length changed'
			mut biggest := 0
			mut total := 0
			mut over := 0
			for i, av in a.coverage {
				d := int(av) - int(b.coverage[i])
				ad := if d < 0 { -d } else { d }
				if ad > biggest {
					biggest = ad
				}
				total += ad
				if ad > 16 {
					over++
				}
			}
			mut max_allowed := 16
			if px == 16.0 {
				max_allowed = 3
			} else if px == 32.0 {
				max_allowed = 8
			}
			assert biggest <= max_allowed, '${key} max alpha diff ${biggest}'
			assert f64(total) / f64(a.coverage.len) <= 0.1, '${key} mean alpha diff'
			assert over == 0, '${key} has ${over} pixels over 16'
		}
	}
}

// Refusals, each with the reason a caller can act on.
fn test_oc_refusals() {
	if _ := font.glyf_to_cff([]u8{}) {
		assert false, 'an empty file converted'
	} else {
		assert err.msg().contains('sfnt'), 'unexpected empty-file refusal: ${err.msg()}'
	}
	mut bad := oc_bowl()
	bad.end_pts = [3]
	if _ := font.quad_to_cubic(bad) {
		assert false, 'a contour end past the points was accepted'
	} else {
		assert err.msg().contains('outside'), 'unexpected contour refusal: ${err.msg()}'
	}
	mut mismatch := oc_bowl()
	mismatch.ys << 1
	if _ := font.quad_to_cubic(mismatch) {
		assert false, 'mismatched coordinate lengths were accepted'
	} else {
		assert err.msg().contains('disagree'), 'unexpected length refusal: ${err.msg()}'
	}
	otf := os.join_path('testdata/fonts', 'SourceSans3-Regular.otf')
	if os.exists(otf) {
		data := os.read_bytes(otf) or { panic(err) }
		if _ := font.glyf_to_cff(data) {
			assert false, 'a CFF font converted again'
		} else {
			assert err.msg() == 'outline_conv: the font already has CFF outlines', 'unexpected CFF refusal: ${err.msg()}'
		}
	}
}
