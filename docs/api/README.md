# Generated API docs

This directory is output, not source: one Markdown file per module,
regenerated from the doc comments in code by `tools/gen_docs.sh`
(`v doc -f markdown`). Do not edit these files by hand — edit the doc
comment and regenerate.

```sh
sh tools/gen_docs.sh
```

`ucd` is deliberately excluded: it holds generated data tables, not API
surface (reach it through `shape.Context.properties`, documented under
`shape`). Everything else public in `font`, `shape`, `layout`, `raster`,
`subset`, `easy`, `providers`, `sources`, `glyphs`, `validate` and `brotli`
is here.

Coverage is a gate, not a hope: public functions, structs and enums carry
doc comments (currently above 90%; the count is re-measured whenever this
regenerates), and CI warns when a regeneration would change what is
committed.
