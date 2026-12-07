# Limitations and design decisions

Moved from the README on 2026-12-06 (PR `docs/readme-rewrite`): the README keeps
only the [summary](../README.md#limitations-and-design-decisions); this file is
the transparent record. Each item names its state, its reason, the workaround
where one exists, and where it is tracked. States follow
[ROADMAP.md](../ROADMAP.md#how-to-read): *triggered* lands when a font needs
it, *partial* works where pinned and refuses elsewhere, *blocked* has no
carrier or oracle, *removed* will not land.

## Not yet (triggered or partial)

| Item | State | Limit | Workaround | Tracked in |
| --- | --- | --- | --- | --- |
| AAT `morx` | blocked | No committable carrier: Apple faces are unredistributable, no OFL `morx` face is known; a generated carrier would only prove reader against writer | none — shaped only if a face arrives | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Full Graphite shaping | partial | Tables and a narrow substitution/attachment pass work; no grengine oracle, so FSM rule order, real attachment values and collision/justification/bidi/glyph-metric passes refuse | OpenType path shapes `AwamiNastaliq-Regular.ttf` instead | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Full TrueType bytecode interpreter | partial | `fpgm`→`prep`→glyph runs in 26.6 units; x and advances are reference-exact, a twilight-zone CVT/MIAP gap leaves y unmatched | default path is the internal autohinter; opt-in VM per glyph | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| IFT | partial | IFT header + IFTP format-1 read/write with replace/add patches; no normative spec text found and fontTools `I_F_T_` is a stub, so interoperability is not claimed | none | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Multi-axis CFF2 instancing | refused (scoped) | Single-axis only; curve-count changes refuse with reasons | single-axis `cff2var` conversion | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Full Glyphs.app parity | partial | Published v3 subset works, pinned to glyphsLib fixtures; Glyphs.app itself unavailable, so real-world byte parity is not claimed | none | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Nanoemoji (Skia, 8 px) | partial | 0.16.0 installed and run: byte-identical single-layer COLR/CPAL, two-layer tree parity, 80 px oracle; PaintTranslate format 14, Skia and 8 px pixel equality are not claimed | none | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| CID-keyed CFF corpus coverage | implemented, synthetic carrier | Rebuild/merge pinned with fontTools on a carrier generated from OFL SourceSans3; no independent OFL CID face exists, so corpus coverage is not claimed | none | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| WASM | blocked by toolchain | V `a2ef86b -b wasm` cannot compile the module (`os.read_bytes`, `time.sys_mono_now`, `stbtt_*`, `free` have no wasm definitions) | pure probes run under V's runtime and Node (`tools/wasm_check.v`, `testdata/blocked.txt`) | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |
| Authoring beyond the narrow path | narrow by choice | `tools/buildfont.v` builds static single-master fonts; no interpolation, composites, hinting or OS/2/post/GDEF | none | [ROADMAP](../ROADMAP.md#limits-and-blockers-precisely) |

## Refused by design

Named here so that a caller is not surprised by them.

- **Legacy `kern` by default.** Kerning is read from GPOS, which is where every font worth using puts it. A font that has only a `kern` table is drawn unkerned, and no corpus font carries one. There is no opt-in on this tree.
- **HarfBuzz bindings, or a port of anything.** Every part is written from the specifications ([GOAL.md](../GOAL.md#explicitly-not-goals)).
- **Full font authoring.** HarfAra reads, subsets and reports on fonts; beyond the narrow source builders, `otLib`-side tooling stays out ([GOAL.md](../GOAL.md#explicitly-not-goals)).
- **GPU atlases and hidden caches.** `Font.rasterize` is pure in (font, gid, size, subpixel offset); the caller rasterizes into its own buffer and keeps its own cache. `shape.Cache` is that memo with the only honest key already in it, and the engine never sees it.
- **Boxes, the cascade, painting.** The engine ends at a positioned glyph with a coverage bitmap; what stacks the lines owns the rest.
- **C ABI / prebuilt bindings.** Removed deliberately: a second API, test and distribution surface paid no engine gain. A C caller writes thin `@[export]` wrappers over the V API instead.
- **A text editor, or any interactive application.** The library is a library; the gallery glyph editor is the only interactive surface, and it stays outside the shaping path.
