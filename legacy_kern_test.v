module harfara

import os
import harfara.shape

// The legacy `kern` table: read, never applied.
//
// Kerning in this engine comes from GPOS alone, which is where every corpus
// font keeps it. A font that carries only a `kern` table is drawn unkerned,
// deliberately: the old table overlaps GPOS pair positioning without matching
// its coverage rules, and folding both would double-apply adjustments that
// reference implementations apply once. This file pins that stance from both
// sides — no corpus font carries the table, and kerning still works through
// GPOS — so a font gaining a `kern` table fails loudly here instead of
// silently changing line widths.

fn kern_corpus_fonts() []string {
	mut out := []string{}
	for f in os.ls('testdata/fonts') or { return out } {
		if f.ends_with('.ttf') || f.ends_with('.otf') || f.ends_with('.woff') || f.ends_with('.woff2') {
			out << f
		}
	}
	return out
}

fn kern_skip(name string) {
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

fn test_legacy_kern_absent_from_corpus() {
	fonts := kern_corpus_fonts()
	assert fonts.len > 0, 'the corpus must exist for this scan to mean anything'
	mut carriers := []string{}
	for name in fonts {
		data := os.read_bytes(os.join_path('testdata/fonts', name)) or {
			assert false, '${name} is not readable: ${err}'
			continue
		}
		f := shape.load_font_bytes(data) or {
			assert false, '${name} does not load: ${err}'
			continue
		}
		if f.has_table('kern') {
			carriers << name
		}
	}
	assert carriers.len == 0, 'corpus fonts carry a legacy kern table: ${carriers} — revisit the GPOS-only rule instead of ignoring it'
}

fn test_legacy_kern_kerning_still_live() {
	// The refusal is about the source, not the effect: Amiri kerns Latin
	// AV pairs through GPOS, and that answer is unchanged.
	p := os.join_path('testdata/fonts', 'Amiri-Regular.ttf')
	if !os.exists(p) {
		kern_skip('Amiri-Regular.ttf')
		return
	}
	data := os.read_bytes(p) or { panic('${p} is not readable: ${err}') }
	f := shape.load_font_bytes(data) or { panic('Amiri-Regular.ttf: ${err}') }
	assert !f.has_table('kern'), 'Amiri carries no legacy kern table'
	assert f.kerns('latn', ''), 'Amiri kerns Latin pairs through GPOS'
}
