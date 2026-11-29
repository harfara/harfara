module sources

// Designspace v5 source I/O.
//
// The useful subset is axes (with their maps), source and instance locations
// expressed as <dimension> elements, and the instance metadata names. v5's
// <rules> and any other container are refused rather than dropped: a design
// space with rules changes the interpolation semantics and silently ignoring
// it would produce a plausible but wrong variable font.

import encoding.xml
import os

pub struct AxisMap {
pub mut:
	input  f64
	output f64
}

pub struct DsAxis {
pub mut:
	name    string
	tag     string
	minimum f64
	maximum f64
	default f64
	maps    []AxisMap
}

pub struct DsDimension {
pub mut:
	name   string
	xvalue f64
}

pub struct DsLocation {
pub mut:
	dimensions []DsDimension
}

pub struct DsSource {
pub mut:
	filename string
	name     string
	location DsLocation
}

pub struct DsInstance {
pub mut:
	name        string
	family_name string
	style_name  string
	location    DsLocation
}

pub struct Designspace {
pub mut:
	format    string
	axes      []DsAxis
	sources   []DsSource
	instances []DsInstance
}

// ---- parsing --------------------------------------------------------------

fn read_axis(node xml.XMLNode) !DsAxis {
	attrs := node.attributes
	name := attrs['name'] or { return error('sources: axis has no name') }
	tag := attrs['tag'] or { return error('sources: axis ${name} has no tag') }
	minimum := attr_number(attrs, 'minimum', 'axis ${name}') or { return error('sources: axis ${err}') }
	maximum := attr_number(attrs, 'maximum', 'axis ${name}') or { return error('sources: axis ${err}') }
	default_value := attr_number(attrs, 'default', 'axis ${name}') or { return error('sources: axis ${err}') }
	if minimum > maximum {
		return error('sources: axis ${name} has minimum > maximum')
	}
	if default_value < minimum || default_value > maximum {
		return error('sources: axis ${name} default ${default_value} is outside its range')
	}
	mut axis := DsAxis{ name: name, tag: tag, minimum: minimum, maximum: maximum, default: default_value }
	for child in element_children(node) {
		if child.name != 'map' {
			return error('sources: unsupported axis child <${child.name}>')
		}
		input := attr_number(child.attributes, 'input', 'map') or { return error('sources: map ${err}') }
		output := attr_number(child.attributes, 'output', 'map') or { return error('sources: map ${err}') }
		axis.maps << AxisMap{input, output}
	}
	return axis
}

fn read_location(node xml.XMLNode) !DsLocation {
	mut location := DsLocation{}
	for child in element_children(node) {
		if child.name != 'dimension' {
			return error('sources: unsupported location child <${child.name}>')
		}
		if 'yvalue' in child.attributes {
			return error('sources: vertical dimension yvalue is not supported in slice 1')
		}
		name := child.attributes['name'] or { return error('sources: dimension has no name') }
		xvalue := attr_number(child.attributes, 'xvalue', 'dimension ${name}') or { return error('sources: dimension ${err}') }
		location.dimensions << DsDimension{name, xvalue}
	}
	return location
}

pub fn designspace_read(text string) !Designspace {
	doc := xml.XMLDocument.from_string(text) or { return error('sources: invalid designspace XML: ${err}') }
	if doc.root.name != 'designspace' {
		return error('sources: expected <designspace>, got <${doc.root.name}>')
	}
	format := doc.root.attributes['format'] or { return error('sources: designspace has no format attribute') }
	if format != '5.0' {
		return error('sources: designspace format ${format} is unsupported, expected 5.0')
	}
	mut ds := Designspace{ format: format }
	for child in element_children(doc.root) {
		match child.name {
			'axes' {
				for axis_node in element_children(child) {
					if axis_node.name != 'axis' {
						return error('sources: unsupported axes child <${axis_node.name}>')
					}
					ds.axes << read_axis(axis_node)!
				}
			}
			'sources' {
				for source_node in element_children(child) {
					if source_node.name != 'source' {
						return error('sources: unsupported sources child <${source_node.name}>')
					}
					attrs := source_node.attributes
					filename := attrs['filename'] or { return error('sources: source has no filename') }
					name := attrs['name'] or { return error('sources: source ${filename} has no name') }
					if 'location' in attrs {
						return error('sources: v3/v4 location attribute is not supported, use <location>')
					}
					locs := element_children(source_node)
					if locs.len != 1 || locs[0].name != 'location' {
						return error('sources: source ${name} needs exactly one <location>')
					}
					ds.sources << DsSource{filename, name, read_location(locs[0])!}
				}
			}
			'instances' {
				for instance_node in element_children(child) {
					if instance_node.name != 'instance' {
						return error('sources: unsupported instances child <${instance_node.name}>')
					}
					attrs := instance_node.attributes
					name := attrs['name'] or { return error('sources: instance has no name') }
					if 'location' in attrs {
						return error('sources: v3/v4 location attribute is not supported, use <location>')
					}
					mut family_name := ''
					if value := attrs['familyName'] {
						family_name = value
					}
					mut style_name := ''
					if value := attrs['styleName'] {
						style_name = value
					}
					locs := element_children(instance_node)
					if locs.len != 1 || locs[0].name != 'location' {
						return error('sources: instance ${name} needs exactly one <location>')
					}
					ds.instances << DsInstance{
						name:        name
						family_name: family_name
						style_name:  style_name
						location:    read_location(locs[0])!
					}
				}
			}
			else {
				return error('sources: unsupported designspace element <${child.name}>; rules are not in slice 1')
			}
		}
	}
	return ds
}

// ---- writing --------------------------------------------------------------

fn location_node(location DsLocation) OutNode {
	mut dimensions := []OutNode{}
	mut by_name := map[string]f64{}
	for dimension in location.dimensions {
		by_name[dimension.name] = dimension.xvalue
	}
	mut names := by_name.keys()
	names.sort()
	for name in names {
		dimensions << OutNode{
			name:  'dimension'
			attrs: {
				'name':   name
				'xvalue': num_text(by_name[name])
			}
		}
	}
	return OutNode{ name: 'location', children: dimensions }
}

pub fn designspace_write(ds Designspace) string {
	mut root := OutNode{
		name:  'designspace'
		attrs: {
			'format': '5.0'
		}
	}
	mut top := []OutNode{}

	if ds.axes.len > 0 {
		mut axes := []OutNode{}
		mut by_name := map[string]DsAxis{}
		for axis in ds.axes {
			by_name[axis.name] = axis
		}
		mut names := by_name.keys()
		names.sort()
		for name in names {
			axis := by_name[name]
			mut maps := []OutNode{}
			mut by_input := map[string]f64{}
			for map_point in axis.maps {
				by_input[num_text(map_point.input)] = map_point.output
			}
			mut inputs := by_input.keys()
			inputs.sort()
			for input in inputs {
				maps << OutNode{
					name:  'map'
					attrs: {
						'input':  input
						'output': num_text(by_input[input])
					}
				}
			}
			axes << OutNode{
				name:     'axis'
				attrs:    {
					'name':    axis.name
					'tag':     axis.tag
					'minimum': num_text(axis.minimum)
					'maximum': num_text(axis.maximum)
					'default': num_text(axis.default)
				}
				children: maps
			}
		}
		top << OutNode{ name: 'axes', children: axes }
	}

	if ds.sources.len > 0 {
		mut source_nodes := []OutNode{}
		mut by_name := map[string]DsSource{}
		for source in ds.sources {
			by_name[source.name] = source
		}
		mut names := by_name.keys()
		names.sort()
		for name in names {
			source := by_name[name]
			source_nodes << OutNode{
				name:     'source'
				attrs:    {
					'filename': source.filename
					'name':     source.name
				}
				children: [location_node(source.location)]
			}
		}
		top << OutNode{ name: 'sources', children: source_nodes }
	}

	if ds.instances.len > 0 {
		mut instances := []OutNode{}
		mut by_name := map[string]DsInstance{}
		for instance in ds.instances {
			by_name[instance.name] = instance
		}
		mut names := by_name.keys()
		names.sort()
		for name in names {
			instance := by_name[name]
			mut attrs := map[string]string{}
			attrs['name'] = instance.name
			if instance.family_name != '' {
				attrs['familyName'] = instance.family_name
			}
			if instance.style_name != '' {
				attrs['styleName'] = instance.style_name
			}
			instances << OutNode{
				name:     'instance'
				attrs:    attrs
				children: [location_node(instance.location)]
			}
		}
		top << OutNode{ name: 'instances', children: instances }
	}

	root.children = top
	return xml_text(root, '')
}

pub fn designspace_read_file(path string) !Designspace {
	text := os.read_file(path) or { return error('sources: cannot read ${path}: ${err}') }
	return designspace_read(text)
}

pub fn designspace_write_file(ds Designspace, path string) ! {
	os.write_file(path, designspace_write(ds)) or { return error('sources: cannot write ${path}: ${err}') }
}
