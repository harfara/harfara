module sources

// UFO v3 source I/O, reading and writing the shaping-relevant subset.
//
// A UFO is a directory. This module reads fontinfo.plist (unitsPerEm,
// ascender, descender, family and style names), layercontents.plist, each
// layer's glyphs/contents.plist, and each .glif's outline: contours, points
// with type/name/identifier/mass, and the advance width. Everything written
// uses the canonical serializer in xmlout.v, so a read/write cycle is
// byte-identical for the committed fixtures.
//
// Constructs that would change the meaning of a glyph are refused rather
// than silently dropped: components, GLIF format other than 2, unknown
// outline children, and non-string layer/glyph names. Extra fontinfo keys
// are ignored — they are metadata, not shaping data.

import encoding.xml
import os

pub struct UfoFontInfo {
pub mut:
	units_per_em int = 1000
	ascender     f64
	descender    f64
	family_name  string
	style_name   string
}

pub struct UfoLayerRef {
pub mut:
	name string
	dir  string
}

pub struct UfoGlyphRef {
pub mut:
	name string
	file string
}

pub struct UfoPoint {
pub mut:
	x          f64
	y          f64
	point_type string
	name       string
	identifier string
	mass       f64
}

pub struct UfoContour {
pub mut:
	points []UfoPoint
}

pub struct UfoGlyph {
pub mut:
	name     string
	width    f64
	contours []UfoContour
}

pub struct UfoLayer {
pub mut:
	name   string
	dir    string
	glyphs []UfoGlyph
}

pub struct UfoFont {
pub mut:
	info   UfoFontInfo
	layers []UfoLayer
}

// ---- fontinfo.plist -------------------------------------------------------

pub fn ufo_read_fontinfo(text string) !UfoFontInfo {
	root := plist_root(text) or { return error('sources: fontinfo.plist: ${err}') }
	if root.kind != 'dict' {
		return error('sources: fontinfo.plist root is <${root.kind}>, expected <dict>')
	}
	mut info := UfoFontInfo{}
	for pair in root.pairs {
		match pair.key {
			'unitsPerEm' {
				info.units_per_em = pair.value.int_value() or { return error('sources: unitsPerEm: ${err}') }
			}
			'ascender' {
				info.ascender = pair.value.real_value() or { return error('sources: ascender: ${err}') }
			}
			'descender' {
				info.descender = pair.value.real_value() or { return error('sources: descender: ${err}') }
			}
			'familyName' {
				info.family_name = pair.value.string_value() or { return error('sources: familyName: ${err}') }
			}
			'styleName' {
				info.style_name = pair.value.string_value() or { return error('sources: styleName: ${err}') }
			}
			else {}
		}
	}
	if info.units_per_em <= 0 {
		return error('sources: unitsPerEm must be positive, got ${info.units_per_em}')
	}
	return info
}

pub fn ufo_write_fontinfo(info UfoFontInfo) string {
	return plist_document([
		PlistOutEntry{'ascender', 'real', num_text(info.ascender)}
		PlistOutEntry{'descender', 'real', num_text(info.descender)}
		PlistOutEntry{'familyName', 'string', info.family_name}
		PlistOutEntry{'styleName', 'string', info.style_name}
		PlistOutEntry{'unitsPerEm', 'integer', info.units_per_em.str()},
	])
}

// ---- layercontents.plist and glyph contents.plist ------------------------

pub fn ufo_read_layer_contents(text string) ![]UfoLayerRef {
	root := plist_root(text) or { return error('sources: layercontents.plist: ${err}') }
	if root.kind != 'array' {
		return error('sources: layercontents.plist root is <${root.kind}>, expected <array>')
	}
	mut refs := []UfoLayerRef{}
	for item in root.items {
		if item.kind != 'array' || item.items.len != 2 {
			return error('sources: each layer entry must be a pair of strings')
		}
		name := item.items[0].string_value() or { return error('sources: layer name: ${err}') }
		dir := item.items[1].string_value() or { return error('sources: layer directory: ${err}') }
		refs << UfoLayerRef{name, dir}
	}
	mut has_default := false
	for ref in refs {
		if ref.name == 'public.default' {
			has_default = true
		}
	}
	if !has_default {
		return error('sources: layercontents.plist has no public.default layer')
	}
	return refs
}

pub fn ufo_write_layer_contents(refs []UfoLayerRef) string {
	mut pairs := [][2]string{}
	for ref in refs {
		mut pair := [2]string{}
		pair[0] = ref.name
		pair[1] = ref.dir
		pairs << pair
	}
	return plist_pairs_document(pairs)
}

pub fn ufo_read_glyph_contents(text string) ![]UfoGlyphRef {
	root := plist_root(text) or { return error('sources: contents.plist: ${err}') }
	if root.kind != 'array' {
		return error('sources: contents.plist root is <${root.kind}>, expected <array>')
	}
	mut refs := []UfoGlyphRef{}
	for item in root.items {
		if item.kind != 'array' || item.items.len != 2 {
			return error('sources: each glyph entry must be a pair of strings')
		}
		name := item.items[0].string_value() or { return error('sources: glyph name: ${err}') }
		file := item.items[1].string_value() or { return error('sources: glyph file: ${err}') }
		refs << UfoGlyphRef{name, file}
	}
	return refs
}

pub fn ufo_write_glyph_contents(refs []UfoGlyphRef) string {
	mut pairs := [][2]string{}
	for ref in refs {
		mut pair := [2]string{}
		pair[0] = ref.name
		pair[1] = ref.file
		pairs << pair
	}
	return plist_pairs_document(pairs)
}

// ---- .glif ---------------------------------------------------------------

fn glif_contour(node xml.XMLNode) !UfoContour {
	mut points := []UfoPoint{}
	for child in element_children(node) {
		if child.name != 'point' {
			return error('sources: unknown outline child <${child.name}>, expected <point>')
		}
		attrs := child.attributes
		x := attr_number(attrs, 'x', 'point') or { return error('sources: point ${err}') }
		y := attr_number(attrs, 'y', 'point') or { return error('sources: point ${err}') }
		mut point := UfoPoint{ x: x, y: y }
		if ptype := attrs['type'] {
			point.point_type = ptype
		}
		if name := attrs['name'] {
			point.name = name
		}
		if identifier := attrs['identifier'] {
			point.identifier = identifier
		}
		if mass := attrs['mass'] {
			point.mass = parse_number(mass, 'point mass') or { return error('sources: point ${err}') }
		}
		for key in attrs.keys() {
			if key !in ['x', 'y', 'type', 'name', 'identifier', 'mass'] {
				return error('sources: unknown point attribute ${key}')
			}
		}
		points << point
	}
	return UfoContour{points}
}

fn glif_outline(node xml.XMLNode) ![]UfoContour {
	mut contours := []UfoContour{}
	for child in element_children(node) {
		match child.name {
			'contour' {
				contours << glif_contour(child)!
			}
			'component' {
				return error('sources: components are not supported in slice 1')
			}
			else {
				return error('sources: unsupported outline element <${child.name}>')
			}
		}
	}
	return contours
}

pub fn ufo_read_glif(text string) !UfoGlyph {
	doc := xml.XMLDocument.from_string(text) or { return error('sources: invalid glif XML: ${err}') }
	if doc.root.name != 'glyph' {
		return error('sources: expected <glyph>, got <${doc.root.name}>')
	}
	format := doc.root.attributes['format'] or { return error('sources: glif has no format attribute') }
	if format != '2' {
		return error('sources: glif format ${format} is unsupported, expected 2')
	}
	name := doc.root.attributes['name'] or { return error('sources: glif has no name attribute') }
	mut glyph := UfoGlyph{ name: name }
	for child in element_children(doc.root) {
		match child.name {
			'advance' {
				if 'height' in child.attributes {
					return error('sources: vertical advance is not supported in slice 1')
				}
				glyph.width = attr_number(child.attributes, 'width', 'advance') or { return error('sources: advance ${err}') }
			}
			'outline' {
				glyph.contours = glif_outline(child)!
			}
			else {
				return error('sources: unsupported glyph element <${child.name}>')
			}
		}
	}
	return glyph
}

pub fn ufo_write_glif(glyph UfoGlyph) string {
	mut root := OutNode{
		name:  'glyph'
		attrs: {
			'name':   glyph.name
			'format': '2'
		}
	}
	root.children << OutNode{
		name:  'advance'
		attrs: {
			'width': num_text(glyph.width)
		}
	}
	if glyph.contours.len > 0 {
		mut outline := OutNode{ name: 'outline' }
		for contour in glyph.contours {
			mut cnode := OutNode{ name: 'contour' }
			for point in contour.points {
				mut attrs := map[string]string{}
				attrs['x'] = num_text(point.x)
				attrs['y'] = num_text(point.y)
				if point.point_type != '' {
					attrs['type'] = point.point_type
				}
				if point.name != '' {
					attrs['name'] = point.name
				}
				if point.identifier != '' {
					attrs['identifier'] = point.identifier
				}
				if point.mass != 0 {
					attrs['mass'] = num_text(point.mass)
				}
				cnode.children << OutNode{ name: 'point', attrs: attrs }
			}
			outline.children << cnode
		}
		root.children << outline
	}
	return xml_text(root, '')
}

// ---- whole UFO directory --------------------------------------------------

pub fn ufo_read(path string) !UfoFont {
	if !os.is_dir(path) {
		return error('sources: UFO path is not a directory: ${path}')
	}
	info_text := os.read_file(os.join_path(path, 'fontinfo.plist')) or { return error('sources: cannot read fontinfo.plist: ${err}') }
	info := ufo_read_fontinfo(info_text)!
	layers_text := os.read_file(os.join_path(path, 'layercontents.plist')) or { return error('sources: cannot read layercontents.plist: ${err}') }
	refs := ufo_read_layer_contents(layers_text)!
	mut layers := []UfoLayer{}
	for ref in refs {
		layer_dir := os.join_path(path, ref.dir)
		contents_text := os.read_file(os.join_path(layer_dir, 'contents.plist')) or { return error('sources: cannot read ${ref.dir}/contents.plist: ${err}') }
		glyph_refs := ufo_read_glyph_contents(contents_text)!
		mut glyphs := []UfoGlyph{}
		for glyph_ref in glyph_refs {
			glif_text := os.read_file(os.join_path(layer_dir, glyph_ref.file)) or { return error('sources: cannot read ${ref.dir}/${glyph_ref.file}: ${err}') }
			glyph := ufo_read_glif(glif_text)!
			if glyph.name != glyph_ref.name {
				return error('sources: ${glyph_ref.file} declares glyph ${glyph.name}, contents.plist says ${glyph_ref.name}')
			}
			glyphs << glyph
		}
		layers << UfoLayer{ name: ref.name, dir: ref.dir, glyphs: glyphs }
	}
	return UfoFont{ info: info, layers: layers }
}

pub fn ufo_write(font UfoFont, path string) ! {
	os.mkdir_all(path) or { return error('sources: cannot create UFO directory ${path}: ${err}') }
	os.write_file(os.join_path(path, 'metainfo.plist'), plist_document([
		PlistOutEntry{'creator', 'string', 'org.harfara.HarfAra'}
		PlistOutEntry{'formatVersion', 'integer', '3'},
	])) or { return error('sources: cannot write metainfo.plist: ${err}') }
	os.write_file(os.join_path(path, 'fontinfo.plist'), ufo_write_fontinfo(font.info)) or { return error('sources: cannot write fontinfo.plist: ${err}') }

	mut by_layer := map[string]UfoLayer{}
	for layer in font.layers {
		by_layer[layer.name] = layer
	}
	mut layer_names := by_layer.keys()
	layer_names.sort()
	mut layer_refs := []UfoLayerRef{}
	for name in layer_names {
		layer := by_layer[name]
		layer_refs << UfoLayerRef{layer.name, layer.dir}
		layer_dir := os.join_path(path, layer.dir)
		os.mkdir_all(layer_dir) or { return error('sources: cannot create layer directory ${layer_dir}: ${err}') }

		mut by_glyph := map[string]UfoGlyph{}
		for glyph in layer.glyphs {
			by_glyph[glyph.name] = glyph
		}
		mut glyph_names := by_glyph.keys()
		glyph_names.sort()
		mut glyph_refs := []UfoGlyphRef{}
		for glyph_name in glyph_names {
			glyph := by_glyph[glyph_name]
			file := '${glyph_name}.glif'
			glyph_refs << UfoGlyphRef{glyph_name, file}
			os.write_file(os.join_path(layer_dir, file), ufo_write_glif(glyph)) or { return error('sources: cannot write ${file}: ${err}') }
		}
		os.write_file(os.join_path(layer_dir, 'contents.plist'), ufo_write_glyph_contents(glyph_refs)) or { return error('sources: cannot write contents.plist: ${err}') }
	}
	os.write_file(os.join_path(path, 'layercontents.plist'), ufo_write_layer_contents(layer_refs)) or { return error('sources: cannot write layercontents.plist: ${err}') }
}
