# Migrating from HarfBuzz

HarfAra is written from the specifications, not ported — but it answers the
same questions, so a HarfBuzz caller can map its pipeline over call by call.
What changes is the shape of the answers, not their meaning.

| HarfBuzz | HarfAra | Notes |
| --- | --- | --- |
| `hb_buffer_add_utf8`, `hb_buffer_guess_segment_properties` | `text.runes()`, `.auto` base direction | Runes in, direction from the first strong character unless named |
| `hb_shape(font, buf, features)` | `layout.layout_paragraph(ctx, cps, dir, fs, em_px)` | One call shapes, positions and measures; the font comes from a fallback chain, not a single face |
| `hb_glyph_info_t.codepoint` | `glyph.gid` (`u16`) | Shaped ids are already font-local; the fallback font rides on the glyph |
| `hb_glyph_position_t.x_advance` | `glyph.advance` (`f64` px) | Design units scaled by `em_px / units_per_em`; no 26.6 fixed point anywhere |
| `x_offset`, `y_offset` | `glyph.x`, `glyph.y` | **Signs flip on y**: HarfBuzz y runs upwards, HarfAra y runs downwards on the line |
| `hb_feature_t` (`-liga`, `+dlig`) | `LayoutOptions.features` (`['-calt', '+dlig']`) | Same comma-free list spelled as strings; `calt`/`liga`/`clig` are on by default |
| `hb_direction_t` | `.ltr` / `.rtl` / `.auto` | `HB_DIRECTION_INVALID` has no counterpart; `.auto` reads the text |
| `hb_font_get_glyph` / cmap callbacks | built in | The cmap (formats 0, 4, 6, 12, 13, 14) ships with the font loader |
| `hb-subset` | `subset.subset_font(font, gids)` | Subset around shaped run ids; reload and re-shape to verify |

Three differences surprise every migrant once:

- **Y points down.** A mark 300 design units above its base is `y_offset = +300`
  in HarfBuzz and `y = -300 * scale` on a HarfAra line. Every conversion flips
  the sign exactly once, at the pass boundary — never in user code.
- **Advances already include kerning.** HarfBuzz reports pair kerns as
  advances too (`x_advance` folds them); HarfAra folds GPOS kerns, singles
  and (opt-in, elsewhere) legacy kern into `advance` the same way, so pen
  math is addition on both sides.
- **No per-call font funcs.** There is no `hb_font_funcs_t` to set: shaping,
  metrics and rasterization read the same parsed tables, and a caller that
  wants different outlines supplies a different `RasterBackend`, not
  callbacks into the shaper.

Shaping is measured against HarfBuzz per script beside uharfbuzz; every
remaining difference is recorded with its reason in
`tools/difftest/baseline.tsv`.
