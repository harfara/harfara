// Static instance builder: the 14.4a half that turns a scratch variable font
// into a static one. `build_gvar` writes the tuples and `var.v` applies them;
// this file is the small product side that bakes one chosen coordinate set into
// the outlines and metrics, then drops the variation tables.
//
// `instantiate_static(font_bytes, coords)` parses the sfnt, reads fvar axes,
// warps the coordinates through avar when present, instances every gid through
// the same `var_instance_glyph_blended` the live instancing path uses, and
// writes a new font with glyf/loca/hmtx rebuilt and fvar/gvar/avar/HVAR gone.
// `is_variable()` on the result is false because no fvar remains. HVAR, when a
// font carries it, is authoritative for advances; without it the advance shift
// comes from the two horizontal phantom points as in `_setCoordinates`.
//
// Every glyph is written back as a simple glyf outline. For a simple base glyph
// the on-curve bits are carried across from the base flags; a composite (or an
// empty glyph) has no per-point flags to carry, so its flattened instanced
// points are written all on-curve. Partial instancing and avar2 are the 14.4b
// slice and are deliberately not here.
module font

// instantiate_static bakes one design coordinate per fvar axis into a static
// font. coords are design units in fvar axis order; they are clamped and
// normalized exactly as the live instancing path does. The returned bytes are
// a canonical builder font: tag-sorted directory, recomputed checksums and head
// adjustment, with the four variation tables removed.
pub fn instantiate_static(font_bytes []u8, coords []f64) ![]u8 {
	sfnt := parse_sfnt(font_bytes) or { return err }
	if !sfnt.has(tag_fvar) {
		return error('instancer: font has no fvar table')
	}
	if !sfnt.has(tag_glyf) || !sfnt.has(tag_loca) {
		return error('instancer: static instancing needs glyf and loca outlines')
	}
	face := new_face(font_bytes) or { return err }
	axes := face.read_variable_axes()
	if axes.len == 0 {
		return error('instancer: fvar carries no usable axes')
	}
	if coords.len != axes.len {
		return error('instancer: ${coords.len} coords for ${axes.len} fvar axes')
	}
	blended := var_blend_coords(axes, sfnt.table_data(tag_avar), coords) or { return err }

	num := face.num_glyphs
	if num <= 0 || num > 0xffff {
		return error('instancer: glyph count ${num} is outside 1..65535')
	}
	head := sfnt.table_data(tag_head)
	if head.len < 52 {
		return error('instancer: head table is too short for indexToLocFormat')
	}
	long_loca := head[50] == 1
	glyf := sfnt.table_data(tag_glyf)
	loca := sfnt.table_data(tag_loca)
	gvar := sfnt.table_data(tag_gvar)

	mut hvar := HvarTable{}
	mut has_hvar := false
	if sfnt.has(tag_hvar) {
		hvar = hvar_parse(sfnt.table_data(tag_hvar)) or { return err }
		has_hvar = hvar.has_store
	}

	stride := if long_loca { 4 } else { 2 }
	mut new_glyf := []u8{}
	mut offsets := []int{len: num + 1}
	offsets[0] = 0
	mut shifts := []int{len: num}
	for gid in 0 .. num {
		inst := var_instance_glyph_blended(glyf, loca, gvar, axes, gid, blended, long_loca) or {
			return err
		}
		if inst.xs.len > 0 {
			on_curve := instancer_on_curve(glyf, loca, gid, long_loca) or { return err }
			body := instancer_write_glyph(inst, on_curve) or { return err }
			new_glyf << body
		}
		// A short loca stores each offset halved, so every glyph must start
		// at an even byte. The subset rebuild uses the same per-glyph pad.
		pad := (stride - new_glyf.len % stride) % stride
		for _ in 0 .. pad {
			new_glyf << u8(0)
		}
		offsets[gid + 1] = new_glyf.len
		if has_hvar {
			shifts[gid] = hvar_advance_delta(hvar, gid, blended) or { return err }
		} else {
			shifts[gid] = inst.advance_dx
		}
	}

	mut new_loca := []u8{}
	for off in offsets {
		if long_loca {
			instancer_w32(mut new_loca, u32(off))
		} else {
			instancer_w16(mut new_loca, u16(off / 2))
		}
	}

	mut advances := []u16{len: num}
	mut lsbs := []i16{len: num}
	for gid in 0 .. num {
		adv := i64(face.advances[gid]) + i64(shifts[gid])
		if adv < 0 || adv > 0xffff {
			return error('instancer: gid ${gid} advance ${adv} is outside u16 range')
		}
		advances[gid] = u16(adv)
		lsbs[gid] = face.lsbs[gid]
	}
	new_hmtx := build_hmtx(advances, lsbs, num) or { return err }
	mut hhea := sfnt.table_data(tag_hhea).clone()
	if hhea.len < 36 {
		return error('instancer: hhea table is too short for numberOfHMetrics')
	}
	// All-long hmtx records need a matching hhea count; a scratch font's hhea
	// already names every glyph, but a caller that supplied a split gets it
	// normalized here rather than writing metrics the directory disagrees with.
	build_w16(mut hhea, 34, u16(num))

	mut b := new_builder(sfnt.sfnt_version)
	for tag in sfnt.tables.keys() {
		if tag == tag_fvar || tag == tag_gvar || tag == tag_avar || tag == tag_hvar {
			continue
		}
		bytes := if tag == tag_glyf {
			new_glyf
		} else if tag == tag_loca {
			new_loca
		} else if tag == tag_hmtx {
			new_hmtx
		} else if tag == tag_hhea {
			hhea
		} else {
			sfnt.table_data(tag)
		}
		b.set(tag, bytes) or { return err }
	}
	return b.build()
}

// instancer_on_curve decodes the base glyph's flags the same way
// var_read_glyph_points does, so a simple outline keeps its on-curve bits when
// its coordinates are rewritten. A composite or empty base has no point flags
// to carry, so it answers empty and the caller writes all points on-curve.
fn instancer_on_curve(glyf []u8, loca []u8, gid int, long_loca bool) ![]bool {
	start, stop := var_loca_range(loca, glyf.len, gid, long_loca) or { return err }
	if start == stop {
		return []bool{}
	}
	r := new_reader(glyf)
	if start < 0 || start + 10 > stop || stop > glyf.len {
		return error('instancer: glyph ${gid} bytes [${start}..${stop}] outside glyf')
	}
	ncont := int(r.i16_at(start))
	if ncont <= 0 {
		return []bool{}
	}
	if !r.has(start + 10, ncont * 2 + 2) {
		return error('instancer: glyph ${gid} header overruns its bytes')
	}
	npoints := int(r.u16_at(start + 10 + (ncont - 1) * 2)) + 1
	ilen_at := start + 10 + ncont * 2
	ilen := int(r.u16_at(ilen_at))
	mut pos := ilen_at + 2 + ilen
	mut out := []bool{cap: npoints}
	for out.len < npoints {
		if !r.has(pos, 1) {
			return error('instancer: glyph ${gid} flags overrun the outline')
		}
		f := r.u8_at(pos)
		pos++
		out << f & 0x01 != 0
		if f & 0x08 != 0 {
			if !r.has(pos, 1) {
				return error('instancer: glyph ${gid} flag repeat overruns the outline')
			}
			rep := int(r.u8_at(pos))
			pos++
			for _ in 0 .. rep {
				out << f & 0x01 != 0
			}
		}
	}
	return out
}

// instancer_write_glyph encodes one instanced outline as a simple glyf glyph:
// 10-byte header, contour ends, instruction length 0, run-length-compressed
// flags, then the x and y coordinate streams. Coordinates use the short form
// when the delta from the previous point fits a u8 magnitude and the long form
// otherwise; a zero delta uses the "same as previous" bit and no payload.
fn instancer_write_glyph(inst InstancedOutline, on_curve []bool) ![]u8 {
	ncont := inst.end_pts.len
	if ncont == 0 {
		return []u8{}
	}
	npoints := inst.xs.len
	if inst.ys.len != npoints || npoints == 0 || npoints > 0xffff {
		return error('instancer: instanced glyph has ${npoints} points, y has ${inst.ys.len}')
	}
	if inst.end_pts[ncont - 1] != npoints - 1 {
		return error('instancer: contour end ${inst.end_pts[ncont - 1]} but ${npoints} points')
	}
	if on_curve.len != 0 && on_curve.len != npoints {
		return error('instancer: ${on_curve.len} on-curve bits for ${npoints} points')
	}
	xmin, xmax := instancer_bounds(inst.xs) or { return err }
	ymin, ymax := instancer_bounds(inst.ys) or { return err }

	mut out := []u8{}
	instancer_wi16(mut out, i16(ncont))
	instancer_wi16(mut out, i16(xmin))
	instancer_wi16(mut out, i16(ymin))
	instancer_wi16(mut out, i16(xmax))
	instancer_wi16(mut out, i16(ymax))
	for e in inst.end_pts {
		instancer_w16(mut out, u16(e))
	}
	instancer_w16(mut out, 0) // instructionLength

	mut flags := []u8{cap: npoints}
	mut xb := []u8{}
	mut yb := []u8{}
	for i in 0 .. npoints {
		mut f := u8(0)
		if on_curve.len != 0 && on_curve[i] {
			f |= 0x01
		}
		dx := if i == 0 { inst.xs[0] } else { inst.xs[i] - inst.xs[i - 1] }
		dy := if i == 0 { inst.ys[0] } else { inst.ys[i] - inst.ys[i - 1] }
		if dx == 0 {
			f |= 0x10
		} else if dx >= -255 && dx <= 255 {
			f |= 0x02
			if dx > 0 {
				f |= 0x10
			}
			mut mag := dx
			if mag < 0 {
				mag = -mag
			}
			xb << u8(mag)
		} else {
			instancer_wi16(mut xb, i16(dx))
		}
		if dy == 0 {
			f |= 0x20
		} else if dy >= -255 && dy <= 255 {
			f |= 0x04
			if dy > 0 {
				f |= 0x20
			}
			mut mag := dy
			if mag < 0 {
				mag = -mag
			}
			yb << u8(mag)
		} else {
			instancer_wi16(mut yb, i16(dy))
		}
		flags << f
	}

	mut i := 0
	for i < npoints {
		mut j := i + 1
		for j < npoints && flags[j] == flags[i] {
			j++
		}
		mut run := j - i
		for run > 0 {
			chunk := imin(256, run)
			if chunk == 1 {
				out << flags[i]
			} else {
				out << (flags[i] | 0x08)
				out << u8(chunk - 1)
			}
			run -= chunk
		}
		i = j
	}
	out << xb
	out << yb
	return out
}

// instancer_bounds answers the i16 extremes of one coordinate array, refusing
// an outline the simple glyf header cannot hold.
fn instancer_bounds(vals []int) !(int, int) {
	mut lo := vals[0]
	mut hi := vals[0]
	for v in vals {
		if v < lo {
			lo = v
		}
		if v > hi {
			hi = v
		}
	}
	if lo < -32768 || hi > 32767 {
		return error('instancer: outline coordinate ${lo}..${hi} is outside i16 range')
	}
	return lo, hi
}

fn instancer_w16(mut out []u8, v u16) {
	out << u8(v >> 8)
	out << u8(v & 0xff)
}

fn instancer_w32(mut out []u8, v u32) {
	out << u8((v >> 24) & 0xff)
	out << u8((v >> 16) & 0xff)
	out << u8((v >> 8) & 0xff)
	out << u8(v & 0xff)
}

fn instancer_wi16(mut out []u8, v i16) {
	instancer_w16(mut out, u16(v))
}
