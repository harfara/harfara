# Architecture

One library, separate parts. Each part owns its sources and its generated
data, exposes one job's API, and is measured against the incumbent for that
job. Nothing is pulled in by accident: a caller that only needs tables does
not pull in shaping, and one that only shapes does not pull in rasterization.

```
               ┌─────────────────────────────────────────┐
               │              harfara.shape              │  Context (decoded UCD,
               │  Context · Font · FontSet · Glyph        │  shaper, normalizer),
               │  joining · bidi · normalize · case      │  joining forms, fallback
               └───────────────┬─────────────────────────┘
                               │ uses
               ┌───────────────▼─────────────────────────┐
               │              harfara.font               │  sfnt/TTC containers,
               │  Face · GSUB · GPOS · cmap · var ·      │  cmap, metrics, substitution
               │  color · hint · subset inputs           │  + positioning application
               └───────────────┬─────────────────────────┘
                               │ uses
               ┌───────────────▼─────────────────────────┐
               │              harfara.ucd                │  generated UCD tables,
               │  Properties (decoded once)              │  no runtime fetching
               └─────────────────────────────────────────┘

harfara.layout → harfara.shape → harfara.font → harfara.ucd
```

Dependencies run one way. `harfara.raster` is a leaf below `font` (the box
and fill calls stay methods on `font.Face`, so `font` imports the leaf for
the data they trade in). `harfara.easy` sits above `layout` and calls the
same entry points a hand-written caller would. `harfara.subset`,
`harfara.sources`, `harfara.glyphs`, `harfara.validate` and `harfara.brotli`
are leaves that import no harfara module. No part imports a tool, and no
tool is imported. The seams are explicit interfaces rather than taste:
`FontSource` (where fonts come from), `RasterBackend` (box-for-gid plus
fill-this-buffer), `BreakPolicy` (UAX #14 plus hyphenation dictionaries),
the caller-owned glyph cache (font id, gid, size, subpixel — the only honest
key), and per-part options structs on the `LayoutOptions` pattern.

A paragraph flows through the pipeline in the order the specifications give,
and each pass knows exactly one thing:

1. **Normalize** (`shape/normalize.v`, UAX #15): decompose to canonical
   order, remembering the mapping back to the caller's indices, because a
   later mark must report the character it was written after.
2. **Bidirectional reorder** (`shape/bidi.v`, UAX #9): resolve the paragraph
   direction and runs; order glyphs for drawing later, in visual order.
3. **Join** (`shape/joining.v`, UAX #53): pick each Arabic letter's isolated,
   initial, medial or final shape; map presentation forms back to base glyphs
   so anchors resolve.
4. **Fallback** (`shape/glyphs.v`): look each shaped codepoint up through the
   `FontSet` chain, first coverage wins (or per-script routing with
   `new_script_font_set`).
5. **Substitute** (`font/gsub.v`): run each font's substitutions over its own
   run — ligatures and mark compositions are a property of the text's order,
   so this happens while the run is still logical.
6. **Position** (`font/gpos.v` via `layout/kern.v`, `layout/marks.v`): fold
   pair kerns into advances, single-positioning into advances and placements,
   cursive entry-onto-exit attachment, then anchor marks onto bases and marks
   onto marks.
7. **Place** (`layout/place.v`): accumulate advances into x, or stack a
   vertical column downward; spacing, tabs, alignment and justification adjust
   advances here, never positions.
8. **Measure and rasterize**: `measure_line` reads the ink extent; the caller
   rasterizes each glyph (`Font.rasterize`) into its own buffer and keeps its
   own cache (`shape.Cache` is that memo with the only honest key).

`GOAL.md` states the one paragraph that settles scope arguments;
`ROADMAP.md` tracks where each part stands; `API.md` is the full reference.
The module layout on disk mirrors the diagram above (`font/`, `shape/`,
`layout/`, `raster/`, `subset/`, `ucd/`, `easy/`); `tools/` holds the CLIs
and generators, `testdata/fonts` the
committed OFL corpus every claim is measured against. The runnable programs
that demonstrate the library live in [harfara/examples](https://github.com/harfara/examples).
