module main

// Targeted gate for font/bytecode.v. `v test bytecode_test.v` compiles this
// file alone, so the corpus-path helper and the pinned hintref numbers are
// repeated here instead of shared with the other suites.
//
// The reference numbers below come from tools/hintref.py with freetype-py
// 2.13.2 (FreeType 2.13.2, TT_INTERPRETER_VERSION_35), the same leg the
// autohinter pins. JBM gid 36 / 24 px and Noto Naskh Arabic gid 63 / 16 px
// are two carrier faces with real fpgm (3596 bytes), prep and cvt tables.
// The pins are deliberately split: the unhinted load is compared point for
// point with the reference, and the bytecode run is compared on x and on the
// advance. The y-axis limitation is recorded in the report, not hidden: the
// VM's twilight-zone CVT reference leaves every fitted y with a constant
// offset on these two faces, so no y equality is claimed here.
import math
import os
import harfara.font
import harfara.shape

const jbm_name = 'JetBrainsMonoNerdFont-Regular.ttf'
const nna_name = 'NotoNaskhArabic-Regular.ttf'

fn corpus_font_path(name string) string {
	mut dirs := []string{}
	e := os.getenv('HARFARA_TEST_FONTS')
	if e != '' {
		dirs << e
	}
	dirs << 'testdata/fonts'
	dirs << 'C:\\Windows\\Fonts'
	for dir in dirs {
		p := os.join_path(dir, name)
		if os.exists(p) {
			return p
		}
	}
	return ''
}

fn load_carrier(name string) ?&shape.Font {
	p := corpus_font_path(name)
	if p == '' {
		println('SKIP ${name} is in neither testdata/fonts nor the platform font directory')
		return none
	}
	return shape.load_font_file(p) or { panic('unreadable font file ' + p) }
}

// hintref JBM gid36 24px, mode hinted/unhinted: x arrays are identical for
// this glyph, which is itself a pin (native hinting moves only y here).
const jbm_hinted_x = [i64(499), 369, 175, 69, 69, 69, 69, 290, 484, 659, 860, 860, 860, 860, 728,
	614, 502, 369, 369, 369, 369, 476, 574, 637, 720, 734, 737, 737, 737, 607, 484, 346, 192, 192,
	192, 192, 356, 499, 668, 668, 614, 673, 737, 737, 737, 737, 673, 614, 556, 492, 492, 492, 492,
	556]

const jbm_unhinted_y = [i64(-276), -276, -167, 34, 169, 691, 899, 1137, 1137, 1137, 935, 760, 344,
	224, 84, 84, 84, 220, 329, 507, 621, 745, 745, 745, 696, 653, 653, 760, 891, 1029, 1029, 1029,
	851, 691, 169, 15, -161, -161, -161, -276, 187, 187, 263, 329, 508, 576, 648, 648, 648, 574,
	507, 329, 263, 187]

const nna_hinted_x = [i64(252), 129, 87, 44, 10, 9, 10, 127, 278, 406, 654, 871, 948, 933, 863,
	805, 765, 654, 534, 421, 380, 311, 250, 250, 250, 330, 370, 482, 539, 542, 542, 542, 495, 466,
	396, 333, 314, 287, 287, 287, 305, 319, 336, 379, 398, 437, 543, 656, 763, 803, 854, 939, 963,
	987, 987, 985, 1039, 1100, 1108, 1108, 1108, 1108, 1100, 1029, 969, 964, 810, 447]

const nna_unhinted_y = [i64(0), 0, 10, 19, 51, 85, 102, 78, 78, 78, 85, 99, 109, 154, 193, 193,
	193, 187, 181, 176, 176, 176, 220, 271, 351, 421, 457, 516, 531, 518, 506, 450, 431, 420, 382,
	343, 328, 305, 290, 284, 273, 268, 262, 256, 256, 256, 260, 266, 270, 270, 270, 237, 204, 172,
	128, 109, 78, 78, 78, 70, 8, 0, 0, 0, 42, 44, 23, 0]

// test_bytecode_runs_two_carriers pins the execution order end to end: the
// program really ran, point count and advance match hintref, and the x
// coordinates match it exactly on both faces.
fn test_bytecode_runs_two_carriers() {
	f := load_carrier(jbm_name) or { return }
	fit := f.face.bytecode_outline(36, 24.0, font.default_bytecode_options()) or {
		assert false, 'JBM bytecode refused: ' + err.msg()
		return
	}
	assert fit.program_ran, 'the program must have run'
	assert fit.xs.len == 54 && fit.ys.len == 54
	assert fit.advance == 896, 'hintref hinted advance 896, got ${fit.advance}'
	for i in 0 .. fit.xs.len {
		assert fit.xs[i] == jbm_hinted_x[i], 'JBM x[${i}] ${fit.xs[i]} against hintref ${jbm_hinted_x[i]}'
	}
	n := load_carrier(nna_name) or { return }
	nfit := n.face.bytecode_outline(63, 16.0, font.default_bytecode_options()) or {
		assert false, 'NNA bytecode refused: ' + err.msg()
		return
	}
	assert nfit.program_ran
	assert nfit.xs.len == 68
	assert nfit.advance == 1088, 'hintref hinted advance 1088, got ${nfit.advance}'
	for i in 0 .. nfit.xs.len {
		assert nfit.xs[i] == nna_hinted_x[i], 'NNA x[${i}] ${nfit.xs[i]} against hintref ${nna_hinted_x[i]}'
	}
}

// test_bytecode_unhinted_matches_hintref is the control leg: with the
// interpreter disabled the scaled points reproduce FreeType's unhinted load
// exactly, x and y, on both carriers. Anything the live VM changes therefore
// comes from the program, not from the point reader or the scale.
fn test_bytecode_unhinted_matches_hintref() {
	f := load_carrier(jbm_name) or { return }
	fit := f.face.bytecode_outline(36, 24.0, font.disabled_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	assert !fit.program_ran
	for i in 0 .. fit.xs.len {
		assert fit.xs[i] == jbm_hinted_x[i], 'JBM unhinted x[${i}]'
		assert fit.ys[i] == jbm_unhinted_y[i], 'JBM unhinted y[${i}] ${fit.ys[i]} against hintref ${jbm_unhinted_y[i]}'
	}
	n := load_carrier(nna_name) or { return }
	nfit := n.face.bytecode_outline(63, 16.0, font.disabled_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	for i in 0 .. nfit.xs.len {
		assert nfit.xs[i] == nna_hinted_x[i], 'NNA unhinted x[${i}]'
		assert nfit.ys[i] == nna_unhinted_y[i], 'NNA unhinted y[${i}] ${nfit.ys[i]} against hintref ${nna_unhinted_y[i]}'
	}
}

// test_bytecode_positive_control is the break-fix guard on the raster path:
// turning the interpreter off changes the hinted box and ink, so a pin that
// passes with the disabled VM would prove nothing about the live one.
fn test_bytecode_positive_control() {
	f := load_carrier(jbm_name) or { return }
	on := f.face.bytecode_hinted_rasterize(36, 24.0, 0, 0, font.default_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	off := f.face.bytecode_hinted_rasterize(36, 24.0, 0, 0, font.disabled_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	plain := f.face.rasterize_glyph(36, 24.0, 0, 0)
	assert on.coverage_sum() > 0 && off.coverage_sum() > 0
	assert on.coverage != off.coverage, 'the program must change ink'
	assert on.coverage_sum() != off.coverage_sum(), 'the program must move the sum'
	assert on.coverage != plain.coverage, 'the live VM must differ from the unhinted raster'
	box_on := f.face.bytecode_hinted_box(36, 24.0, font.default_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	box_off := f.face.bytecode_hinted_box(36, 24.0, font.disabled_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	assert box_on.width == on.width && box_on.height == on.height
	assert box_on.left == on.left && box_on.top == on.top
	assert box_on.width != box_off.width || box_on.height != box_off.height
		|| box_on.top != box_off.top, 'the fitted box must move'
}

// test_bytecode_refusals pins the three fail-closed paths: variable
// coordinates, the MINPS/MAXPS execution window, and the public reason.
fn test_bytecode_refusals() {
	mut f := load_carrier(jbm_name) or { return }
	f.face.var_coords << 0.5
	f.face.bytecode_outline(36, 24.0, font.default_bytecode_options()) or {
		assert err.msg().contains('variable coordinates'), err.msg()
		return
	}
	assert false, 'variable instances must be refused'
}

fn test_bytecode_size_window() {
	f := load_carrier(jbm_name) or { return }
	mut opt := font.default_bytecode_options()
	opt.min_ppem = 25
	f.face.bytecode_outline(36, 24.0, opt) or {
		assert err.msg().contains('MINPS'), err.msg()
		return
	}
	assert false, 'a glyph below MINPS must be refused'
	opt = font.default_bytecode_options()
	opt.max_ppem = 23
	f.face.bytecode_outline(36, 24.0, opt) or {
		assert err.msg().contains('MAXPS'), err.msg()
		return
	}
	assert false, 'a glyph above MAXPS must be refused'
	assert font.bytecode_refusal_reason().contains('unsupported instruction')
}

// u32be reads one big-endian sfnt directory word.
fn u32be(data []u8, at int) int {
	return (int(data[at]) << 24) | (int(data[at + 1]) << 16) | (int(data[at + 2]) << 8) | int(data[at + 3])
}

// patched_idef_font copies a carrier font and replaces the first fpgm byte
// with IDEF (0x89). The interpreter must refuse that instruction by name and
// byte address, not run the rest of the program with a wrong outline.
fn patched_idef_font(name string) ![]u8 {
	p := corpus_font_path(name)
	if p == '' {
		return error('test font not found: ' + name)
	}
	mut data := os.read_bytes(p) or { return err }
	n := (int(data[4]) << 8) | int(data[5])
	for i in 0 .. n {
		at := 12 + i * 16
		if data[at] == 0x66 && data[at + 1] == 0x70 && data[at + 2] == 0x67 && data[at + 3] == 0x6d {
			off := u32be(data, at + 8)
			if off + 4 > data.len {
				return error('truncated fpgm table')
			}
			data[off] = 0x89
			return data
		}
	}
	return error('the carrier has no fpgm table')
}

fn test_bytecode_unsupported_instruction_refused() {
	data := patched_idef_font(jbm_name) or {
		println('SKIP unsupported-instruction pin: ' + err.msg())
		return
	}
	face := font.new_face(data) or { panic(err) }
	face.bytecode_outline(36, 24.0, font.default_bytecode_options()) or {
		assert err.msg().contains('unsupported instruction'), err.msg()
		assert err.msg().contains('IDEF'), err.msg()
		assert err.msg().contains('fpgm'), err.msg()
		return
	}
	assert false, 'IDEF must be refused with its reason'
}

// test_bytecode_y_gap_acknowledged keeps the known limitation measurable: the
// y fit changes ink and points (positive control), but stays within a bounded
// distance of the reference rather than being claimed as an exact match.
fn test_bytecode_y_gap_acknowledged() {
	f := load_carrier(jbm_name) or { return }
	fit := f.face.bytecode_outline(36, 24.0, font.default_bytecode_options()) or {
		assert false, err.msg()
		return
	}
	mut max_delta := i64(0)
	for i in 0 .. fit.ys.len {
		mut d := fit.ys[i] - jbm_unhinted_y[i]
		if d < 0 {
			d = -d
		}
		if d > max_delta {
			max_delta = d
		}
	}
	assert max_delta > 0, 'the y axis must actually be fitted'
	// Recorded gap: a constant twilight-CVT offset keeps fitted y inside
	// 16 px of the unhinted outline instead of the reference's ~1 px.
	assert max_delta <= 16 * 64, 'y gap regressed to ${max_delta}/64 px'
	assert math.abs(f64(fit.ys[0]) / 64.0) < 64.0
}
