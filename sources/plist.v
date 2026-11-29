module sources

// The small plist subset UFO v3 uses: a root <plist> holding either a <dict>
// of scalar values or an <array> of pairs of strings. Real UFOs carry many
// more keys; unknown keys in a dict are ignored (they are metadata we do not
// shape with), while a structural surprise is refused with a named reason.

import encoding.xml
import strings

struct PlistValue {
	kind  string
	text  string
	pairs []PlistPair
	items []PlistValue
}

struct PlistPair {
	key   string
	value PlistValue
}

pub struct PlistOutEntry {
	key  string
	tag  string
	text string
}

fn plist_text(node xml.XMLNode) string {
	mut b := strings.new_builder(32)
	for child in node.children {
		if child is string {
			b.write_string(child)
		}
	}
	return b.str()
}

fn plist_value(node xml.XMLNode) !PlistValue {
	match node.name {
		'dict' {
			children := element_children(node)
			mut pairs := []PlistPair{}
			mut i := 0
			for i + 1 < children.len {
				key_node := children[i]
				if key_node.name != 'key' {
					return error('sources: plist dict expected <key>, got <${key_node.name}>')
				}
				pairs << PlistPair{
					key:   plist_text(key_node)
					value: plist_value(children[i + 1])!
				}
				i += 2
			}
			if i != children.len {
				return error('sources: plist dict has a <key> without a value')
			}
			return PlistValue{ kind: 'dict', pairs: pairs }
		}
		'array' {
			mut items := []PlistValue{}
			for child in element_children(node) {
				items << plist_value(child)!
			}
			return PlistValue{ kind: 'array', items: items }
		}
		'string', 'integer', 'real' {
			return PlistValue{ kind: node.name, text: plist_text(node) }
		}
		'true', 'false' {
			return PlistValue{ kind: node.name }
		}
		else {
			return error('sources: unsupported plist element <${node.name}>')
		}
	}
}

// plist_root parses a plist document and answers its single top-level value.
pub fn plist_root(text string) !PlistValue {
	doc := xml.XMLDocument.from_string(text) or { return error('sources: invalid plist XML: ${err}') }
	if doc.root.name != 'plist' {
		return error('sources: expected <plist>, got <${doc.root.name}>')
	}
	children := element_children(doc.root)
	if children.len != 1 {
		return error('sources: <plist> must hold exactly one value, found ${children.len}')
	}
	return plist_value(children[0])
}

fn (v PlistValue) string_value() !string {
	if v.kind != 'string' {
		return error('sources: expected a plist <string>, got <${v.kind}>')
	}
	return v.text
}

fn (v PlistValue) int_value() !int {
	if v.kind != 'integer' {
		return error('sources: expected a plist <integer>, got <${v.kind}>')
	}
	raw := v.text
	base := if raw.starts_with('-') { 1 } else { 0 }
	for i in base .. raw.len {
		if raw[i] < `0` || raw[i] > `9` {
			return error('sources: plist integer is not an integer: ${raw}')
		}
	}
	return raw.int()
}

fn (v PlistValue) real_value() !f64 {
	if v.kind != 'real' && v.kind != 'integer' {
		return error('sources: expected a plist <real>, got <${v.kind}>')
	}
	return parse_number(v.text, 'plist ${v.kind}')
}

fn scalar_node(tag string, text string) OutNode {
	return OutNode{ name: tag, text: text }
}

// plist_document serializes sorted scalar dict entries.
pub fn plist_document(entries []PlistOutEntry) string {
	mut by_key := map[string]PlistOutEntry{}
	for entry in entries {
		by_key[entry.key] = entry
	}
	mut keys := by_key.keys()
	keys.sort()
	mut children := []OutNode{}
	for key in keys {
		entry := by_key[key]
		children << scalar_node('key', key)
		children << scalar_node(entry.tag, entry.text)
	}
	mut root := OutNode{
		name:  'plist'
		attrs: {
			'version': '1.0'
		}
	}
	root.children << OutNode{ name: 'dict', children: children }
	return xml_text(root, plist_doctype)
}

// plist_pairs_document serializes an array of (string, string) pairs, sorted
// by the first member. UFO uses this for layercontents.plist and for each
// layer's contents.plist.
pub fn plist_pairs_document(pairs [][2]string) string {
	mut by_name := map[string]string{}
	for pair in pairs {
		by_name[pair[0]] = pair[1]
	}
	mut names := by_name.keys()
	names.sort()
	mut items := []OutNode{}
	for name in names {
		mut item := OutNode{ name: 'array' }
		item.children << scalar_node('string', name)
		item.children << scalar_node('string', by_name[name])
		items << item
	}
	mut root := OutNode{
		name:  'plist'
		attrs: {
			'version': '1.0'
		}
	}
	root.children << OutNode{ name: 'array', children: items }
	return xml_text(root, plist_doctype)
}
