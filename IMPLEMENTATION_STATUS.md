# Implementation status — text-geometry slice (uncommitted work)

Worktree: this checkout at `origin/master` (`b1c35ad`, v0.2.0). The session
started in the stale `vtext` snapshot (detached at `1506ac0`, 138 commits
behind) and moved here — see "Baseline" below. Nothing is committed; all
changes below are uncommitted in this worktree. No tag, release, push, merge
or destructive git command was used.

## Baseline: what was verified, not assumed

- Fetched `origin/master` and counted `rev-list HEAD..origin/master` = 138:
  the starting snapshot was stale, so no code was written there.
- Read `origin/master:ROADMAP.md`: every schedulable item landed, 123 test
  files green on CI, difftest 0 new / 0 stale. Cursive is wired
  (`cursive_test.v`), WOFF2/brotli, FEA/builder, bytecode VM, Graphite,
  Glyphs/nanoemoji and the authoring CLI all landed upstream; the C API was
  deliberately removed (`536e4d7` "Remove the C face").
- Gaps confirmed missing at master before writing code: string entry points
  (all layout calls take `[]rune` only), hit-testing/caret/selection
  (only comments mention carets), and a runnable gg-coexistence proof.
  Legacy `kern` parsing is absent by deliberate refusal ("Refused by design"
  in README), not by oversight.
- Corpus scan with the library itself: 33 fonts under `testdata/fonts`,
  **zero** carry a `kern` table. Implementing legacy-kern shaping would be
  untestable against real fonts, so the refusal stands and is now pinned.

## Changes implemented

All additive; no public API changed shape, no behavior of existing calls
changed (verified by the regression runs below).

- `layout/geometry.v` (new): `Hit`, `SelectionRect`, `Line.hit_test`,
  `Line.caret_xy`, `Line.selection_rects`. Carets are logical 0..n; seams
  name both ends (paragraph side first); fusions never split (snap to the
  narrowest spanning boundary); every point maps somewhere (infallible).
- `layout/strings.v` (new): `_str` twins for layout/wrap/measure/ellipsize/
  break calls plus `byte_offset_of_rune`, whose byte walk replicates V's
  own `runes()` decoder 1:1 (adversarial battery pins truncation, overlongs,
  surrogates, >U+10FFFF, lone continuations).
- `shape/glyphs.v`: `Glyph.rtl` — embedding direction of the glyph's own
  run, stamped per glyph in `layout/layout.v` from `bidi.levels`. Needed
  because cluster arithmetic cannot tell a seam from a fusion (reordering
  puts non-adjacent clusters adjacent with either sign). Substitution
  copies structs, so fused/split products inherit it; the memo path
  re-stamps every use (its doc comment was corrected: the backing array
  *is* written through `for mut`, harmlessly).
- `layout/layout.v`: `Line.vertical` flag (horizontal/vertical was
  previously inferred; marks carry y offsets in horizontal lines too, so
  nothing else says it reliably). Set at construction; slices preserve it.
- `layout/linebreak.v`: `slice_for_column` sets `vertical: true`;
  hyphen/ellipsis synthetics inherit the neighbor run's `rtl`.
- `geometry_test.v`, `strings_test.v`, `legacy_kern_test.v`,
  `gg_coexist_test.v`, `kern_fold_test.v` (new): 11 + 4 + 2 + 1 + 3 test
  functions. Every absolute pin was hand-verified against probe output
  before asserting.
- `layout/kern.v`: kern/vkern folds land on the visually first glyph per
  pair's own run flags (was: the sequence's first letter for the whole
  mixed-direction sequence). Boundary pairs keep the caller's direction.
- `examples/caret/` (new): draws every caret bar + one selection highlight
  over LTR/RTL/mixed lines to `caret.png`, printing the caret table beside
  it (self-contained `paint.v` copy, per examples convention).
- `API.md`: string forms, `Line.vertical`, `Glyph.rtl`, geometry section.
  `README.md`: two "Supported" rows. `ROADMAP.md` untouched (owner-integrated).

## Break-fix controls (each reverted after failing red)

- geometry: within-run stop `max(a,b)` → `min(a,b)`: LTR/RTL/mixed tests
  fail (caret 1 at 35.424 instead of 22.016, …).
- strings: valid 4-byte length 4 → 3: `byte_offset_of_rune(emoji, 1)` is 3
  not 4, adversarial battery fails.
- kern: the scan asserts zero carriers — a corpus font gaining `kern`
  fails it by construction (message names the revisit).
- gg: the test fails to compile without `STBTT_STATIC` isolation and
  asserts ink on both copies at runtime.

## Validation executed (local; release V 0.5.2 + gcc)

Local builds require `VMODULES` to resolve `harfara` to the tree under
test — see "Infrastructure finding". With that set, private TMPDIR and
explicit `VJOBS`:

- `v -cc gcc test geometry_test.v` — pass.
- `v -cc gcc test strings_test.v` — pass.
- `v -cc gcc test legacy_kern_test.v` — pass.
- `v -cc gcc test gg_coexist_test.v` — pass (both stb copies link, both
  rasterize Amiri H with ink in one binary).
- `v -cc gcc test kern_fold_test.v` — pass (mixed-seq fold fixed).
- Regressions, all pass: `modularity_test`, `vertical_test`,
  `ellipsize_wrap_test`, `hyphen_wrap_test`, `align_test`,
  `layout_iterator_test`, `layout_test`, `gpos_kern_test`,
  `singlepos_apply_test`, `joining_gsub_test`, `bidi_test`,
  `cursive_test`, `glyph_test`, `inspect_test`, `profiler_test`.
- `v fmt -l` clean on every new/changed file; untouched tree files are
  also local-fmt clean (no version drift observed on the sampled files).
- Full suite (`tools/run_tests.v`, 127 files): **127 passed, 0 failed,
  0 blocked** (4 wasm self-skips by design). Includes the 5 new test
  files. Run with `VEXE`=release V + junction `VMODULES`, private TMPDIR.
- Differential shaping (`tools/difftest/compare.py`, 17 cases, 151
  baseline entries): **0 new, 0 stale** — with the kern-fold fix in the
  tree, so the fix moves no reference-measured output on the corpus.
  Pango legs skip aloud (no libpango on Windows); 19 pango entries
  reported unverifiable per the suite's own rule — CI's ubuntu runner
  owns that verdict.
- `examples/caret`: builds warning-free, prints the pinned caret tables,
  writes `caret.png` (gitignored).
- Perf gate: not runnable here by construction — `perf_check.py` fails
  missing rival rows, and the Pango/fc-match rivals need the pinned
  ubuntu stack. The gate's own docs name that runner; no local
  equivalent is honest. Added work per glyph is one level lookup + one
  flag store (no algorithmic change), so no perf record update.

NOT runnable here: master-built-V `fmt_check` (master V cannot emit C
with this gcc — GC headers; `v fmt` itself needs no C but this build
attempts it — plus the perf gate's quiet-box requirement and the
Windows/macOS runners.

## Infrastructure finding: module shadowing (actionable)

`import harfara.*` from a worktree **not** named `harfara` resolves to the
sibling `C:\Users\MR\Projects\harfara` checkout (parent-dir walk beats the
`v.mod` name), not to the tree under test. Consequences:

- `tools/run_tests.v` sets `VMODULES=C:\Users\MR\Projects` when unset, so a
  local run from any non-`harfara` directory silently tests the sibling.
- Repro commands that test THIS tree (used for every run above):

```powershell
$env:VMODULES='C:\Users\MR\AppData\Local\Temp\opencode\harfara-work-mod'  # holds a harfara junction -> this tree
$env:TMPDIR='C:\Users\MR\AppData\Local\Temp\opencode\harfara-work'        # private; also set TEMP/TMP
$env:VJOBS='2'
v -cc gcc test <file>_test.v
```

Recommend a runner guard (fail when `harfara` resolves outside the tree)
or running from a directory named `harfara`. The junction above is
deliberate and local-only.

## Pre-existing issue found and fixed (fully validated)

`layout_inner` computed one `rtl` per isolating run sequence from
`seq[0]` and handed it to `kern_pairs`, but a sequence spans mixed
directions (verified: one seq `[0..9]` for "Hello سلام"). Kern for the
minority run folded into the logically-first instead of the
visually-first glyph's advance (sums agreed, distribution did not). Fixed
per pair from the glyphs' own `rtl` flags (`layout/kern.v`; boundary pairs
keep the caller); `kern_fold_test.v` pins it on real Amiri GPOS rules.
Full-suite and difftest confirmation running — see Validation.

## Known limitations of the new APIs

- One caret per position (paragraph/strong side at seams); Pango's
  strong/weak pair is not modeled.
- No caret inside a ligature/combining sequence; snapped carets hit-test
  to the shared real stop (documented, pinned).
- `caret_xy`/`selection_rects` take logical rune indices; byte conversion
  is the caller's via `byte_offset_of_rune`.
- Vertical caret point is `(0, y)`; column x offsets are not modeled.
- RLM/invisible characters: positions beside them snap to the visible
  neighbor edge.

## Next engineering task

Done this slice: the kern-fold fix landed with `kern_fold_test.v`, the
full suite is green (127/127), difftest is 0 new / 0 stale, and the
`examples/caret` demo validates the geometry end to end. Remaining for
the owner: integrate (one reviewed commit, ROADMAP entry), and let CI's
ubuntu legs confirm the Pango entries plus the perf gate. Beyond that:
a strong/weak caret pair only if an editor caller needs it.
