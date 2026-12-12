# module glyphs


## Contents
- [read](#read)
- [read_file](#read_file)
- [write](#write)
- [write_file](#write_file)
- [GlyphsAxis](#GlyphsAxis)
- [GlyphsFont](#GlyphsFont)
- [GlyphsGlyph](#GlyphsGlyph)
- [GlyphsInstance](#GlyphsInstance)
- [GlyphsKerning](#GlyphsKerning)
- [GlyphsLayer](#GlyphsLayer)
- [GlyphsMaster](#GlyphsMaster)
- [GlyphsMetricDef](#GlyphsMetricDef)
- [GlyphsMetricValue](#GlyphsMetricValue)
- [GlyphsNode](#GlyphsNode)
- [GlyphsPath](#GlyphsPath)

## read
```v
fn read(text string) !GlyphsFont
```

read parses a complete v3 .glyphs document. It is fail-closed: an unknown key is an error, not a field that quietly disappears on the next write.

[[Return to contents]](#Contents)

## read_file
```v
fn read_file(path string) !GlyphsFont
```

read_file reads a UTF-8 .glyphs file and parses it with read.

[[Return to contents]](#Contents)

## write
```v
fn write(font GlyphsFont) !string
```

write serializes a font to canonical v3 text. It fails closed on invalid models so callers cannot emit a document the reader would then refuse.

[[Return to contents]](#Contents)

## write_file
```v
fn write_file(font GlyphsFont, path string) !
```

write_file writes the canonical serialization to a UTF-8 .glyphs file.

[[Return to contents]](#Contents)

## GlyphsAxis
```v
struct GlyphsAxis {
pub mut:
	name   string
	tag    string
	hidden bool
}
```

[[Return to contents]](#Contents)

## GlyphsFont
```v
struct GlyphsFont {
pub mut:
	app_version    string = '3180'
	format_version int    = 3
	family_name    string
	units_per_em   int = 1000
	version_major  int = 1
	version_minor  int = 0
	axes           []GlyphsAxis
	metrics        []GlyphsMetricDef
	masters        []GlyphsMaster
	glyphs         []GlyphsGlyph
	instances      []GlyphsInstance
	kerning        []GlyphsKerning
}
```

[[Return to contents]](#Contents)

## GlyphsGlyph
```v
struct GlyphsGlyph {
pub mut:
	name       string
	unicodes   []int
	kern_left  string
	kern_right string
	exported   bool = true
	layers     []GlyphsLayer
}
```

[[Return to contents]](#Contents)

## GlyphsInstance
```v
struct GlyphsInstance {
pub mut:
	name         string
	axes_values  []f64
	kind         string // 'single' or 'variable'
	active       bool = true
	is_bold      bool
	is_italic    bool
	weight_class string
	width_class  string
}
```

[[Return to contents]](#Contents)

## GlyphsKerning
```v
struct GlyphsKerning {
pub mut:
	master_id string
	left      string
	right     string
	value     f64
}
```

[[Return to contents]](#Contents)

## GlyphsLayer
```v
struct GlyphsLayer {
pub mut:
	layer_id             string
	associated_master_id string
	width                f64
	paths                []GlyphsPath
}
```

[[Return to contents]](#Contents)

## GlyphsMaster
```v
struct GlyphsMaster {
pub mut:
	id            string
	name          string
	axes_values   []f64
	metric_values []GlyphsMetricValue
	visible       bool
}
```

[[Return to contents]](#Contents)

## GlyphsMetricDef
```v
struct GlyphsMetricDef {
pub mut:
	kind   string // 'ascender', 'cap height', 'x-height', 'baseline', 'descender', 'italic angle', or a custom name
	name   string
	filter string
}
```

[[Return to contents]](#Contents)

## GlyphsMetricValue
```v
struct GlyphsMetricValue {
pub mut:
	position  f64
	overshoot f64
}
```

[[Return to contents]](#Contents)

## GlyphsNode
```v
struct GlyphsNode {
pub mut:
	x      f64
	y      f64
	kind   string
	smooth bool
}
```

GlyphsNode.kind is the single character a v3 node tuple uses: l (on-curve line), o (off-curve), c (on-curve cubic) or q (on-curve quadratic). The optional trailing `s` in the file is the smooth flag.

[[Return to contents]](#Contents)

## GlyphsPath
```v
struct GlyphsPath {
pub mut:
	closed bool
	nodes  []GlyphsNode
}
```

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:43
