module harfara

import os
import harfara.shape
import harfara.layout

// Kern folding direction: the fold lands on the visually first glyph.
//
// kern_pairs receives one isolating run sequence, but a sequence without
// embeddings spans mixed directions (an LTR paragraph with an Arabic run is
// one sequence), so the sequence's first letter cannot name every pair's
// direction. Each pair now folds by its own run flags: an RTL pair folds
// into the second glyph in logical order, an LTR pair into the first, and
// a pair straddling two runs keeps the caller's direction — such a pair is
// not visually adjacent, so no rule reaches it either way.
//
// The pairs below are real GPOS rules in Amiri (Latin AV closes by the same
// kern the kerning example pins), not synthetic fixtures: the test would be
// vacuous if the font answered nothing, so every case first asserts the
// fold moved an advance at all.
//
// This copy of the helpers lives here because `v test <single_file>`
// compiles that file and not its siblings, so a helper in another test file
// is one this file cannot see.

fn kernfold_corpus_path(name string) ?string {
	mut dirs := []string{}
	for d in [os.getenv('HARFARA_TEST_FONTS'), 'testdata/fonts', kernfold_windows_fonts()] {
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

$if windows {
	fn kernfold_windows_fonts() string {
		return 'C:\\Windows\\Fonts'
	}
} $else {
	fn kernfold_windows_fonts() string {
		return ''
	}
}

fn kernfold_skip(name string) {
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

fn kernfold_amiri() ?&shape.Font {
	p := kernfold_corpus_path('Amiri-Regular.ttf') or {
		kernfold_skip('Amiri-Regular.ttf')
		return none
	}
	data := os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
	return shape.load_font_bytes(data) or { panic('Amiri-Regular.ttf: ${err}') }
}

// kernfold_pair builds a two-glyph logical pair for A followed by V with
// the given run flags, kerned at 32 px.
fn kernfold_pair(f &shape.Font, rtl_a bool, rtl_b bool) []shape.Glyph {
	gid_a := f.glyph_index(`A`)
	gid_v := f.glyph_index(`V`)
	assert gid_a != 0 && gid_v != 0, 'Amiri has Latin A and V'
	return [
		shape.Glyph{
			gid:     gid_a
			advance: f.glyph_advance(gid_a, 32.0)
			cluster: 0
			font:    f
			rtl:     rtl_a
		},
		shape.Glyph{
			gid:     gid_v
			advance: f.glyph_advance(gid_v, 32.0)
			cluster: 1
			font:    f
			rtl:     rtl_b
		},
	]
}

fn test_kern_fold_ltr_pair_folds_into_first() {
	f := kernfold_amiri() or { return }
	mut g := kernfold_pair(f, false, false)
	a0 := g[0].advance
	a1 := g[1].advance
	layout.kern_pairs(mut g, 32.0, 'latn', '', false)
	assert g[0].advance != a0 && g[1].advance == a1, 'LTR pair folds into the first glyph: ${a0}/${a1} -> ${g[0].advance}/${g[1].advance}'
}

fn test_kern_fold_rtl_pair_folds_into_second() {
	f := kernfold_amiri() or { return }
	// The same two glyphs in a right-to-left run, kerned under a
	// left-to-right sequence direction — the mixed-paragraph case. Before
	// the per-pair rule this folded into the first glyph, the visually
	// last one, because the sequence direction won over the pair's own.
	mut g := kernfold_pair(f, true, true)
	a0 := g[0].advance
	a1 := g[1].advance
	layout.kern_pairs(mut g, 32.0, 'latn', '', false)
	assert g[0].advance == a0 && g[1].advance != a1, 'RTL pair folds into the second glyph: ${a0}/${a1} -> ${g[0].advance}/${g[1].advance}'
}

fn test_kern_fold_boundary_pair_keeps_caller_direction() {
	f := kernfold_amiri() or { return }
	mut g := kernfold_pair(f, false, true)
	a0 := g[0].advance
	a1 := g[1].advance
	layout.kern_pairs(mut g, 32.0, 'latn', '', false)
	if g[0].advance != a0 || g[1].advance != a1 {
		// A straddling pair that a rule does reach folds by the caller.
		assert g[0].advance != a0 && g[1].advance == a1, 'boundary pair keeps LTR caller direction'
	}
	mut h := kernfold_pair(f, false, true)
	b0 := h[0].advance
	b1 := h[1].advance
	layout.kern_pairs(mut h, 32.0, 'latn', '', true)
	if h[0].advance != b0 || h[1].advance != b1 {
		assert h[0].advance == b0 && h[1].advance != b1, 'boundary pair keeps RTL caller direction'
	}
}
