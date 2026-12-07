# HarfAra API reference

The caller-facing API of HarfAra: the V modules (`import harfara.*`). The
module is lowercase `harfara`; the brand is HarfAra. This file is the
reference; `README.md` is the tour and `USAGE.md` is the build-and-use guide.

Every signature here is taken from the tree, not invented. Where a part has a
conformance baseline, `ROADMAP.md` names it. Lower-level parsers and lookup
helpers are public too (the inspection tools are written against them); this
reference leads with the calls a caller reaches for and notes the deeper layer.

## Contents

- [Module map](#module-map)
- [Conventions](#conventions)
- [V API — shape](#v-api--shape)
- [V API — layout](#v-api--layout)
- [V API — raster](#v-api--raster)
- [V API — font, providers, subset, ucd](#v-api--font-providers-subset-ucd)

## Module map

| Import | Owns | Replaces |
| --- | --- | --- |
| `harfara.ucd` | Generated Unicode tables, decoded once into `Properties` | — (shared data) |
| `harfara.font` | Font data: sfnt/TTC/WOFF1/WOFF2 read and WOFF2 write, cmap, metrics, GSUB/GPOS, variation stores, the raster backend, text round-trip | FreeType load side, fontTools read side |
| `harfara.brotli` | Pure-V vendored brotli decoder + quality-5 encoder (no C); WOFF2 read and write use it | brotli's decoder and encoder |
| `harfara.shape` | `Context`, `Font`/`FontSet`/`Glyph`, normalization, bidi, joining, case mapping, inspection, cache | HarfBuzz core |
| `harfara.layout` | Line breaking, wrapping, measuring, alignment, vertical columns, log attrs, iterators | Pango layout math |
| `harfara.raster` | `GlyphBitmap` and the box-and-fill contract; color, LCD, synth, stroke, grid-fit, packing, quantize | FreeType render side, fontstash/stb coverage |
| `harfara.providers` | Per-OS font lookup (fontconfig / Core Text / DirectWrite) + generic discovery | fontconfig |
| `harfara.subset` | Glyph closure and font rebuild (glyf + CFF), directory-level merge | fontTools subsetter |
| `harfara.sources` | UFO v3 and designspace v5 source I/O (canonical XML, byte-stable) | UFO/designspace source files |
| `harfara.glyphs` | Glyphs v3 source I/O (canonical, fail-closed) | Glyphs.app source files |
| `harfara.validate` | Structural font QA: 11 stable-code checks with pass/warn/fail, aggregated summary | fontbakery (narrow subset) |
| `harfara` (root) | `trace_api.v` (stage-by-stage tracing) | — |

Dependencies run one way: `layout` → `shape` → `font` → `ucd`, with `raster` a
leaf below `font`. No part imports a tool. The import-direction ratchet
(`modularity_test.v`) enforces this on every run.

## Conventions

- **Fallible calls** return `!T` (an error you handle with `or { … }` or propagate
  with `!`) or `?T` (an optional: a value or `none`). A `?` answer of `none` is a
  result, not a failure — e.g. a font with no kerning rule for a pair.
- **Pixels vs design units.** Anything taking `em_px` works in pixels (the size of
  an em square). The raw OpenType queries `kern_offset`, `mark_offset`,
  `single_adjustment` and the MATH/variable helpers return **design units**: divide
  by `units_per_em()` and multiply by the pixel size to place them.
- **Ownership.** V values are reference-counted by the language; a `Font` loaded
  from a file owns its bytes.
- **The engine ends at a positioned glyph with a coverage bitmap.** Boxes, the
  cascade, painting and the glyph cache belong to the caller.

## V API — shape

`import harfara.shape`

### Context and fonts

```v
ctx := shape.new_context()                       // &Context — shared shaping state
font := shape.load_font_file('Amiri-Regular.ttf') or { panic(err) }  // !&Font
font := shape.load_font_bytes(data) or { panic(err) }                // !&Font
```

`Context` holds the decoded UCD `Properties` and the normalizer; create one and
reuse it across lines. `load_font_file`/`load_font_bytes` accept sfnt, TTC, WOFF1,
and WOFF2 (read and write through the pure-V brotli module).

### FontSet — the fallback chain

```v
fs := shape.new_font_set()                 // empty ordered chain
fs := shape.new_font_set_of(a, b, c)       // variadic convenience
fs.add(font)                               // append; first coverage wins
fs := shape.new_script_font_set(arabic, latin)  // route by script, not coverage
```

| Call | Answer |
| --- | --- |
| `fs.pick(cp rune) ?&Font` | first font covering `cp` (flat coverage order) |
| `fs.pick_in(ctx, cp) ?&Font` | script-aware pick (a script set routes by what the text is) |
| `fs.pick_script(ctx, cp, script) ?&Font` | pick under an explicit script |
| `fs.covers(cp) bool` | any font in the set has the glyph |
| `fs.len() int` | number of fonts |
| `fs.glyph(cp, em_px) Glyph` / `fs.glyph_in(ctx, cp, em_px) Glyph` | a positioned-ready `Glyph` for `cp` |

A per-script set with no primary/general is exactly a flat set, so `pick` and
`pick_in` agree in that case. The script test is the same generated table the
joining pass uses.

### Font — metrics, lookup, rasterization

`shape.Font` wraps a loaded face. The common calls:

```v
font.units_per_em() int
font.num_glyphs() int
font.is_monospaced() bool
font.ascent(em_px) f64
font.descent(em_px) f64
font.line_height(em_px) f64
font.glyph_index(cp rune) u16          // 0 is .notdef
font.codepoint_for(gid) ?rune          // reverse map; lowest codepoint, none for gid 0
font.has_glyph(cp) bool
font.glyph_advance(gid, em_px) f64     // pixels
font.rasterize(gid, em_px, sub_x, sub_y) raster.GlyphBitmap
```

Variation sequences (emoji vs text presentation):

```v
font.glyph_index_variation(cp rune, selectors []rune) u16  // no selector == glyph_index
font.has_variation_sequence(cp, selector) bool             // does this font know the pair
```

Variable fonts:

```v
font.set_var_coords(coords []f64) !     // instance at caller-chosen axis coordinates
font.var_coords() []f64
font.instanced_glyph_points(gid) !font.InstancedOutline
```

### Font — shaping queries (design units)

These ask what the font's OpenType rules do; they are reports and engine actions,
kept apart from the pipeline that applies them.

```v
font.kerns(script, lang) bool
font.kern_offset(left_gid, right_gid, script, lang) ?font.Offset2
font.vkern_offset(left_gid, right_gid, script, lang) ?font.Offset2   // vertical
font.has_legacy_kern() bool
font.legacy_kern_offset(left_gid, right_gid) ?int   // design units; GPOS-silent pairs only, behind KernOptions
font.context_placement(gids []u16, left, right, script, lang) ?font.Offset2
font.contextually_positions(script, lang) bool
font.mark_offset(mark_gid, base_gid, base_is_mark) ?font.Offset2
font.mark_offset_in(mark_gid, base_gid, base_is_mark, script, lang) ?font.Offset2
font.cursive_anchors(gid, script, lang) ?font.CursiveAnchors   // read, not applied
font.single_adjustment(gid, script, lang, extra, vertical) ?font.PairValue
font.shaped_glyph_index(gid, form, script, lang) u16
font.substitute_glyphs(glyphs, script, lang, em_px, …)         // what a run can reach
```

Ask about the glyphs the pipeline produced, not the letters in the text: two
letters that join shape into a different glyph, and a lam-alef is one glyph no
pair rule can name.

### Font — inspection

```v
font.tables() []TableInfo
font.has_table(tag) bool
font.outlines() string                  // 'glyf', 'CFF ', 'CFF2', or ''
font.num_lookups(table) int
font.features(table) []string           // the FeatureList, sorted
font.scripts(table) []string
font.cmap_counts() []int
font.glyph_class_counts() [5]int
font.is_variable() bool
font.variable_axes() []font.VariableAxis
font.variable_instances() []NamedInstance
font.variable_instance_names() []string
font.has_math() bool
font.math_pass(enabled) ?MathPass
```

`features` reads the FeatureList, not the features a run can reach — those differ
(a tag may be enabled only under a tagged language). What a *run* reaches is asked
through `substitute_glyphs`.

### Case mapping

```v
shape.to_upper(cps []rune, locale string) []rune
shape.to_lower(cps []rune, locale string) []rune
shape.to_title(cps []rune, locale string) []rune
```

Full UCD mappings including the 1-to-N rows (`ß`→`SS`) and the Turkish/Azeri
dotted-I rows. `locale` of `tr`/`az` selects the conditional rows; anything else
the unconditional ones.

### Cache — caller-owned glyph memo

```v
mut cache := shape.new_cache()
bm := cache.get_or_rasterize(font_id, font, gid, em_px, sub_x, sub_y)
cache.len() int
cache.clear()
```

`Font.rasterize` is pure in (font, gid, size, subpixel offset), so the caller
rasterizes each glyph once and reuses the bitmap. `font_id` is the caller's own
stable id for the font (nothing on `Font` is stable across calls). The cache is
unbounded; `clear()` evicts. Bitmaps share the cached coverage — treat them as
read-only. The engine never sees the cache.

## V API — layout

`import harfara.layout`

### Lay out, wrap, measure

```v
line := layout.layout_paragraph(ctx, cps, base_dir, fs, em_px)                 // Line
line := layout.layout_paragraph_with(ctx, cps, base_dir, fs, em_px, &opts)     // Line

lines := layout.wrap_paragraph(ctx, cps, base_dir, fs, em_px, max_width)       // []WrappedLine
lines := layout.wrap_paragraph_with(ctx, cps, base_dir, fs, em_px, max_width, &opts)
lines := layout.wrap_paragraph_with_policy(ctx, cps, base_dir, fs, em_px, max_width, &opts, policy)

m := layout.measure_paragraph(ctx, cps, base_dir, fs, em_px)                   // TextMetrics
m := layout.measure_paragraph_with(ctx, cps, base_dir, fs, em_px, &opts)

ops := layout.break_opportunities(ctx, cps, mandatory_first)                   // []BreakOpportunity
line := layout.ellipsize_line(ctx, cps, base_dir, fs, em_px, max_width, &opts, mode)
```

### String entry points

Every call above takes `[]rune` and reports clusters as indices into it.
The `_str` twins take a V `string` and decode it with `text.runes()` —
each invalid byte becomes one U+FFFD, never a panic — so `byte_offset_of_rune`
maps any answer back to source bytes:

```v
line := layout.layout_paragraph_str(ctx, text, base_dir, fs, em_px)          // Line
line := layout.layout_paragraph_str_with(ctx, text, base_dir, fs, em_px, &opts)
lines := layout.wrap_paragraph_str(ctx, text, base_dir, fs, em_px, max_width) // []WrappedLine
// ..._str_with, ..._str_with_policy, ellipsize_line_str, measure_paragraph_str(_with),
// break_opportunities_str — one for each rune form above
off := layout.byte_offset_of_rune(text, idx)   // byte offset of rune idx, -1 when out of range
```

- `cps []rune` is the caller's text; `base_dir` is `shape.Direction` (`.ltr`,
  `.rtl`, `.auto` reads the first strong character). Direction is an argument, not
  an option — one source for one decision.
- The whole paragraph is shaped once and lines are cut out of it, so trying a
  narrower width costs no extra shaping.
- `measure_paragraph` reports `min_content_width` (widest unbreakable unit,
  **excluding trailing spaces**) and `max_content_width` (no break taken; equals
  `layout_paragraph`'s `line.width`). Use the `_with` form when the box and the line
  must be sized with the same features/spacing.
- Wrapping handles three rules rather than leaving them to the caller: a space
  never ends a line, an over-wide word goes on a line of its own, and a newline
  ends the paragraph whatever the width.

### LayoutOptions

`layout.LayoutOptions` (all fields `pub mut`; the zero value is the defended
default — `calt`/`liga`/`clig` on, everything else off):

| Field | Type | Meaning |
| --- | --- | --- |
| `features` | `[]string` | discretionary features; `-tag` turns a default off, `+tag` names one |
| `script` | `string` | force every run under one OpenType script tag (empty = detect) |
| `language` | `string` | tagged language system (`'URD'`, not BCP 47 `ur`; empty = default) |
| `line_height` | `f64` | baseline-to-baseline px; 0 takes the font's own |
| `letter_spacing` | `f64` | added to each letter's advance (marks get none) |
| `word_spacing` | `f64` | added to each space's advance |
| `vertical` | `bool` | one column of vertical text |
| `align` | `Align` | `.left` `.center` `.right` `.justify` |
| `align_width` | `f64` | target width for a single line (wrapped lines use the wrap width) |
| `wrap_mode` | `WrapMode` | `.word` `.char` `.word_char` |
| `tab_stops` | `[]f64` | visual x positions a tab advances to (empty disables) |
| `legacy_kern` | `KernOptions` | legacy `kern` table; off by default, fills only GPOS gaps |

Justify stretches spaces, except on a uniform Arabic line where it inserts U+0640
tatweels at joining gaps and re-lays the text. The last wrapped line stays flush.

### Result types

```v
pub struct Line {
    glyphs []shape.Glyph   // visual order, ready to draw
    width f64              // total advance (column width in vertical mode)
    height f64             // column length (0 in horizontal mode)
    ascent, descent f64    // ink extent, marks included
    paragraph_level u8     // even = LTR, odd = RTL
    line_height f64        // resolved baseline-to-baseline distance
    vertical bool          // one vertical column, not one horizontal line
}

pub struct WrappedLine { line Line; from int; to int }   // half-open input range
pub struct TextMetrics { min_content_width, max_content_width, ascent, descent, line_height f64 }
pub struct BreakOpportunity { start int; is_mandatory bool; hyphen bool }

pub struct Glyph {
    gid u16; advance f64; x f64; y f64
    cluster int      // index of the input character this glyph came from
    is_mark bool     // shares its base's position, no advance
    rtl bool         // glyph belongs to a right-to-left run
}
```

`g.cluster` maps a glyph back to the text / a caret position; a ligature reports
the first character it covers. To split a line you already have, filter glyphs on
`cluster`, not on a glyph index.

### Text geometry: hit testing, carets, selections

Line coordinates: x from the line's left edge, y down from the baseline.
Carets are logical positions 0..n; a click maps to the nearest boundary, a
position inside a ligature snaps to the fusion's reachable edge, and a bidi
seam names the paragraph side first:

```v
hit := line.hit_test(x, y)               // Hit{ index, trailing, x, y }
cx, cy := line.caret_xy(pos)             // (x, 0), or (0, y) down a column
rects := line.selection_rects(start, end) // []SelectionRect, one per visual run
```

### Text segmentation and iterators

```v
layout.log_attrs(ctx, cps) []LogAttr                 // per-char caret/word/sentence flags
layout.grapheme_breaks(ctx, cps, opt) []bool
layout.word_breaks(cps, layout.word_tables(), opt) []bool
layout.sentence_breaks(cps, layout.sentence_tables(), opt) []bool
layout.advance_quads(line, atlas_w, atlas_h, origin) []GlyphQuad   // visual-order quads
layout.line_ink_box(line) (f64, f64, f64, f64)
```

## V API — raster

`import harfara.raster`

The contract is **box-and-fill**: `box_only` reports the ink box, `render_into`
fills a caller buffer. `Font.rasterize` returns a `GlyphBitmap`:

```v
pub struct GlyphBitmap {
    coverage []u8   // row-major, width*height bytes; 0 empty, 255 solid
    width, height int
    left int        // ink reach left of the pen
    top int         // ink reach above the baseline, positive up
}
bm.is_empty() bool
bm.ink(x, y) u8
```

Caller-owned generics (no FONS types, no hidden atlas):

| Area | Calls |
| --- | --- |
| Packing | `new_pack_atlas(w, h)`, `atlas.insert(w, h) ?(int, int)`, `atlas.reset(w, h)` |
| Quantize | `quantize_mono/gray2/gray4(src)`, `gamma_lut(contrast, gamma)`, `apply_lut(src, table)`, `blur_bitmap(src, radius)` |
| Synth | `apply_synth(src, opt)`, `embolden_bitmap(src, strength_px)`, `oblique_bitmap(src, slant)` |
| LCD | `to_lcd(src)`, `render_with_options(src, opt)` |
| Color | `tint_bitmap(src, rgba)`, `composite_layers(layers)`, `flatten_alpha(src)`; `font.build_colr_v1_paint(bases, variation)`, `parse_colr_paints(data)` and `Face.render_colr_v1_paint(..., coord)` for extended COLR v1 (gradients, VarColor, transforms) |
| Grid-fit | `grid_fit_bitmap(src)`, `grid_fit_bitmap_opt(src, opt)`, `fit_bitmap_to_box(src, box)` |
| Stroke | `stroke_outline(xs, ys, on_curve, end_pts, opt)`, `stroke_open_polyline(xs, ys, opt)` |
| Autohint | `font.default_auto_hint_options()`, `no_snap_auto_hint_options()`, `no_stem_snap_auto_hint_options()` + `Face.autohint_fit`, `Face.autohint_box`, `Face.autohint_rasterize` (14.8 internal hinter: detects stems and blue zones from the outline itself, remaps on/off-curve points together to whole pixels; deterministic, no ttfautohint dependency) |

## V API — font, providers, subset, ucd

### font (the data layer)

`import harfara.font` — mostly reached through `shape.Font`, but public for tools:
`parse_sfnt(data) !Sfnt`, `woff_to_sfnt(data) ![]u8`, `new_reader(data) Reader`
(bounds-checked big-endian reads), the GSUB/GPOS engines (`new_gsub`, `Gpos`
methods), variable instancing (`var_instance_glyph`, `var_blend_coords`), and the
stb_truetype backend (`Face.box_only`, `Face.render_into`, `Face.rasterize_glyph`).
CFF2 has a full pipeline now (inspection reader in `font/cff2.v`, raster backend
in `font/cff2raster.v`, non-default instancing over the shared VarStore reader,
subset rebuild in `subset/cff2.v`). Text round-trip
(`font/textfont.v`): `textfont_dump(data) !string` renders the sfnt container
as canonical text (version, size, search fields, then one `table` line per
table with file offset and raw hex), and `textfont_load(text) ![]u8` rebuilds
byte-identical bytes — directory order, offsets, zero padding, recomputed
checksums and head adjustment. TTC and WOFF containers are refused with the
reason (unwrap first). Parsed overlays (`font/textfont_parsed.v`, 14.1b wave
1): head, hhea, maxp, hmtx, OS/2, post, name and cmap additionally travel as
`begin TAG ... end TAG` blocks grouped after the table lines, in directory
order — kebab-case decimal fields, 16.16 Fixed as exact decimals, codepoints
as `0x` hex, byte runs as lowercase hex. Load rebuilds each block and refuses
any disagreement with the raw line; unknown blocks error, missing blocks fall
back to raw. Glyf, CFF, GSUB, GPOS and the rest stay raw. In-memory builder
(`font/builder.v`, 14.2a core): `new_builder(version)` plus `set(tag, bytes)`
per table, `build()` emitting a tag-sorted sfnt with recomputed search
fields, 4-aligned bodies, recomputed checksums and the head adjustment
patch — the subset assembly precedent, not the textfont stored layout. A
missing or short `head` is an error. Fixed-size table writers
(`font/build_tables.v`, 14.2b): `build_head(upem, bbox, loca_is_long)` (54
bytes, adjustment zeroed for the builder), `build_maxp(n)` (32-byte 1.0) and
`build_maxp_05(n)` (6-byte CFF form), `build_hhea(asc, desc, gap, metrics)`
(36 bytes); 14.2c adds `build_hmtx(advances, lsbs, metrics)` (long records
plus short tail bearings, tail advances replay the last long one) and
`build_empty_glyf_loca(n, long)` (empty glyf, all-zero loca). 14.2d adds the
variable-size writers: `build_cmap4(mappings) ![]u8` (BMP format 4 from
`CmapMapping{cp, gid}` sorted strictly increasing by codepoint; minimal
segments, idDelta when gid-cp is constant over a contiguous run, glyphIdArray
otherwise, 0xFFFF terminator; two encoding records (3,1) and (0,3) share one
subtable) and `build_name_minimal(family, style) ![]u8` (format 0, four Windows
Unicode English-US name IDs 1/2/4/6, UTF-16BE strings packed without gaps).
14.4a adds `build_fvar(axes, instances) ![]u8` (`VariableAxisSpec{tag,
minimum, deflt, maximum, flags, name_id}` and `InstanceSpec{subfamily_name_id,
flags, coords, postscript_name_id}`): the 16-byte header with axesArrayOffset
16, reserved 2 and axisSize forced to 20, one 20-byte axis record per axis
with design values rounded to exact 16.16 Fixed, and one instance record per
named point with an optional trailing PostScript name ID. Zero instances is
valid; tags must be four printable bytes, ranges must satisfy
minimum <= default <= maximum, and instance coordinates must be one per axis
inside that range. `build_name_with_extras(family, style, extras) ![]u8`
(`NameEntry{id, value}`) adds sorted Windows-Unicode records above ID 6 so
fvar's instance names resolve through `Font.variable_instances`;
`build_name_minimal` is the zero-extra form and stays byte-identical.
14.4a completes the variable writer with `build_gvar(peak, glyphs) ![]u8`
(`GvarGlyphDelta{dx, dy}`, one signed value per point including the four
phantoms; `gvar_f2dot14(v)` converts a normalized peak to F2DOT14): short
offsets, no shared tuples, one embedded tuple per nonempty glyph at `peak`
with a shared all-points run and zero/byte/word packed delta runs; an all-zero
glyph gets an empty variation range. `font/instancer.v` adds
`instantiate_static(font_bytes, coords) ![]u8`, which applies the same `var.v`
engine at the chosen coordinates, rebuilds glyf/loca/hmtx, removes
fvar/gvar/avar/HVAR, and prefers HVAR for advances when it is present. The
result loads through `shape.load_font_bytes` with `is_variable()` false and
matches `fontTools.varLib.instancer.instantiateVariableFont(..., static=True)`
at the pinned peak. Together with the earlier writers these build a font from
parameters that loads through `shape.load_font_bytes`, maps codepoints,
reports its family and exposes its axes and named instances.

14.4b adds `instantiate_partial(font_bytes, axis_limits) ![]u8` with
`AxisLimit{tag, coord}` (design units, one per axis to pin). Unnamed axes stay
variable: fvar/avar keep only those axes, gvar tuples lose the pinned columns
and have their deltas multiplied by the pinned tent scalar (fully instantiated
tuples become always-on gain tuples), HVAR is dropped so advances come from
gvar phantom deltas, and glyf/loca/hmtx are untouched. The result loads through
`shape.load_font_bytes` with `is_variable()` true and `variable_axes()` listing
the reduced space; pinning every axis folds to `instantiate_static`. Unknown
tags, duplicate pins and out-of-range coordinates are refused. `var_read_avar`
now reads avar 2.0 segment maps too: a v2 table with zero cross-axis offsets is
a plain per-axis warp and is applied like v1; a v2 table with a nonzero axis
index map or variation-store offset is refused (the cross-axis warp fold is a
scoped follow-up).
14.5a adds simple glyf → non-CID CFF1 conversion in `font/outline_conv.v`:
`glyf_to_cff(font_bytes) ![]u8` reads every glyph through `Face.glyph_outline`
(so composites arrive flattened), converts each quadratic contour to cubics,
and assembles an `OTTO` sfnt with head/hhea/maxp(0.5)/hmtx/cmap/name/CFF and no
glyf/loca. Its helpers are public for callers that only want a piece:
`quad_to_cubic(&GlyfOutline) ![]CffOp` (implied midpoints for off-curve runs,
then C1 = P0 + 2/3(Q-P0) and C2 = P1 + 2/3(Q-P1), rounded with `var_ot_round`),
`encode_charstring(ops) ![]u8` (unoptimized rmoveto/rlineto/rrcurveto/endchar,
no width operand), `cff_write_index(entries) ![]u8`, `cff_dict_int(out, v) !`
and `build_cff_table(outlines, num_glyphs, ps_name) ![]u8` (CFF 1.0, one Name
entry, one Top DICT with CharStrings/charset/Private, empty String and Global
Subrs INDEXes, format-0 charset, nominalWidthX = defaultWidthX = 0).
14.5b adds the reverse direction in the same file:
`cff_to_glyf(font_bytes) ![]u8` accepts a non-CID CFF1 font or a CFF2 font at
its default instance, reads every CharString through the CFF/CFF2 reader, and
rebuilds a `0x00010000` sfnt with head/hhea/maxp(1.0)/hmtx/cmap/name/glyf/loca.
Glyph ids, advances, cmap and names are preserved; short loca is used when all
byte offsets fit and long loca otherwise. Its public helpers are
`cubic_to_quad(&CffOutline, max_err) !GlyfOutline` (a port of fontTools' cu2qu
fitter, one cubic → n quadratics at one design unit by default, implied
on-curve midpoints left implicit), `cq_curve_to_quad(c []CqVec, max_err) ![]CqVec`
(the unrounded fit), `write_simple_glyph(&GlyfOutline) ![]u8`, and
`build_glyf_loca(glyphs) !([]u8, []u8, bool)` (padded bodies, offsets and the
loca format). CID-keyed CFF, TrueType input on the CFF writer and malformed outlines are
refused; single-axis CFF2 VarStore conversion lives in `font/cff2var.v`.

14.7a adds color table building in `font/color.v`: `build_cpal_v0(palettes,
num_entries) ![]u8` takes red-first `CpalColor` palettes and writes CPAL v0
(BGRA records, palette windows in order); `build_colr_v1(bases) ![]u8` takes
`ColrV1Base{base_gid, paint}` specs built from `colr_v1_solid(index, alpha)`
(F2Dot14, 0x4000 = 1.0), `colr_v1_glyph(gid, solid)`, `colr_v1_colr_glyph(base)`
and `colr_v1_layers(paints)`. It emits a 34-byte v1 header with the v0 arrays
omitted, BaseGlyphList and LayerList format 1 sorted/ordered by glyph id,
PaintColrLayers format 1, PaintGlyph format 10, PaintSolid format 2 and
PaintColrGlyph format 11; a one-layer base collapses to its glyph paint as
fontTools' LayerListBuilder does. `parse_colr` now reads that graph: formats
1/2/10/11 are accepted, every other format refuses with its number, and bad
offsets or a PaintSolid without a CPAL entry are errors. `Face.render_colr_v1`
is the fallible entry point; `Face.render_color` takes the v1 path for a base
that names one, so a scratch font built from these writers paints through the
same stb/tint/source-over path as v0. 14.7b adds linear/radial/sweep gradients
(and their VarColor forms), `PaintVarSolid` with a real ItemVariationStore +
DeltaSetIndexMap, and `PaintTransform` with inverse resampling;
`build_colr_v1_paint`, `parse_colr_paints` and `Face.render_colr_v1_paint` own
them, and `render_color` delegates extended graphs to that painter. Clip boxes are written by `font/color_clip.v`. Nanoemoji 0.16.0 equivalence is
pinned for the single-layer (byte-identical COLR/CPAL) and two-layer (tree
parity) subsets at 80px via `tools/nanoemoji_ref.py`; format 14 PaintTranslate
and broader transform/gradient/var paints still refuse. Reference pins live
in `tools/colorref.py` (fontTools 4.66.1 decompilation and a Python source-over
twin).

The feature compiler (`font/fea.v`) adds `compile_fea(text, glyph_order) !FeaResult`: a narrow FEA subset (`languagesystem <script4> <lang4>;`, glyph
classes, `feature <tag4> { ... } <tag4>;` and `lookup <name> { ... } <name>;`,
with `#` comments) compiled to GSUB and GPOS tables that `new_gsub` and
`new_gpos` parse and resolve. Named lookups take their indices from
declaration order; a feature's `sub` rules get one extra lookup, and a
`lookup <name>;` line names a declared one. Each lookup carries one
SingleSubst subtable: 14.3a emitted a no-op over glyph 0, and 14.3b emits
format 1 (one uniform signed delta over a sorted coverage) for equal-delta
rules and format 2 (an explicit substitute per covered glyph) when the deltas
inside a lookup differ. 14.3c emits GSUB type 4 LigatureSubst format 1 for
`sub A B [..] by C;` rules: the first glyphs form a sorted coverage, each
coverage index owns one LigatureSet, and each set writes its rules longest-first
so the engine's first match is the longest. A ligature needs single glyphs on
both sides — multiple right-hand glyphs and class operands are refused, as is
mixing single and ligature rules in one lookup. 14.3d emits GSUB type 6
ChainContextSubst format 3 for `sub A' lookup L1 B;` and `sub A B' lookup L1;`:
the marked glyph is the single input coverage, the other glyph is a lookahead
or backtrack coverage, and the one `SubstLookupRecord` names a declared lookup
at sequence index zero. The referenced lookup is still written as its own
standalone rule, and the feature names the chain lookup (not just the nested
one). Only one mark and one context glyph are accepted; `ignore`, multiple
marks, longer contexts, a missing mark and a mixture of contextual and other
rules in one lookup are refused. `sub` single rules work with a glyph or class
on either side (equal lengths when both are classes). 14.3e emits GPOS type 1
SinglePos format 1 for `pos <glyph> <n>;` (valueFormat 0x4, xAdvance) and
`pos <glyph> <x> <y> <ax> <ay>;` (only nonzero fields are named, in
xPlacement/yPlacement/xAdvance/yAdvance bit order) inside features and named
lookups: coverage is sorted, one value record follows the valueFormat before
the coverage, and a feature names its own pos lookup as it does for `sub`. A
source with only `sub` rules keeps the GPOS no-op scaffold, and a pos-only
source mirrors its lookups with a GSUB no-op scaffold. 14.3f emits GPOS type 2
PairPos format 1 for `pos <glyphA> <glyphB> <n>;` (and the four-slot angle
form): the first glyphs form a sorted coverage, each coverage index owns a
PairSet whose records are sorted by second glyph, and records are interleaved
as (secondGlyph, Value1, Value2) with valueFormat2 zero. One lookup holds
either SinglePos or PairPos rules, never both. Class operands (which feaLib
writes as PairPos format 2), contextual `pos`, a two-slot angle record, a third
glyph operand, a value outside signed 16 bits, and rules with disagreeing
records in one lookup are refused, as are unknown glyph and lookup names,
duplicate lookup names, unequal rule-list lengths, out-of-range deltas, mixed
GSUB/GPOS rule kinds and malformed syntax. The caller feeds `result.gsub` /
`result.gpos` to `Builder.set`.

14.3h closes the row with an integration gate (`fea_integration_test.v`, reference constants in
`tools/fearef.py`): a GSUB half (single, ligature and chain) and a GPOS half (SinglePos and PairPos)
are compiled separately — one source mixing `sub` and `pos` is refused — and installed together in a
scratch font built from the 14.2 writers. That font sums to 0xB1B0AFBA, round-trips byte-symmetrically
through `textfont_dump` / `textfont_load`, and shapes all five rule kinds to fontTools 4.66.1 /
HarfBuzz 0.56.2 pins at once. A one-rule byte edit moves only that rule's pinned rows; deleting the
SinglePos rule leaves `kern` declared with the effect absent. Contextual
`pos` is compiled by `compile_fea_contextpos` and installed alongside the
other GPOS rules.

### providers (optional, never linked by default)

`import harfara.providers`

```v
providers.discovery_order(inp DiscoveryInput) []string   // generic search order
providers.pick_first(cands, is_readable) string
providers.variant_path(font_path, kind) string
// Per-OS, each pinned on its own OS and answering none elsewhere:
providers.system_font(family) ?SystemFont                 // fontconfig / Core Text / DirectWrite
providers.system_fonts_sorted(family, limit) ?[]SystemFont // Linux ranked sort
```

### subset

`import harfara.subset`

```v
subset.subset_font(font, seed []u16) !Subset          // rebuild around the seed glyphs
subset.subset_font_with_keep(font, keep []bool) !Subset // break-fix rebuild from an explicit mask
subset.subset_cff_font(font, seed) !Subset            // CFF rebuild
subset.subset_cff2_font(font, seed) !Subset           // CFF2 rebuild
subset.merge_fonts(a, b []u8) ![]u8                    // directory-level union; shared tags must agree
subset.spans_of(font) map[string]Span
```

glyf, CFF and CFF2 rebuilds land; CID-keyed CFF has its own `subset_cid_font`
and `merge_cid_fonts` entry points. `.notdef` is always kept. The result loads
back through `load_font_bytes`; the tool verifies by reloading.

The glyph closure runs composites, substitutions, MATH and COLR v0 layers to a
fixpoint. A kept COLR base pulls in every layer outline it paints, and the
rebuilt COLR drops base and layer records that name dropped gids so no record
dangles; CPAL color records are carried intact because palette indices are not
glyph ids are preserved throughout. A COLR v1 table is still refused
by the subsetter: the 14.7a reader parses its paint graph for rendering, but
pruning only its v0 prefix would leave that graph naming records that no longer
exist. Malformed COLR/CPAL is refused for the same reason. Faces with no color
table subset exactly as before.

CID-keyed CFF1 has its own entry points: `subset_cid_font(font, keep_cids)`,
`subset_cid_with_keep(font, keep)` and `merge_cid_fonts(a, b)`. The rebuild
keeps CIDs and GIDs numbered as in the source (fontTools derives charset and
FDSelect lengths from CIDCount), rewrites CharStrings, charset and FDSelect,
and carries FDArray Private offsets through. The carrier used for pins is
generated at test time from a committed OFL name-keyed face — there is no
independent committable OFL CID face in the corpus, so corpus coverage is not
claimed. `subset_cff_font` stays the name-keyed entry point.

### validate

`import harfara.validate`

```v
summary := validate.validate(data)              // all registered checks on sfnt/WOFF bytes
summary = validate.validate_file(path) or { panic(err) }
ctx := validate.new_context(data)               // parse the directory once
codes := validate.all_checks()                  // stable check codes and their functions
one := validate.run_check(validate.code_loca_length, data)
summary.has_failures(); summary.has_warnings(); summary.text()
```

Each check returns `Result{code, severity, message}` with severity `pass`/`warn`/`fail`;
the codes are API, the messages are not. Checks prove only narrowly stated claims:
cmap format sanity (not mappings), non-empty in-bounds name records (not text
decoding), raw directory loca length (not the clamped parsed one). WOFF and WOFF2
inputs are unwrapped through `woff_to_sfnt` first. This module is asked "does the
file contradict the sfnt spec"; `tools/fontcheck.v` is asked "what can this engine
use" — different questions, neither a substitute for the other.

### sources

`import harfara.sources`

```v
font := sources.ufo_read(path) or { panic(err) }        // UFO v3 (fontinfo, layers, GLIF)
sources.ufo_write(font, out_path) or { panic(err) }
ds := sources.designspace_read_file(path) or { panic(err) }  // designspace v5
xml := sources.designspace_write(ds)                     // canonical, sorted attributes
```

XML is emitted in a fixed element and attribute order so a read→write round
trip is byte-identical: fixtures under `testdata/ufo-basic*` prove it, and the
sorted-output test reverses in-memory order and still matches them. Components,
GLIF formats other than 2, designspace `<rules>`, v3/v4 `location` attributes
and `yvalue` refuse with the reason. Glyphs-format I/O stays out (closed spec).

### WOFF2

`font.woff2_to_sfnt(data)` / `font.woff2_write(data)` read and write WOFF2
through the pure-V brotli module. Writing uses the seven-substream glyf
transform for non-variable TrueType and spec null transforms for variable/CFF;
`hmtx` stays byte-exact and untransformed. Unaligned or overlapping sfnt
offsets, containers and unknown flavors refuse with reasons. A font written
here loads through `shape.load_font_bytes` with identical outlines, metrics,
cmap and raster ink; fontTools 4.66.1 decompresses every committed font.

### ift

`import harfara.font`

```v
h := font.read_ift_header(data) or { panic(err) }
patches := font.read_iftp(table) or { panic(err) }
font.write_iftp(patches)                       // format 1, entries sorted by tag
out := font.apply_ift_patches(font_bytes) or { panic(err) }
```

The row layout is documented in `font/ift.v` and pinned only with synthetic
fixtures: no published normative text for `IFTP` was found and fontTools
4.66.1's `I_F_T_` is a stub, so **interoperability is not claimed**. Only
replace/add patches (flags 1/2) are applied; removal, brotli/delta patches,
glyph-keyed patches, compatibility ids, `IFTX` and format 2+ mapping tables
refuse with reasons.

### Bytecode and CFF2 variable conversion

`HintMode.hint_bytecode` is opt-in: `Face.bytecode_hinted_rasterize(gid, em_px,
sub_x, sub_y, opt)` and `bytecode_hinted_box` run the 26.6 VM over
`fpgm → prep → glyph`. `default_bytecode_options()` is the normal case;
`disabled_bytecode_options()` is the neutered control. X coordinates and
advances are reference-exact on the pinned carrier faces; a twilight-zone
CVT/MIAP gap leaves y unmatched, and unsupported opcodes refuse with the
opcode, range and byte offset. MINPS/MAXPS are execution-window options
because neither reference assigns them opcodes. `font.cff2_to_gvar(bytes)`
converts a single-axis CFF2 VarStore into a variable sfnt with embedded gvar
tuples; multi-axis stores refuse with the reason.

### Graphite

`import harfara.font`

```v
gf := font.parse_graphite(f.sfnt) or { return }   // Silf/Glat/Gloc/Feat/Sill
if gf.has_graphite() {
	sh := font.new_shaper(gf)
	slots := sh.shape_pass(1, gids) or { return } // narrow pass
}
```

Parsing is bounds-checked and handles the LZ4-compressed blocks in the
committed Awami face. The shaper covers a small VM (constants, arithmetic,
`NEXT`/`COPY_NEXT`, `PUT_GLYPH`/`PUT_SUBS`, attributes, features) and resolves
attachment into `GraphiteSlot.attached_to`. There is no grengine-class oracle
in CI, so shaped output is self-consistent rather than reference-compared, and
INSERT/DELETE/ASSOC, collision/kern, reverse, glyph-metric and unsupported
constraint passes refuse with the opcode or reason. Full document shaping is
not claimed.

### Sources-to-font CLI

`tools/buildfont.v` is a CLI, not a new public API:

```sh
v run tools/buildfont.v <sources.designspace> <features.fea|-> <out.ttf>
```

One default UFO master, simple GLIF 2 outlines, one FEA rule kind per file;
it emits `head`/`maxp`/`hhea`/`hmtx`/`cmap4`/`name`/`glyf`/`loca` and GSUB/GPOS
only when rules exist, with a verified whole-file checksum. Refusals name the
unsupported source construct. No interpolation, composites, variable fonts or
hinting.

### Glyphs

`import harfara.glyphs`

```v
gf := glyphs.read(text) or { panic(err) }
text2 := glyphs.write(gf) or { panic(err) }  // canonical, byte-stable
```

The published v3 text format is supported for axes, masters, glyph outlines,
advances, instances and LTR kerning. Unsupported structures (components,
anchors, hints, custom parameters, classes/features, v2, RTL/vertical kerning)
refuse with names. Correctness is pinned against glyphsLib 6.17.2 fixtures;
Glyphs.app itself was unavailable, so full byte parity is not claimed.

### ucd

`import harfara.ucd`

```v
props := ucd.new_properties()                 // decode the generated tables once
props.bidi_class_of(cp) BidiClass
props.joining_type_of(cp) JoiningType
props.script_tag_of(cp) string
props.line_break_of(cp) LineBreakClass
props.combining_class_of(cp) int
props.is_arabic_script(cp) bool
props.is_mark(cp) bool
```

No other part reads the UCD directly; they go through `Properties`.

## Stability

- `LayoutOptions` fields are **append-only**: new fields go at the end so
  existing offsets never move.
- The rebrand from `vtext` (2026-11-23) moved import paths and symbol names; the
  published v0.1.0 release keeps the old `vtext` names.
