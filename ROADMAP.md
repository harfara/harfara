# Roadmap — HarfAra

Status at 2026-11-30: **every schedulable item has landed.** Phase 1–14 and the
follow-up wave are committed and pushed; what remains is either blocked on an
external carrier/oracle or deliberately narrow, and each such limit is stated
below. The tree passes 123 test files with the master-built compiler, `v fmt -l`,
the import ratchet, three-platform CI and difftest 0 new / 0 stale.

Renamed 2026-11-23: vtext → HarfAra; imports are lowercase `harfara`. Entries
dated before the rename were measured under the old name; the published v0.1.0
release keeps the vtext names.

## How to read

- **landed** — committed, full suite green, difftest 0/0, pushed.
- **partial** — a real subset works and is pinned; the rest refusal-named or
  stated as a limit. Do not read this as full feature parity.
- **blocked** — scoped, but no carrier font or reference oracle exists.
- **removed / out of scope** — will not land; the reason is stated.

Every landed slice carried measured pins against a second implementation
(HarfBuzz, fontTools, FreeType, Pango, nanoemoji), a break-fix control that
neuters the mechanism and watches the test fail, and one reviewed commit.

## What is done

| Area | Evidence |
| --- | --- |
| sfnt/TTC, directory, cmap (incl. 13/14), metrics, boxes, raster | `font_test`, `stbtt_test` |
| WOFF1 read, WOFF2 read + write (pure-V brotli decoder/encoder) | `woff_test`, `woff2_test`, `woff2write_test` |
| Text round-trip: container + 11 parsed table overlays | `textfont_test` (30-font byte symmetry, fail-closed) |
| UAX #15/#9/#14/#29, case, grapheme, line/wrap/break/hyphen stack | conformance floors below |
| Arabic joining, GSUB/GPOS application, Indic/SE-Asian/Hangul/simple scripts | Phase 5–9 suites, HB pins |
| Variable instancing (static + partial), avar2, fvar/gvar writers | `varinstance_test`, varLib pins |
| CFF/CFF2 reader, raster, subset, CID subset/merge, CFF2→gvar (single-axis) | `cff*_test`, `cid_test`, `cff2var_test` |
| Builder, FEA compiler (GSUB + GPOS, incl. contextual `pos`), format conversion | builder/FEA/outline suites |
| COLR v1: solids, gradients, VarColor, transforms, clip boxes, CPAL | `color_paint_test`, `color_clip_test`, nanoemoji pins |
| Internal autohinter + opt-in 26.6 bytecode VM | `autohint_test`, `bytecode_test`, hintref |
| UFO v3 + designspace v5, Glyphs v3 source I/O, source→font CLI | `sources_test`, `glyphs_test`, `authoring_test` |
| Validation (11 stable-code checks) | `validate_test` (the gallery editor test moved with the gallery to harfara/examples) |
| Cursive attachment wired, Graphite reader + narrow pass | `cursive_test`, `graphite_test` |
| Caller-owned cache/atlas generics, modularity ratchet, profiler + perf fixes | Phase 10–12 suites |
| Provider lookup, inspection API | `match_test`, `inspect_test` (runnable examples now in harfara/examples) |

## Conformance floors

Asserted on every run — a drop fails the suite, not a review.

| Floor | Score | Run by |
| --- | --- | --- |
| UAX #14 `LineBreakTest.txt` (18.0.0) | 19,346/19,346 | `linebreak_conformance_test` |
| UAX #29 word / sentence | 1944/1944, 512/512 | `wordbreak_test` |
| `SpecialCasing.txt`; case table rows | 120 cases, 0 failed; 1601/1508/1578/16 | `case_test` |
| CJK ID-class / subset | 0 fail on 1,753 / 0 on 5,333 | `cjkbreak_test` |
| Differential shaping | 151 baseline entries, 0 new / 0 stale | `tools/difftest/compare.py` |

## History in one line per phase

| Phase | Closed | When |
| --- | --- | --- |
| 1–4 | Correctness gaps, reach, examples, tools | 2026-10 |
| 5–6 | Chaining format 1; modular split, one-way imports | 2026-10 |
| 7–9 | Full replacement on three runners; CFF/CFF2, variable, hinting, color, providers, all remaining scripts | 2026-10–11 |
| 10–12 | Standalone generics; modularity/extensibility; profiler + rival-parity fixes | 2026-11 |
| 13 | Carrier work: CFF2 reader/writer, Tibetan stacking, C API instancing, hintref leg | 2026-11-23 |
| 14 | Authoring queue below | 2026-11-24–29 |
| 14+ | Follow-up wave: WOFF2 write, bytecode, CFF2 var, clip boxes, cursive/contextual pos, Graphite, IFT, CID, Glyphs, nanoemoji, WASM evaluation, authoring CLI | 2026-11–30 |

## Phase 14 — authoring

Order R1→R4 held: round-trip → builder → feature compiler → variable. Semantics
follow fontTools/feaLib/varLib, API shape follows write-fonts, pipeline follows
fontmake/AFDKO.

| Slice | What landed |
| --- | --- |
| 14.0 | WOFF2 read; pure-V brotli encoder added later for write |
| 14.1 | Canonical container + raw hex (14.1a); overlays for head/hhea/maxp/hmtx/OS/2/post/name/cmap then fvar/avar/gasp (14.1b) |
| 14.2 | Builder + head/maxp/hhea/hmtx/glyf-loca/cmap/name writers |
| 14.3 | FEA → GSUB (single/ligature/chain-context) + GPOS (single/pair/contextual) |
| 14.4 | fvar/gvar writers; static and partial instancing; avar2 read |
| 14.5 | glyf ↔ CFF/CFF1 conversion (CFF2 default instance) |
| 14.6 | subset++ color closure and record pruning; directory-level merge |
| 14.7 | COLR v1 writing, gradients, VarColor, transforms, clip boxes |
| 14.8 | Internal autohinter |
| 14.9 | UFO v3 + designspace v5 source I/O |
| 14.10 | Structural validation module |
| 14.11 | Gallery glyph editor |

## Limits and blockers, precisely

| Item | State | Exact limit |
| --- | --- | --- |
| AAT `morx` | blocked | No committable carrier: Apple faces unredistributable, no OFL `morx` face known; a generated carrier would only prove reader against writer |
| Graphite shaping | partial | Tables and a narrow substitution/attachment pass work; no grengine oracle, so FSM rule order, real attachment values and collision/justification/bidi/glyph-metric passes refuse |
| Bytecode VM | partial | fpgm→prep→glyph runs in 26.6; x and advances reference-exact, a twilight-zone CVT/MIAP gap leaves y unmatched. Default path remains the autohinter |
| IFT | partial | IFT header + IFTP format-1 read/write with replace/add patches; no normative spec text found and fontTools `I_F_T_` is a stub, so interoperability is **not claimed**. Brotli/delta patches, removal and glyph-keyed patches refuse |
| CID-keyed CFF | implemented, synthetic carrier | Rebuild/merge pinned with fontTools on a carrier generated from OFL SourceSans3; no independent OFL CID face exists, so corpus coverage is not claimed |
| Cursive | implemented, synthetic carrier | Wired into the GPOS pass; corpus rules are vestigial, so no corpus shaping changes; pins come from a fontTools/HB fixture |
| Glyphs v3 | partial | Published v3 subset works, pinned to glyphsLib fixtures; Glyphs.app itself unavailable, so full real-world byte parity is not claimed |
| Nanoemoji | partial | 0.16.0 installed and run: byte-identical single-layer COLR/CPAL, two-layer tree parity, 80px rendering oracle. PaintTranslate format 14, Skia and 8px pixel equality are not claimed |
| CFF2 variable | implemented, single-axis | Multi-axis stores and curve-count changes refuse with reasons |
| Authoring | narrow tool | `tools/buildfont.v` builds static single-master fonts; no interpolation, composites, hinting or OS/2/post/GDEF |
| WASM | blocked by toolchain | V `a2ef86b -b wasm` cannot compile the module (`os.read_bytes`, `time.sys_mono_now`, `stbtt_*`, `free` have no wasm definitions). Pure probes run under V's runtime and Node; see `tools/wasm_check.v` and `testdata/blocked.txt` |
| C ABI | removed | Pure-V decision: a second API, test and distribution surface paid no engine gain |

## Decisions that bind future work

- Pure V: no C code, dependency or generated C. A C caller writes thin
  `@[export]` wrappers over the V API.
- Writer order is base-up: round-trip → builder → feature compiler → variable.
  A writer that cannot round-trip is a fixture-matches-reader failure.
- The gallery glyph editor, now in harfara/examples, is the only interactive surface; text editors stay
  out. The library ends at a positioned glyph with a coverage bitmap.
- Hinting is an internal autohinter with an opt-in bytecode VM, not a
  ttfautohint interface; the 13.3 hintref leg is the reference.
- Fail-closed readers: unknown formats or rebuild/raw disagreements are errors
  with reasons, never guessed glyphs.
- The caller owns glyph caches and atlases; `Font.rasterize` is pure in
  (font, gid, size, subpixel offset).

## Process

One reviewed commit per slice. Before each: master-built `v fmt -w` on every
touched file, `v fmt -l` clean, full diff read, targeted tests plus the full
suite with explicit `VJOBS` and a private `TMPDIR`, difftest 0 new / 0 stale.
Subagents own disjoint file sets; docs and the import ratchet are integrated by
the owner. Worktrees and branches are pruned after merge.

## Corpus

Fonts live in `testdata/fonts/`, each with its licence beside it (OFL except
Latin Modern Math, GFL). Tests read the committed corpus, not installed fonts;
rendered PNGs are gitignored. Conformance inputs are committed with the tables
generated from them.
