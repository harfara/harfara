# HarfAra documentation

Start here. The [README](../README.md) is the front page (what it replaces,
quick start, limitations up front, performance, contributing); what follows
goes one level deeper.

- [Getting started](getting-started.md): install, first program, hello world.
  Easy Mode by default, the full API for advanced use.
- [Architecture](architecture.md): module map, dependency direction, and how
  a paragraph flows through the pipeline.
- Guides — one task per page, each with a complete runnable program, its
  expected output, and the test that pins it:
  - [Load a font](guides/load-font.md)
  - [Shape text](guides/shape-text.md)
  - [Lay out a paragraph](guides/layout-paragraph.md)
  - [Rasterize glyphs](guides/rasterize-glyphs.md)
  - [Bidi and Arabic](guides/bidi-and-arabic.md)
  - [Variable fonts](guides/variable-fonts.md)
  - [Color fonts](guides/color-fonts.md)
  - [Subset a font](guides/subsetting.md)
  - [Legacy fonts](guides/legacy-fonts.md)
- [API reference](api/README.md): generated from the doc comments in code
  (`tools/gen_docs.sh`); the hand-written companion is [API.md](../API.md).
- [Limitations and design decisions](limitations.md): what the engine will
  not do and what it cannot do yet, each with its reason and workaround.
- [Migrating from HarfBuzz](migration-from-harfbuzz.md): concept and call
  mapping for callers coming from a HarfBuzz stack.
- [FAQ](faq.md): short answers to the questions every newcomer asks.

Conventions used throughout: sizes are pixels of an em square (`em_px`)
unless points plus dpi are named; glyph ids are font-local (`u16`, zero is
`.notdef`); y runs downwards on a line and upwards in font design units, and
every conversion flips the sign exactly once, at the pass boundary.
