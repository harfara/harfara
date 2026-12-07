#!/bin/sh
# Regenerate docs/api from the modules' doc comments. Run from anywhere:
# the script relocates to the repository root first.
#
#   sh tools/gen_docs.sh
#
# Requires the V toolchain that builds this tree (CI installs it from
# source). Output is committed: docs/api/README.md explains the split
# between these generated files and the hand-written API.md, and the
# `api-docs` CI job warns when a run of this script would change what is
# committed.
#
# ucd is deliberately excluded: it holds generated data tables, not API
# surface (reach it through shape.Context.properties, documented under
# shape). Everything else public lands here, one file per module.
set -eu
cd "$(dirname "$0")/.."
mkdir -p docs/api
for mod in font shape layout raster subset easy providers sources glyphs validate brotli; do
	rm -f "docs/api/${mod}.md"
	v doc -f markdown -o docs/api "$mod"
done
