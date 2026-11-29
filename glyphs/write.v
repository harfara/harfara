module glyphs

// Canonical .glyphs v3 serialization.
//
// Key order is fixed per object (the order glyphsLib writes for the subset),
// arrays keep caller order, and the nested kerning dictionary is sorted by
// master, left group and right group so a parsed font always writes the same
// bytes. No indentation, one entry per line, and exactly one newline at the
// end of the document — the layout of Glyphs.app and glyphsLib v3 files.

import os
import strings

fn write_axis(axis GlyphsAxis) string {
	mut out := strings.new_builder(64)
	out.write_string('{\n')
	if axis.hidden {
		plist_entry(mut out, 'hidden', plist_bool(true))
	}
	plist_entry(mut out, 'name', plist_quote(axis.name))
	plist_entry(mut out, 'tag', plist_quote(axis.tag))
	out.write_string('}')
	return out.str()
}

fn write_metric_def(def GlyphsMetricDef) string {
	mut out := strings.new_builder(48)
	out.write_string('{\n')
	if def.filter != '' {
		plist_entry(mut out, 'filter', plist_quote(def.filter))
	}
	if def.name != '' {
		plist_entry(mut out, 'name', plist_quote(def.name))
	}
	if def.kind != '' {
		plist_entry(mut out, 'type', plist_quote(def.kind))
	}
	out.write_string('}')
	return out.str()
}

fn write_metric_value(value GlyphsMetricValue) string {
	mut out := strings.new_builder(48)
	out.write_string('{\n')
	plist_entry(mut out, 'over', plist_num_text(value.overshoot))
	if value.position != 0 {
		plist_entry(mut out, 'pos', plist_num_text(value.position))
	}
	out.write_string('}')
	return out.str()
}

fn write_master(master GlyphsMaster) string {
	mut out := strings.new_builder(256)
	out.write_string('{\n')
	if master.axes_values.len > 0 {
		mut axes := []string{cap: master.axes_values.len}
		for value in master.axes_values {
			axes << plist_num_text(value)
		}
		plist_entry(mut out, 'axesValues', plist_array_text(axes))
	}
	plist_entry(mut out, 'id', plist_quote(master.id))
	mut values := []string{cap: master.metric_values.len}
	for value in master.metric_values {
		values << write_metric_value(value)
	}
	plist_entry(mut out, 'metricValues', plist_array_text(values))
	plist_entry(mut out, 'name', plist_quote(master.name))
	if master.visible {
		plist_entry(mut out, 'visible', plist_bool(true))
	}
	out.write_string('}')
	return out.str()
}

fn write_node(node GlyphsNode) string {
	mut flag := node.kind
	if node.smooth {
		flag += 's'
	}
	return '(${plist_num_text(node.x)},${plist_num_text(node.y)},${flag})'
}

fn write_shape(path GlyphsPath) string {
	mut out := strings.new_builder(96)
	out.write_string('{\n')
	plist_entry(mut out, 'closed', plist_bool(path.closed))
	if path.nodes.len > 0 {
		mut nodes := []string{cap: path.nodes.len}
		for node in path.nodes {
			nodes << write_node(node)
		}
		plist_entry(mut out, 'nodes', plist_array_text(nodes))
	}
	out.write_string('}')
	return out.str()
}

fn write_layer(layer GlyphsLayer) string {
	mut out := strings.new_builder(160)
	out.write_string('{\n')
	if layer.associated_master_id != '' {
		plist_entry(mut out, 'associatedMasterId', plist_quote(layer.associated_master_id))
	}
	if layer.layer_id != '' {
		plist_entry(mut out, 'layerId', plist_quote(layer.layer_id))
	}
	if layer.paths.len > 0 {
		mut shapes := []string{cap: layer.paths.len}
		for path in layer.paths {
			shapes << write_shape(path)
		}
		plist_entry(mut out, 'shapes', plist_array_text(shapes))
	}
	plist_entry(mut out, 'width', plist_num_text(layer.width))
	out.write_string('}')
	return out.str()
}

fn write_unicodes(unicodes []int) string {
	if unicodes.len == 1 {
		return unicodes[0].str()
	}
	mut out := []string{cap: unicodes.len}
	for code in unicodes {
		out << code.str()
	}
	return plist_array_text(out)
}

fn write_glyph(glyph GlyphsGlyph) string {
	mut out := strings.new_builder(256)
	out.write_string('{\n')
	if !glyph.exported {
		plist_entry(mut out, 'export', plist_bool(false))
	}
	plist_entry(mut out, 'glyphname', plist_quote(glyph.name))
	if glyph.kern_left != '' {
		plist_entry(mut out, 'kernLeft', plist_quote(glyph.kern_left))
	}
	if glyph.kern_right != '' {
		plist_entry(mut out, 'kernRight', plist_quote(glyph.kern_right))
	}
	if glyph.layers.len > 0 {
		mut layers := []string{cap: glyph.layers.len}
		for layer in glyph.layers {
			layers << write_layer(layer)
		}
		plist_entry(mut out, 'layers', plist_array_text(layers))
	}
	if glyph.unicodes.len > 0 {
		plist_entry(mut out, 'unicode', write_unicodes(glyph.unicodes))
	}
	out.write_string('}')
	return out.str()
}

fn write_instance(instance GlyphsInstance) string {
	mut out := strings.new_builder(128)
	out.write_string('{\n')
	if !instance.active {
		plist_entry(mut out, 'active', plist_bool(false))
	}
	if instance.axes_values.len > 0 {
		mut axes := []string{cap: instance.axes_values.len}
		for value in instance.axes_values {
			axes << plist_num_text(value)
		}
		plist_entry(mut out, 'axesValues', plist_array_text(axes))
	}
	if instance.is_bold {
		plist_entry(mut out, 'isBold', plist_bool(true))
	}
	if instance.is_italic {
		plist_entry(mut out, 'isItalic', plist_bool(true))
	}
	plist_entry(mut out, 'name', plist_quote(instance.name))
	if instance.kind != '' && instance.kind != 'single' {
		plist_entry(mut out, 'type', plist_quote(instance.kind))
	}
	if instance.weight_class != '' && instance.weight_class != 'Regular' {
		plist_entry(mut out, 'weightClass', plist_quote(instance.weight_class))
	}
	if instance.width_class != '' && instance.width_class != 'Medium (normal)' {
		plist_entry(mut out, 'widthClass', plist_quote(instance.width_class))
	}
	out.write_string('}')
	return out.str()
}

fn sorted_unique(values []string) []string {
	mut seen := map[string]bool{}
	mut out := []string{}
	for value in values {
		if !seen[value] {
			seen[value] = true
			out << value
		}
	}
	out.sort()
	return out
}

// write_kerning emits the three-level dictionary glyphsLib writes: master
// id -> left group -> right group -> value. Sorting every level is what makes
// the output independent of map iteration order.
fn write_kerning(pairs []GlyphsKerning) !string {
	for i, a in pairs {
		for b in pairs[i + 1..] {
			if a.master_id == b.master_id && a.left == b.left && a.right == b.right {
				return error('glyphs: duplicate kerning pair ${a.left}/${a.right} in ${a.master_id}')
			}
		}
	}
	mut master_ids := []string{}
	for pair in pairs {
		master_ids << pair.master_id
	}
	masters := sorted_unique(master_ids)
	mut out := strings.new_builder(128)
	out.write_string('{\n')
	for master in masters {
		mut lefts := []string{}
		for pair in pairs {
			if pair.master_id == master {
				lefts << pair.left
			}
		}
		left_names := sorted_unique(lefts)
		out.write_string('${plist_quote(master)} = {\n')
		for left in left_names {
			mut rights := []string{}
			for pair in pairs {
				if pair.master_id == master && pair.left == left {
					rights << pair.right
				}
			}
			out.write_string('${plist_quote(left)} = {\n')
			for right in sorted_unique(rights) {
				for pair in pairs {
					if pair.master_id == master && pair.left == left && pair.right == right {
						plist_entry(mut out, plist_quote(right), plist_num_text(pair.value))
						break
					}
				}
			}
			out.write_string('};\n')
		}
		out.write_string('};\n')
	}
	out.write_string('}')
	return out.str()
}

fn validate(font &GlyphsFont) ! {
	if font.format_version != 3 {
		return error('glyphs: cannot write format ${font.format_version}, only 3 is supported')
	}
	if font.units_per_em <= 0 {
		return error('glyphs: unitsPerEm must be positive, got ${font.units_per_em}')
	}
	mut ids := map[string]bool{}
	for master in font.masters {
		if master.id == '' {
			return error('glyphs: a font master has no id')
		}
		if ids[master.id] {
			return error('glyphs: duplicate font master id ${master.id}')
		}
		ids[master.id] = true
		if font.axes.len > 0 && master.axes_values.len > 0 && master.axes_values.len != font.axes.len {
			return error('glyphs: master ${master.id} has ${master.axes_values.len} axis values for ${font.axes.len} axes')
		}
		if master.metric_values.len > font.metrics.len {
			return error('glyphs: master ${master.id} has more metric values than metric definitions')
		}
	}
	for instance in font.instances {
		if instance.kind != '' && instance.kind !in ['single', 'variable'] {
			return error('glyphs: unsupported instance type ${instance.kind}')
		}
		if font.axes.len > 0 && instance.axes_values.len > 0 && instance.axes_values.len != font.axes.len {
			return error('glyphs: instance ${instance.name} has ${instance.axes_values.len} axis values for ${font.axes.len} axes')
		}
	}
	for glyph in font.glyphs {
		if glyph.name == '' {
			return error('glyphs: a glyph has no glyphname')
		}
		for layer in glyph.layers {
			if layer.width < 0 {
				return error('glyphs: glyph ${glyph.name} has a negative advance')
			}
			if layer.layer_id != '' && ids.len > 0 && !ids[layer.layer_id] && layer.associated_master_id == '' {
				return error('glyphs: layer ${layer.layer_id} of ${glyph.name} matches no font master')
			}
			for path in layer.paths {
				for node in path.nodes {
					if node.kind !in ['l', 'o', 'c', 'q'] {
						return error('glyphs: unsupported node kind ${node.kind}')
					}
				}
			}
		}
	}
}

// write_file writes the canonical serialization to a UTF-8 .glyphs file.
pub fn write_file(font GlyphsFont, path string) ! {
	text := write(font) or { return error('${err}') }
	os.write_file(path, text) or { return error('glyphs: cannot write ${path}: ${err}') }
}

// write serializes a font to canonical v3 text. It fails closed on invalid
// models so callers cannot emit a document the reader would then refuse.
pub fn write(font GlyphsFont) !string {
	validate(&font) or { return error('${err}') }
	mut out := strings.new_builder(512)
	out.write_string('{\n')
	plist_entry(mut out, '.appVersion', plist_quote(font.app_version))
	plist_entry(mut out, '.formatVersion', font.format_version.str())

	if font.axes.len > 0 {
		mut axes := []string{cap: font.axes.len}
		for axis in font.axes {
			axes << write_axis(axis)
		}
		plist_entry(mut out, 'axes', plist_array_text(axes))
	}
	plist_entry(mut out, 'familyName', plist_nullable_text(font.family_name))

	mut masters := []string{cap: font.masters.len}
	for master in font.masters {
		masters << write_master(master)
	}
	plist_entry(mut out, 'fontMaster', plist_array_text(masters))

	mut glyphs_text := []string{cap: font.glyphs.len}
	for glyph in font.glyphs {
		glyphs_text << write_glyph(glyph)
	}
	plist_entry(mut out, 'glyphs', plist_array_text(glyphs_text))

	mut instances := []string{cap: font.instances.len}
	for instance in font.instances {
		instances << write_instance(instance)
	}
	plist_entry(mut out, 'instances', plist_array_text(instances))

	if font.kerning.len > 0 {
		pairs := write_kerning(font.kerning) or { return error('${err}') }
		plist_entry(mut out, 'kerningLTR', pairs)
	}

	mut metrics := []string{cap: font.metrics.len}
	for def in font.metrics {
		metrics << write_metric_def(def)
	}
	plist_entry(mut out, 'metrics', plist_array_text(metrics))
	plist_entry(mut out, 'unitsPerEm', font.units_per_em.str())
	plist_entry(mut out, 'versionMajor', font.version_major.str())
	plist_entry(mut out, 'versionMinor', font.version_minor.str())
	out.write_string('}\n')
	return out.str()
}
