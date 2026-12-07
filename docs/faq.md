# FAQ

Short answers to the questions every newcomer asks. Each links where the
long answer lives.

**Which direction does my paragraph take?**
`.auto` reads it from the first strong character (UAX #9 P2/P3); name
`.ltr` or `.rtl` when you know. Mixed text is split into isolating runs
first, so one call handles both directions — see
[the bidi guide](guides/bidi-and-arabic.md).

**Why did my mark land beside its letter instead of on it?**
A mark with no anchor rule for its pair stays at the pen. Check the script
first: mark rules live under per-script features, and a rule written for
another script never fires — see [Marks](../README.md#marks). A mark on a
fallback-seam (base and mark from different fonts) has no single table to
ask, and also stays put.

**Why does Latin land in the wrong font of my chain?**
A flat `FontSet` answers by coverage order: the first font that has the
codepoint wins, whatever the line "is in". Route by script instead with
`new_script_font_set` — see [Fonts](../README.md#fonts).

**Why does `AV` measure narrower than its two advances?**
Because the font kerns it: Amiri closes Latin `AV` by 62 design units
through GPOS, and the kern folds into the first advance. Asking about
`hmtx` advances is asking a different question than asking about the
shaped line — see [Kerning](../README.md#kerning).

**How do I rasterize at a fractional position?**
`font.rasterize(gid, em_px, sub_x, sub_y)` takes quarter-pixel bins (four
is one whole pixel); the bitmap's box hangs off the pen by `left` and
`top`. See [Rasterize glyphs](guides/rasterize-glyphs.md).

**Does vertical text work?**
Single columns stack downward (`LayoutOptions.vertical`), measured as a
column width plus length. Mongolian/Phags-pa faces are not pinned; see
[limitations](limitations.md).

**How do I handle emoji and variation selectors?**
Shape the pair, not the selector: U+2764 alone draws text, U+2764 U+FE0F
draws emoji, and the selector never becomes a glyph of its own — see the
[README section](../README.md#emoji-and-variation-sequences).

**Where do atlases and caches live?**
With you. `Font.rasterize` is pure in (font, gid, size, subpixel offset);
`shape.Cache` is the memo with the only honest key, and the engine never
sees it. Packing, quantize/gamma/blur and visual-order quads live in the
generic helpers (`raster/pack`, `raster/quantize`, `layout/iterator`).

**Can I call this from C?**
There is no C ABI to link against (deliberately removed; see
[limitations](limitations.md)). A C caller writes thin `@[export]`
wrappers over the V API.

**Can I subset / instantiate / convert fonts?**
Subsetting rebuilds glyf (and CFF/CFF2 through their own entry points) —
see [Subsetting](guides/subsetting.md). Variable fonts report axes and
instances and instance at caller-chosen coordinates — see
[Variable fonts](guides/variable-fonts.md). Source-to-font authoring
(UFO/designspace/FEA) lives in `tools/buildfont.v`. What cannot be rebuilt
is refused with its reason.

**Why does shaping differ from HarfBuzz on my text?**
Shape the same run through both and compare per cluster: most differences
are deliberate (lam-alef fusion, presentation-form cmap answers) and
recorded in `tools/difftest/baseline.tsv` with their reasons. An unrecorded
difference is a bug — file it with the failing values.
