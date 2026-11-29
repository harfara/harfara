module sources

// Canonical XML output for the source formats.
//
// Parsing is done by encoding.xml; this file owns serialization. The standard
// library's XMLDocument.str() is deliberately not used: it iterates attribute
// maps in their native order, so the same font could serialize differently on
// two runs. Here attribute order is fixed per element and anything unexpected
// is appended in sorted order, which makes read/write round trips stable and
// byte-comparable.
//
// A small local node type is used for output because encoding.xml's
// XMLNode.children is immutable outside that module; building the tree here
// keeps the writers free to append children in a fixed order.

import encoding.xml
import strings

pub const plist_doctype = '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">'

pub struct OutNode {
pub mut:
	name     string
	text     string
	attrs    map[string]string
	children []OutNode
}

fn element_children(node xml.XMLNode) []xml.XMLNode {
	mut out := []xml.XMLNode{}
	for child in node.children {
		if child is xml.XMLNode {
			out << child
		}
	}
	return out
}

fn escape_xml(value string) string {
	mut b := strings.new_builder(value.len + 8)
	for ch in value {
		match ch {
			`&` {
				b.write_string('&amp;')
			}
			`<` {
				b.write_string('&lt;')
			}
			`"` {
				b.write_string('&quot;')
			}
			else {
				b.write_u8(ch)
			}
		}
	}
	return b.str()
}

// out_attrs answers attribute names in canonical order: a per-element
// prefix keeps GLIF point attributes in their conventional x/y/type/name
// order while anything unexpected is placed deterministically afterwards.
fn out_attrs(node OutNode) []string {
	all := node.attrs.keys()
	mut preferred := []string{}
	match node.name {
		'glyph' {
			preferred = ['name', 'format']
		}
		'advance' {
			preferred = ['width', 'height']
		}
		'point' {
			preferred = ['x', 'y', 'type', 'name', 'identifier', 'mass']
		}
		'axis' {
			preferred = ['name', 'tag', 'minimum', 'maximum', 'default']
		}
		'map' {
			preferred = ['input', 'output']
		}
		'dimension' {
			preferred = ['name', 'xvalue']
		}
		'source' {
			preferred = ['filename', 'name']
		}
		'instance' {
			preferred = ['name', 'familyName', 'styleName']
		}
		'plist' {
			preferred = ['version']
		}
		'designspace' {
			preferred = ['format']
		}
		else {}
	}
	mut out := []string{}
	for key in preferred {
		if key in all {
			out << key
		}
	}
	mut rest := []string{}
	for key in all {
		if key !in preferred {
			rest << key
		}
	}
	rest.sort()
	out << rest
	return out
}

fn write_indent(mut b strings.Builder, depth int) {
	for _ in 0 .. depth {
		b.write_string('  ')
	}
}

fn write_node(mut b strings.Builder, node OutNode, depth int) {
	write_indent(mut b, depth)
	b.write_u8(`<`)
	b.write_string(node.name)
	for key in out_attrs(node) {
		b.write_u8(` `)
		b.write_string(key)
		b.write_string('="')
		b.write_string(escape_xml(node.attrs[key]))
		b.write_u8(`"`)
	}
	if node.children.len == 0 && node.text == '' {
		b.write_string('/>')
		return
	}
	b.write_u8(`>`)
	if node.text != '' {
		b.write_string(escape_xml(node.text))
	} else {
		for child in node.children {
			b.write_u8(`\n`)
			write_node(mut b, child, depth + 1)
		}
		b.write_u8(`\n`)
		write_indent(mut b, depth)
	}
	b.write_string('</')
	b.write_string(node.name)
	b.write_u8(`>`)
}

// xml_text serializes one root element with an XML declaration and an
// optional doctype line, and a trailing newline.
pub fn xml_text(root OutNode, doctype string) string {
	mut b := strings.new_builder(1024)
	b.write_string('<?xml version="1.0" encoding="UTF-8"?>')
	b.write_u8(`\n`)
	if doctype != '' {
		b.write_string(doctype)
		b.write_u8(`\n`)
	}
	write_node(mut b, root, 0)
	b.write_u8(`\n`)
	return b.str()
}

// num_text renders a coordinate or metric without a pointless .0 suffix.
// fontTools writes GLIF coordinates that way, and the canonical fixtures use
// the same form so a read/write cycle is byte-identical.
pub fn num_text(value f64) string {
	s := value.str()
	if s.ends_with('.0') {
		return s[..s.len - 2]
	}
	return s
}

// parse_number refuses strings that are not plain decimal numbers. f64()
// silently answers 0 for garbage, which would turn a malformed source into a
// plausible font, so validation happens before conversion.
pub fn parse_number(raw string, what string) !f64 {
	if raw == '' {
		return error('sources: ${what} is empty')
	}
	for ch in raw {
		valid := (ch >= `0` && ch <= `9`) || ch in [`-`, `+`, `.`, `e`, `E`]
		if !valid {
			return error('sources: ${what} is not a number: ${raw}')
		}
	}
	value := raw.f64()
	if value != value {
		return error('sources: ${what} is not a number: ${raw}')
	}
	return value
}

// attr_number reads a required numeric attribute with a named reason.
pub fn attr_number(attrs map[string]string, key string, what string) !f64 {
	raw := attrs[key] or { return error('sources: ${what} has no ${key} attribute') }
	return parse_number(raw, '${what} ${key}')
}
