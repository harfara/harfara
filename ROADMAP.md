# Roadmap — HarfAra

Status at 2026-11-29: **feature-complete for every schedulable item.** All
Phase 1–14 work that has a carrier font and a reference oracle has landed;
what is left is explicitly blocked below. The merged tree passes 110 test
files, `v fmt -l` and the import ratchet, three-platform CI, and difftest
0 new / 0 stale.

Renamed 2026-11-23: vtext → HarfAra. Imports are lowercase `harfara`. Dated
entries before the rename were measured under the old name; the published
v0.1.0 release keeps the vtext names.

## How to read

- **landed** — committed, full suite green, difftest 0/0, pushed.
- **blocked** — scoped, but missing a carrier font or a reference oracle;
  the exact blocker is stated. Not scheduled until that input exists.
- **deferred** — a deliberate narrower choice, with the reason stated.
- **refused / removed** — will not land; the reason is stated.

Every landed slice was held to the same gate: pins measured against a second
implementation (HarfBuzz, fontTools, FreeType, Pango), not invented; a
break-fix control that neuters the mechanism and watches the test fail; one
commit per slice; corpus-only examples with the licence text beside each font.

## What is done

| Area | State | Evidence |
| --- | --- | --- |
| sfnt/TTC containers, directory, cmap (incl. 13/14) | landed | `font_test`, CFF/CFF2 detection |
| WOFF1 + WOFF2 read + WOFF2 write (pure-V in-tree brotli decoder + encoder) | landed 7.9/8.1/14.0/write | `woff_test`, `woff2_test`, `woff2write_test` |
| Text round-trip: container + parsed table overlays | landed 14.1 | `textfont_test` (30-font byte symmetry, fail-closed blocks) |
| Metrics, boxes, unhinted raster, color, synth/LCD, stroke | landed | `stbtt_test`, raster suites, Pillow legs |
| Normalization (UAX #15), bidi (UAX #9), case (incl. tr/az) | landed | committee suites + conformance floors below |
| Arabic joining, GSUB/GPOS application, SinglePos, pair kern, chaining-1, class contexts | landed | joining/GSUB/GPOS suites |
| Grapheme, word/sentence engines; log attrs/caret pass | landed 8.2 | 1944/1944, 512/512, 853/853 |
| Line breaking (UAX #14) and all wrap modes | landed, 19,346/19,346 | `linebreak_conformance_test`, `align_test`, `hyphen_wrap_test`, `ellipsize_wrap_test` |
| Script/language override, common-base marks, vertical columns | landed 7.2/7.3 | `script_lang_test`, `commonbase_test`, `vertical_test` |
| Indic, SE-Asian, Hangul, simple alphabets; Khmer coeng fusions | landed HB-pinned | Phase 9 suites |
| CFF + CFF2 reader, raster backend, instancing, subset rebuild (CID supported via the CID entry point) | landed 7.9/13.x | `cff_test`, `cff2_test`, `subset_cff*_test`, `cid_test` |
| Variable instancing: static + partial, avar2 read | landed 7.10/14.4 | `varinstance_test`, 142,848 sweep, varLib pins |
| MATH reader + Face wiring; glyph closure + MATH subset closure | landed 8.7 | `math_test` |
| fontconfig match/sort/coverage; Core Text + DirectWrite providers | landed 8.8/7.8 | `match_test`, per-OS pin |
| Caller-owned cache, generic measure/iterate/pack/quantize/discovery | landed 7.11/10.x | `cache_test`, `raster_pack_test`, `raster_quantize_test` |
| Modularity ratchet, registry, feature order, profiler + perf fixes | landed 11.x/12.x | `modularity_test`, Phase 12 A/B |
| Builder, FEA compiler, format conversion, directory merge | landed 14.2/14.3/14.5/14.6c | builder/FEA/outline/merge suites |
| Internal autohinter | landed 14.8 | `autohint_test`, hintref leg |
| COLR v1 writing: solids, gradients, VarColor, transforms; CPAL | landed 14.7 | `color_paint_test`, fontTools paint pins |
| UFO v3 + designspace v5 source I/O | landed 14.9 | `sources_test`, byte-stable fixtures |
| Structural validation (11 stable-code checks) | landed 14.10 | `validate_test`, 33-font sweep |
| Gallery glyph editor (the one interactive surface) | landed 14.11 | `glyph_editor_test`, gallery selftest |
| Inspection API on `shape.Font`; 12 corpus-only examples | landed | `inspect_test`, `examples/` |
| C ABI, C usage guide, generated C bundles | removed 2026-11-24 | pure-V decision below |

## Conformance floors

Asserted on every run — a drop fails the suite, not a review.

| Floor | Score | Run by |
| --- | --- | --- |
| UAX #14 `LineBreakTest.txt` (18.0.0) | 19,346/19,346 | `linebreak_conformance_test` |
| UAX #29 word / sentence | 1944/1944, 512/512 | `wordbreak_test` |
| `SpecialCasing.txt`; case table rows | 120 cases, 0 failed; 1601/1508/1578/16 | `case_test` |
| CJK ID-class / subset | 0 fail on 1,753 / 0 on 5,333 | `cjkbreak_test` |
| `script`/`language` overrides, device deltas, chained-context ratchet | byte- and gid-pinned | `script_lang_test`, `gpos_device_test`, corpus |
| Differential shaping | 151 baseline entries, 0 new / 0 stale | `tools/difftest/compare.py` |

## History in one line per phase

| Phase | What closed | When |
| --- | --- | --- |
| 1 | Correctness gaps (NFD drift, mark/zero-width, kern, class-def) | 2026-10-16 |
| 2–4 | Language/platform reach, examples, tools | 2026-10 |
| 5–6 | Chaining format 1; modular split, one-way imports | 2026-10 |
| 7 | Full replacement on all three CI runners; CFF/CFF2, variable, hinting, color, providers, window shaping | 2026-10–11 |
| 8 | Rival parity sweep (HarfBuzz, fontTools, FreeType, Pango) | 2026-11 |
| 9 | Remaining scripts: Indic, SE-Asian, Hangul, simple alphabets | 2026-11 |
| 10 | Standalone vlib gaps as caller-owned generics | 2026-11 |
| 11 | Modularity ratchet, extensibility, profiler + measured fixes | 2026-11-18 |
| 12 | Rival parity: prefilter, mark skip, NFD ASCII, decoded Indic tables, bidi fast path, GPOS buckets; remaining candidates rejected with numbers | 2026-11-22 |
| 13 | Carrier-driven work: CFF2 reader/writer, Tibetan stacking, C API variable instancing, full bytecode reference leg | 2026-11-23 |
| 14 | Authoring queue below | 2026-11-24–29 |

## Phase 14 — authoring (all schedulable slices landed)

Order R1→R4 held: round-trip → builder → feature compiler → variable.
Semantics follow fontTools/feaLib/varLib, API shape follows write-fonts,
pipeline follows fontmake/AFDKO.

| Slice | Landed | What |
| --- | --- | --- |
| 14.0 | 2026-11-24 | WOFF2 read via vendored pure-V brotli decoder; write landed later with a pure-V quality-5 encoder from upstream encoder.v/lz.v |
| 14.1 | 2026-11-25/28/29 | 14.1a container + raw hex byte-symmetric; 14.1b overlays head/hhea/maxp/hmtx/OS/2/post/name/cmap then fvar/avar/gasp; fail-closed on rebuild disagreement |
| 14.2 | 2026-11-29 | Builder core, head/maxp/hhea/hmtx/empty glyf-loca/cmap4/minimal name writers; a from-scratch font loads, maps and names itself |
| 14.3 | 2026-11-29 | FEA subset → GSUB (single, ligature, chain-context) + GPOS (single, pair); integration pinned; 14.3g contextual `pos` via `compile_fea_contextpos`, pinned to feaLib/HB |
| 14.4 | 2026-11-29 | fvar + minimal gvar writers, static and partial instancing, avar2 read |
| 14.5 | 2026-11-29 | glyf → CFF1 and CFF/CFF2 → glyf (default instance), ink and fontTools pins |
| 14.6 | 2026-11-29 | subset++ COLR v0 layer closure + record pruning; `subset.merge_fonts` directory union; CID/IFT blocked below |
| 14.7 | 2026-11-29 | COLR v1 solids/layers + CPAL; linear/radial/sweep gradients, VarColor, transforms wired into `render_color` |
| 14.8 | 2026-11-29 | Internal autohinter: stem and blue-zone detection, monotone whole-pixel fit |
| 14.9 | 2026-11-29 | UFO v3 + designspace v5 I/O, canonical XML, byte-stable fixtures |
| 14.10 | 2026-11-29 | `validate/`: 11 stable-code structural checks, 33-font sweep |
| 14.11 | 2026-11-29 | Gallery glyph editor: drag points, toggle flags, rebuild sfnt |

## Not done, and why

| Item | State | Blocker |
| --- | --- | --- |
| AAT `morx` | blocked | No committable carrier: Apple faces unredistributable, no OFL `morx` face known, and a generated carrier would only prove reader against writer |
| Graphite | partial, full shaping blocked | `font/graphite*.v` parses Silf/Glat/Gloc/Feat/Sill (incl. LZ4 blocks) and runs a narrow substitution/attachment pass pinned on the committed Awami face; no grengine-class oracle exists in CI, so FSM rule order, real attachment values and collision/justification/bidi/glyph-metric passes are refused with reasons, and shaped output is self-consistent rather than reference-compared |
| Full TrueType bytecode interpreter | partial, opt-in | `font/bytecode.v` runs fpgm→prep→glyph in 26.6 with a wide opcode set; `HintMode.hint_bytecode` dispatches to it. X coordinates and advances match fontTools/FreeType hintref exactly on two carrier faces; a twilight-zone CVT/MIAP gap leaves y unmatched, and unsupported opcodes/features refuse with names. The default grid-fit path is unchanged |
| CID-keyed CFF subset/merge | implemented, synthetic carrier | `subset/cid.v` reads ROS/FDArray/FDSelect, rebuilds CharStrings/charset/FDSelect and merges CID fonts; pinned by fontTools 4.66.1 decompilation of a carrier generated at test time from OFL SourceSans3. No independent committable OFL CID face exists, so corpus coverage is not claimed |
| IFT | partial, interoperability unproven | `font/ift.v` reads/writes the `IFT ` header and an `IFTP` format-1 patch dictionary and applies replace/add patches through the builder; pins are synthetic only. No published spec text for `IFTP` was found (W3C IFT uses a different wire layout; fontTools `I_F_T_` is a stub), so byte parity with a second implementation is **not claimed** — the layout is documented in the file for audit. Brotli/delta patches, removal bits, glyph-keyed patches and format 2+ mapping tables still refuse |
| Nanoemoji equivalence | landed for the pinned subset | nanoemoji 0.16.0 was installed and run: single-layer COLR + CPAL are byte-identical to its output, two-layer COLR has decompiled-tree parity, and 80px rendering matches its COLR→SVG + resvg oracle exactly. `tools/nanoemoji_ref.py` regenerates pins when nanoemoji is on PATH and skips loudly otherwise. Format 14 PaintTranslate and broader transform/gradient/var paints remain refused; Skia renderer and 8px pixel equality are not claimed |
| Variable CFF2 → gvar/VarStore | implemented, single-axis | `font/cff2var.v` converts a single-axis CFF2 VarStore to embedded gvar tuples and rebuilds a variable sfnt; instanced outlines at four weights pinned against the CFF2 path, multi-axis and curve-count-changing stores refuse with reasons |
| COLR v1 clip boxes | landed | `font/color_clip.v` writes/parses the COLR ClipList (format 1) + ClipBox (FWORD edges, static and var) per OpenType 1.9.1 and fontTools 4.66.1, renders clipped via `render_colr_v1_clipped`; fontTools byte pins, break-fix |
| Cursive attachment wiring | landed, synthetic carrier | `font/cursive.v` applies entry-onto-exit joins and layout/kern.v folds it into the GPOS pass; corpus rules stay vestigial so no corpus shaping changes, pins are fontTools/HB on a synthetic GPOS fixture |
| 14.3g GPOS contextual `pos …' …` | landed | `compile_fea_contextpos` emits ChainContextPos format 3 with a nested lookup; fontTools/HB pins, one-rule edit and deletion; `compile_fea` keeps refusing it so the two compilers cannot be confused |
| WOFF2 write | landed | `font.woff2_write(data)` emits a WOFF2 with the 7-substream glyf transform for non-variable TrueType and null transforms elsewhere; fontTools 4.66.1 decompresses every committed font with identical outlines, metrics and cmap; hmtx stays byte-exact and untransformed |
| Glyphs-format I/O | landed for v3 subset | `glyphs/` leaf module reads/writes the published v3 text format (axes, masters, glyph outlines, advances, instances, kerning) with a canonical writer and oracle fixtures from glyphsLib 6.17.2; components, anchors, hints, custom parameters, classes/features, v2 and RTL/vertical kerning refuse with names. Glyphs.app itself was unavailable, so full real-world byte parity is not claimed |
| Full authoring toolchain | narrow tool landed; broad scope out of scope | `tools/buildfont.v` turns designspace v5 + UFO v3 + one FEA file into a checksummed static sfnt (single default master, simple outlines, head/maxp/hhea/hmtx/cmap/name/glyf/loca + GSUB/GPOS when rules exist), pinned by load/map/name/checksum/textfont symmetry. No variable/interpolation, composites, extra layers, hinting or OS/2/post/GDEF — fontmake/AFDKO-class authoring is not a goal |
| WASM | blocked by toolchain | V `a2ef86b -b wasm` cannot compile the font/text module: `shape/font.v:35:13 unknown function os.read_bytes` (also `time.sys_mono_now`, `stbtt_*` and `free` have no wasm definitions; `-os wasi/browser` are ABI aliases only). Runtimes exist and a pure 2,236-byte wasm probe runs under V's built-in runtime and Node, but no HarfAra artifact was produced. Reproducible with `tools/wasm_check.v`; the test skips loudly and is listed in `testdata/blocked.txt` |
| C ABI | removed | Pure-V module decision: a second API, test and distribution surface paid no engine gain |

## Decisions that bind future work

- Pure V: no C code, no C dependency, no generated C. A C caller writes its
  own thin `@[export]` wrappers over the V API.
- Writer order is base-up: round-trip before builder before feature compiler
  before variable. A writer that cannot round-trip is a fixture-matches-reader
  failure.
- The gallery's glyph editor is the only interactive surface; text editors
  stay out. The library ends at a positioned glyph with a coverage bitmap —
  boxes, cascade and painting belong to the caller.
- Hinting is an internal autohinter, not a ttfautohint interface; the 13.3
  hintref leg is the reference.
- Fail-closed readers: an unknown format or a rebuild/raw disagreement is an
  error with a reason, never a guessed glyph.
- The caller owns glyph caches and atlases; `Font.rasterize` is pure in
  (font, gid, size, subpixel offset).

## Process

One commit per slice, verified before commit, pushed after. Before each commit:
`v fmt -w` every touched V file with a master-built compiler (the local 0.5.2
formatter disagrees on some files), `v fmt -l` clean, full diff read, targeted
tests plus the full suite with explicit `VJOBS` and a private `TMPDIR`, and
difftest 0 new / 0 stale. Worktrees and branches are pruned after merge.
Agents own disjoint file sets; documentation and the ratchet are integrated by
the owner, not the slice agents.

## Corpus

Fonts live in `testdata/fonts/`, each with its licence text beside it (OFL
except Latin Modern Math, GFL). Every test reads the committed corpus, not
installed fonts; rendered PNGs are gitignored. Conformance inputs are committed
with the tables generated from them.
