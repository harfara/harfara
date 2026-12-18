# module sources


## Contents
- [Constants](#Constants)
- [attr_number](#attr_number)
- [designspace_read](#designspace_read)
- [designspace_read_file](#designspace_read_file)
- [designspace_write](#designspace_write)
- [designspace_write_file](#designspace_write_file)
- [num_text](#num_text)
- [parse_number](#parse_number)
- [plist_document](#plist_document)
- [plist_pairs_document](#plist_pairs_document)
- [plist_root](#plist_root)
- [ufo_read](#ufo_read)
- [ufo_read_fontinfo](#ufo_read_fontinfo)
- [ufo_read_glif](#ufo_read_glif)
- [ufo_read_glyph_contents](#ufo_read_glyph_contents)
- [ufo_read_layer_contents](#ufo_read_layer_contents)
- [ufo_write](#ufo_write)
- [ufo_write_fontinfo](#ufo_write_fontinfo)
- [ufo_write_glif](#ufo_write_glif)
- [ufo_write_glyph_contents](#ufo_write_glyph_contents)
- [ufo_write_layer_contents](#ufo_write_layer_contents)
- [xml_text](#xml_text)
- [AxisMap](#AxisMap)
- [Designspace](#Designspace)
- [DsAxis](#DsAxis)
- [DsDimension](#DsDimension)
- [DsInstance](#DsInstance)
- [DsLocation](#DsLocation)
- [DsSource](#DsSource)
- [OutNode](#OutNode)
- [PlistOutEntry](#PlistOutEntry)
- [UfoContour](#UfoContour)
- [UfoFont](#UfoFont)
- [UfoFontInfo](#UfoFontInfo)
- [UfoGlyph](#UfoGlyph)
- [UfoGlyphRef](#UfoGlyphRef)
- [UfoLayer](#UfoLayer)
- [UfoLayerRef](#UfoLayerRef)
- [UfoPoint](#UfoPoint)

## Constants
```v
const plist_doctype = '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">'
```

[[Return to contents]](#Contents)

## attr_number
```v
fn attr_number(attrs map[string]string, key string, what string) !f64
```

attr_number reads a required numeric attribute with a named reason.

[[Return to contents]](#Contents)

## designspace_read
```v
fn designspace_read(text string) !Designspace
```

[[Return to contents]](#Contents)

## designspace_read_file
```v
fn designspace_read_file(path string) !Designspace
```

[[Return to contents]](#Contents)

## designspace_write
```v
fn designspace_write(ds Designspace) string
```

[[Return to contents]](#Contents)

## designspace_write_file
```v
fn designspace_write_file(ds Designspace, path string) !
```

[[Return to contents]](#Contents)

## num_text
```v
fn num_text(value f64) string
```

num_text renders a coordinate or metric without a pointless .0 suffix. fontTools writes GLIF coordinates that way, and the canonical fixtures use the same form so a read/write cycle is byte-identical.

[[Return to contents]](#Contents)

## parse_number
```v
fn parse_number(raw string, what string) !f64
```

parse_number refuses strings that are not plain decimal numbers. f64() silently answers 0 for garbage, which would turn a malformed source into a plausible font, so validation happens before conversion.

[[Return to contents]](#Contents)

## plist_document
```v
fn plist_document(entries []PlistOutEntry) string
```

plist_document serializes sorted scalar dict entries.

[[Return to contents]](#Contents)

## plist_pairs_document
```v
fn plist_pairs_document(pairs [][2]string) string
```

plist_pairs_document serializes an array of (string, string) pairs, sorted by the first member. UFO uses this for layercontents.plist and for each layer's contents.plist.

[[Return to contents]](#Contents)

## plist_root
```v
fn plist_root(text string) !PlistValue
```

plist_root parses a plist document and answers its single top-level value.

[[Return to contents]](#Contents)

## ufo_read
```v
fn ufo_read(path string) !UfoFont
```

[[Return to contents]](#Contents)

## ufo_read_fontinfo
```v
fn ufo_read_fontinfo(text string) !UfoFontInfo
```

[[Return to contents]](#Contents)

## ufo_read_glif
```v
fn ufo_read_glif(text string) !UfoGlyph
```

[[Return to contents]](#Contents)

## ufo_read_glyph_contents
```v
fn ufo_read_glyph_contents(text string) ![]UfoGlyphRef
```

[[Return to contents]](#Contents)

## ufo_read_layer_contents
```v
fn ufo_read_layer_contents(text string) ![]UfoLayerRef
```

[[Return to contents]](#Contents)

## ufo_write
```v
fn ufo_write(font UfoFont, path string) !
```

[[Return to contents]](#Contents)

## ufo_write_fontinfo
```v
fn ufo_write_fontinfo(info UfoFontInfo) string
```

[[Return to contents]](#Contents)

## ufo_write_glif
```v
fn ufo_write_glif(glyph UfoGlyph) string
```

[[Return to contents]](#Contents)

## ufo_write_glyph_contents
```v
fn ufo_write_glyph_contents(refs []UfoGlyphRef) string
```

[[Return to contents]](#Contents)

## ufo_write_layer_contents
```v
fn ufo_write_layer_contents(refs []UfoLayerRef) string
```

[[Return to contents]](#Contents)

## xml_text
```v
fn xml_text(root OutNode, doctype string) string
```

xml_text serializes one root element with an XML declaration and an optional doctype line, and a trailing newline.

[[Return to contents]](#Contents)

## AxisMap
```v
struct AxisMap {
pub mut:
	input  f64
	output f64
}
```

[[Return to contents]](#Contents)

## Designspace
```v
struct Designspace {
pub mut:
	format    string
	axes      []DsAxis
	sources   []DsSource
	instances []DsInstance
}
```

[[Return to contents]](#Contents)

## DsAxis
```v
struct DsAxis {
pub mut:
	name    string
	tag     string
	minimum f64
	maximum f64
	default f64
	maps    []AxisMap
}
```

[[Return to contents]](#Contents)

## DsDimension
```v
struct DsDimension {
pub mut:
	name   string
	xvalue f64
}
```

[[Return to contents]](#Contents)

## DsInstance
```v
struct DsInstance {
pub mut:
	name        string
	family_name string
	style_name  string
	location    DsLocation
}
```

[[Return to contents]](#Contents)

## DsLocation
```v
struct DsLocation {
pub mut:
	dimensions []DsDimension
}
```

[[Return to contents]](#Contents)

## DsSource
```v
struct DsSource {
pub mut:
	filename string
	name     string
	location DsLocation
}
```

[[Return to contents]](#Contents)

## OutNode
```v
struct OutNode {
pub mut:
	name     string
	text     string
	attrs    map[string]string
	children []OutNode
}
```

[[Return to contents]](#Contents)

## PlistOutEntry
```v
struct PlistOutEntry {
	key  string
	tag  string
	text string
}
```

[[Return to contents]](#Contents)

## UfoContour
```v
struct UfoContour {
pub mut:
	points []UfoPoint
}
```

[[Return to contents]](#Contents)

## UfoFont
```v
struct UfoFont {
pub mut:
	info   UfoFontInfo
	layers []UfoLayer
}
```

[[Return to contents]](#Contents)

## UfoFontInfo
```v
struct UfoFontInfo {
pub mut:
	units_per_em int = 1000
	ascender     f64
	descender    f64
	family_name  string
	style_name   string
}
```

[[Return to contents]](#Contents)

## UfoGlyph
```v
struct UfoGlyph {
pub mut:
	name     string
	width    f64
	contours []UfoContour
}
```

[[Return to contents]](#Contents)

## UfoGlyphRef
```v
struct UfoGlyphRef {
pub mut:
	name string
	file string
}
```

[[Return to contents]](#Contents)

## UfoLayer
```v
struct UfoLayer {
pub mut:
	name   string
	dir    string
	glyphs []UfoGlyph
}
```

[[Return to contents]](#Contents)

## UfoLayerRef
```v
struct UfoLayerRef {
pub mut:
	name string
	dir  string
}
```

[[Return to contents]](#Contents)

## UfoPoint
```v
struct UfoPoint {
pub mut:
	x          f64
	y          f64
	point_type string
	name       string
	identifier string
	mass       f64
}
```

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:43
