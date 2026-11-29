module main

// buildfont: one-shot UFO v3 + designspace v5 + FEA -> sfnt.
//
// This is the narrow authoring slice, not a framework. It reads a committed
// designspace, picks the one source sitting at the axis defaults, reads that
// UFO's public.default layer, and hands the resulting glyph order, advances,
// outlines, names and metrics to the 14.2 writers. A FEA source is compiled
// with font.compile_fea; only the table that actually has rules is emitted
// (a `sub` source gives GSUB, a `pos` source gives GPOS, a source with neither
// gives neither). The 14.2 Builder lays the tables out and patches
// head.checkSumAdjustment; buildfont then checks the whole-file sum itself
// before writing a single byte to disk, so a bad assembly is an error rather
// than a plausible-looking font.
//
// Usage:
//	v run tools/buildfont.v <sources.designspace> <features.fea> <out.ttf>
//
// The FEA argument may be `-` for no features at all.
//
// What is deliberately not here: interpolation, variable fonts, UFO layers
// other than public.default, composite glyphs, glyph names that are not a
// single printable ASCII character (plus `.notdef`), fractional coordinates,
// and designspaces with more or fewer than one default master. Each is
// refused with a reason that names the construct, rather than dropped: a
// silent drop would produce a font that looks right and means something else.

import os
import harfara.font
import harfara.sources

const bf_target_sum = u64(0xB1B0AFBA)
const bf_notdef = '.notdef'

struct BuiltFont {
	bytes       []u8
	glyph_order []string
	has_gsub    bool
	has_gpos    bool
	checksum    u64
}

fn bf_arg(i int, fallback string) string {
	if i < os.args.len {
		return os.args[i]
	}
	return fallback
}

// bf_file_sum sums a whole sfnt as big-endian words. builder.build patches
// head so this is 0xB1B0AFBA for a self-consistent file.
fn bf_file_sum(data []u8) u64 {
	mut sum := u64(0)
	mut i := 0
	for i + 4 <= data.len {
		sum += (u64(data[i]) << 24) | (u64(data[i + 1]) << 16) | (u64(data[i + 2]) << 8) | u64(data[i + 3])
		i += 4
	}
	return sum & 0xffffffff
}

// bf_exact_int refuses a value that would be truncated on its way into a
// fixed-point table. Refusing is safer than rounding a design coordinate: the
// caller would get a font that is almost the source it asked for.
fn bf_exact_int(v f64, label string) !int {
	if v < -2147483648.0 || v > 2147483647.0 {
		return error('authoring: ${label} ${v} is outside i32 range')
	}
	n := int(v)
	if v != f64(n) {
		return error('authoring: ${label} ${v} is fractional; this builder emits integer design units')
	}
	return n
}

// bf_check_location validates a source/instance location and answers whether
// it sits exactly at the axis defaults. Unknown axes and duplicate dimensions
// are errors even on non-default sources: accepting them would mean silently
// ignoring part of the designspace.
fn bf_check_location(axes []sources.DsAxis, location sources.DsLocation) !bool {
	mut values := map[string]f64{}
	for dim in location.dimensions {
		if dim.name in values {
			return error('authoring: location has duplicate dimension ${dim.name}')
		}
		values[dim.name] = dim.xvalue
	}
	for name in values.keys() {
		mut found := false
		for axis in axes {
			if axis.name == name {
				found = true
				break
			}
		}
		if !found {
			return error('authoring: location dimension ${name} is not a declared axis')
		}
	}
	if values.len != axes.len {
		return false
	}
	for axis in axes {
		// The unknown-name case was refused above, so this index always exists.
		if values[axis.name] != axis.default {
			return false
		}
	}
	return true
}

fn bf_default_source(ds sources.Designspace) !sources.DsSource {
	if ds.axes.len == 0 {
		return error('authoring: designspace declares no axes; the static build needs an axis-default source')
	}
	for instance in ds.instances {
		bf_check_location(ds.axes, instance.location) or {
			return error('authoring: instance ${instance.name}: ${err}')
		}
	}
	mut matches := []sources.DsSource{}
	for source in ds.sources {
		at_default := bf_check_location(ds.axes, source.location) or {
			return error('authoring: source ${source.name}: ${err}')
		}
		if at_default {
			matches << source
		}
	}
	if matches.len != 1 {
		return error('authoring: designspace has ${matches.len} sources at the axis defaults, want exactly 1')
	}
	return matches[0]
}

// bf_source_path accepts only a relative filename below the designspace. An
// absolute or parent-escaping path could point at a UFO the caller did not
// name as part of this build.
fn bf_source_path(designspace_path string, filename string) !string {
	if filename == '' {
		return error('authoring: a designspace source has an empty filename')
	}
	bytes := filename.bytes()
	// 47 '/', 92 '\\', 58 ':' as byte values (V single quotes are strings).
	if bytes[0] == 47 || bytes[0] == 92 || (filename.len > 1 && bytes[1] == 58) || filename.contains('..') {
		return error('authoring: source filename ${filename} is not a relative path below the designspace')
	}
	return os.join_path(os.dir(designspace_path), filename)
}

fn bf_glyph_order(layer sources.UfoLayer) ![]string {
	if layer.glyphs.len == 0 {
		return error('authoring: UFO public.default layer has no glyphs')
	}
	mut seen := map[string]bool{}
	mut notdef_at := -1
	for i, glyph in layer.glyphs {
		if glyph.name == '' {
			return error('authoring: UFO has a glyph with an empty name')
		}
		if seen[glyph.name] {
			return error('authoring: UFO has duplicate glyph ${glyph.name}')
		}
		seen[glyph.name] = true
		if glyph.name == bf_notdef {
			notdef_at = i
		}
	}
	if notdef_at > 0 {
		return error('authoring: UFO glyph ${bf_notdef} is at index ${notdef_at}, want index 0')
	}
	mut names := []string{}
	if notdef_at < 0 {
		names << bf_notdef // synthesized empty .notdef, the gid 0 every cmap needs
	}
	for glyph in layer.glyphs {
		names << glyph.name
	}
	if names.len > 0xffff {
		return error('authoring: ${names.len} glyphs do not fit a u16 glyph count')
	}
	return names
}

// bf_codepoint is the one glyph-name convention this slice supports. Names
// carrying production information (.notdef, A.alt, uni0041) are refused rather
// than guessed at: a wrong cmap is worse than no build.
fn bf_codepoint(name string) !u32 {
	if name == bf_notdef || name.len != 1 {
		return error('authoring: glyph ${name} has no codepoint; use ${bf_notdef} or a single printable ASCII glyph name')
	}
	b := name[0]
	if b < 0x20 || b > 0x7e {
		return error('authoring: glyph name ${name} is outside printable ASCII')
	}
	return u32(b)
}

fn bf_cmap(order []string) ![]font.CmapMapping {
	mut used := map[u32]bool{}
	mut mappings := []font.CmapMapping{}
	for i, name in order {
		if name == bf_notdef {
			continue
		}
		cp := bf_codepoint(name)!
		if used[cp] {
			return error('authoring: codepoint ${cp} is mapped by more than one glyph')
		}
		used[cp] = true
		mappings << font.CmapMapping{ cp: cp, gid: u16(i) }
	}
	mappings.sort_with_compare(fn (a &font.CmapMapping, b &font.CmapMapping) int {
		return int(a.cp) - int(b.cp)
	})
	return mappings
}

fn bf_outline(glyph sources.UfoGlyph) !font.GlyfOutline {
	mut outline := font.GlyfOutline{}
	for contour in glyph.contours {
		if contour.points.len == 0 {
			return error('authoring: glyph ${glyph.name} has an empty contour')
		}
		for point in contour.points {
			x := bf_exact_int(point.x, 'glyph ${glyph.name} point x')!
			y := bf_exact_int(point.y, 'glyph ${glyph.name} point y')!
			on_curve := match point.point_type {
				'' { true }
				'move' { true }
				'line' { true }
				'curve' { true }
				'qcurve' { true }
				'offcurve' { false }
				else {
					return error('authoring: glyph ${glyph.name} has unsupported point type ${point.point_type}')
				}
			}
			outline.xs << x
			outline.ys << y
			outline.on_curve << on_curve
		}
		outline.end_pts << outline.xs.len - 1
	}
	if outline.xs.len > 0 {
		outline.x_min = outline.xs[0]
		for x in outline.xs {
			if x < outline.x_min {
				outline.x_min = x
			}
		}
	}
	return outline
}

fn bf_bbox(outlines []font.GlyfOutline) [4]int {
	mut x0 := 0
	mut y0 := 0
	mut x1 := 0
	mut y1 := 0
	mut any := false
	for outline in outlines {
		for i, x in outline.xs {
			y := outline.ys[i]
			if !any {
				x0 = x
				y0 = y
				x1 = x
				y1 = y
				any = true
				continue
			}
			if x < x0 {
				x0 = x
			}
			if y < y0 {
				y0 = y
			}
			if x > x1 {
				x1 = x
			}
			if y > y1 {
				y1 = y
			}
		}
	}
	return [x0, y0, x1, y1]!
}

// bf_fea_kinds looks for rule tokens, ignoring `#` comments. Glyph names in
// this slice are one printable ASCII character, so a bare `sub`/`pos` token
// cannot be a glyph name. The compiler is still the authority on the FEA
// grammar; this only decides which of its two table halves to keep.
fn bf_fea_kinds(text string) (bool, bool) {
	mut words := []string{}
	mut token := []u8{}
	mut comment := false
	for b in text.bytes() {
		if b == 10 { // newline
			if token.len > 0 {
				words << token.bytestr()
				token = []u8{}
			}
			comment = false
			continue
		}
		if comment {
			continue
		}
		if b == 35 { // '#'
			if token.len > 0 {
				words << token.bytestr()
				token = []u8{}
			}
			comment = true
			continue
		}
		// ASCII letter, digit, '_' (95) or '.' (46).
		is_word := (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 95 || b == 46
		if is_word {
			token << b
		} else if token.len > 0 {
			words << token.bytestr()
			token = []u8{}
		}
	}
	if token.len > 0 {
		words << token.bytestr()
	}
	mut has_sub := false
	mut has_pos := false
	for word in words {
		if word == 'sub' {
			has_sub = true
		}
		if word == 'pos' {
			has_pos = true
		}
	}
	return has_sub, has_pos
}

fn build_font(designspace_path string, fea_text string) !BuiltFont {
	ds := sources.designspace_read_file(designspace_path) or {
		return error('authoring: designspace: ${err}')
	}
	source := bf_default_source(ds)!
	ufo_path := bf_source_path(designspace_path, source.filename)!
	ufo := sources.ufo_read(ufo_path) or { return error('authoring: UFO: ${err}') }
	if ufo.layers.len != 1 || ufo.layers[0].name != 'public.default' {
		return error('authoring: UFO has ${ufo.layers.len} layers; only a single public.default layer is supported')
	}
	layer := ufo.layers[0]
	order := bf_glyph_order(layer)!
	mappings := bf_cmap(order)!

	// Synthesized .notdef is the only glyph without a UfoGlyph of its own.
	mut outlines := []font.GlyfOutline{}
	for glyph in layer.glyphs {
		outline := bf_outline(glyph)!
		outlines << outline
	}
	if outlines.len + 1 != order.len {
		return error('authoring: outline count does not match glyph order')
	}

	mut bodies := [][]u8{}
	for i, outline in outlines {
		mut body := []u8{}
		if outline.n_points() > 0 {
			body = font.write_simple_glyph(&outline) or {
				return error('authoring: glyph ${order[i + 1]} outline: ${err}')
			}
		}
		bodies << body
	}
	// .notdef is always first and always empty.
	bodies.insert(0, []u8{})

	glyf, loca, long_loca := font.build_glyf_loca(bodies) or {
		return error('authoring: glyf/loca: ${err}')
	}
	bbox := bf_bbox(outlines)

	upem := ufo.info.units_per_em
	ascender := bf_exact_int(ufo.info.ascender, 'ascender')!
	descender := bf_exact_int(ufo.info.descender, 'descender')!
	mut advances := []u16{cap: order.len}
	mut lsbs := []i16{cap: order.len}
	advances << u16(0)
	lsbs << i16(0)
	for i, glyph in layer.glyphs {
		width := bf_exact_int(glyph.width, 'glyph ${glyph.name} advance')!
		if width < 0 || width > 0xffff {
			return error('authoring: glyph ${glyph.name} advance ${width} is outside 0..65535')
		}
		advances << u16(width)
		lsbs << i16(outlines[i].x_min)
	}
	head := font.build_head(upem, bbox, long_loca) or { return error('authoring: head: ${err}') }
	maxp := font.build_maxp(order.len) or { return error('authoring: maxp: ${err}') }
	hhea := font.build_hhea(ascender, descender, 0, order.len) or { return error('authoring: hhea: ${err}') }
	hmtx := font.build_hmtx(advances, lsbs, order.len) or { return error('authoring: hmtx: ${err}') }
	cmap_bytes := font.build_cmap4(mappings) or { return error('authoring: cmap: ${err}') }
	if ufo.info.family_name == '' {
		return error('authoring: UFO fontinfo has an empty familyName')
	}
	name := font.build_name_minimal(ufo.info.family_name, ufo.info.style_name) or {
		return error('authoring: name: ${err}')
	}

	mut builder := font.new_builder(font.sfnt_version_truetype)
	builder.set('head', head) or { return error('authoring: head set: ${err}') }
	builder.set('maxp', maxp) or { return error('authoring: maxp set: ${err}') }
	builder.set('hhea', hhea) or { return error('authoring: hhea set: ${err}') }
	builder.set('hmtx', hmtx) or { return error('authoring: hmtx set: ${err}') }
	builder.set('glyf', glyf) or { return error('authoring: glyf set: ${err}') }
	builder.set('loca', loca) or { return error('authoring: loca set: ${err}') }
	builder.set('cmap', cmap_bytes) or { return error('authoring: cmap set: ${err}') }
	builder.set('name', name) or { return error('authoring: name set: ${err}') }

	mut has_gsub := false
	mut has_gpos := false
	if fea_text.len > 0 {
		sub_rules, pos_rules := bf_fea_kinds(fea_text)
		if sub_rules && pos_rules {
			return error('authoring: FEA source mixes sub and pos rules; compile one kind per build')
		}
		if sub_rules || pos_rules {
			compiled := font.compile_fea(fea_text, order) or { return error('authoring: FEA compile: ${err}') }
			if sub_rules {
				body := compiled.gsub or { return error('authoring: FEA has sub rules but no GSUB table') }
				builder.set('GSUB', body) or { return error('authoring: GSUB set: ${err}') }
				has_gsub = true
			}
			if pos_rules {
				body := compiled.gpos or { return error('authoring: FEA has pos rules but no GPOS table') }
				builder.set('GPOS', body) or { return error('authoring: GPOS set: ${err}') }
				has_gpos = true
			}
		}
	}

	bytes := builder.build() or { return error('authoring: sfnt assembly: ${err}') }
	sum := bf_file_sum(bytes)
	if sum != bf_target_sum {
		return error('authoring: final checksum is 0x${sum:x}, want 0xB1B0AFBA')
	}
	return BuiltFont{
		bytes:       bytes
		glyph_order: order
		has_gsub:    has_gsub
		has_gpos:    has_gpos
		checksum:    sum
	}
}

@[noreturn]
fn fail(message string) {
	println(message)
	exit(1)
}

fn main() {
	if os.args.len < 4 {
		fail('usage: v run tools/buildfont.v <sources.designspace> <features.fea|-> <out.ttf>')
	}
	designspace_path := bf_arg(1, '')
	fea_path := bf_arg(2, '-')
	out_path := bf_arg(3, '')
	mut fea_text := ''
	if fea_path != '-' {
		fea_text = os.read_file(fea_path) or { fail('authoring: cannot read FEA ${fea_path}: ${err}') }
	}
	result := build_font(designspace_path, fea_text) or { fail('buildfont: ${err}') }
	os.write_file(out_path, result.bytes.bytestr()) or { fail('authoring: cannot write ${out_path}: ${err}') }
	println('built ${out_path}: ${result.glyph_order.len} glyphs, GSUB=${result.has_gsub}, GPOS=${result.has_gpos}, checksum=0x${result.checksum:x}')
}
