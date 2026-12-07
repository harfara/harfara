# Variable fonts

A variable font carries a design space (`fvar` axes) and, usually, named
points in it (instances). Read the space, offer the names, and instance at
chosen coordinates; a static font answers empty everywhere, which is how a
caller tells the two apart.

```v
import harfara.shape

fn main() {
	mut f := shape.load_font_file('testdata/fonts/FiraCode-Variable.ttf') or {
		panic(err)
	}
	println('variable: ${f.is_variable()}')
	for a in f.variable_axes() {
		println('${a.tag} ${a.minimum}..${a.maximum} default ${a.deflt}')
	}
	println('instances: ${f.variable_instance_names()}')
	f.set_var_coords([600.0]) or { panic(err) }
	println('coords: ${f.var_coords()}')
}
```

Expected output (FiraCode's weight axis plus its named instances):

```text
variable: true
wght ... .. ... default ...
instances: [...]
coords: [...]
```

Coordinates are caller-chosen design units, one per axis, in `fvar` axis
order; an empty list on a static font stores empty and reads back as
nothing to instance, while a count that does not match the axis count is
an error rather than a silent default. Outlines instance through
`instanced_glyph_points`; advances prefer HVAR where the font carries it.
Pinned beside FreeType and fontTools by `varinstance_test.v` (plus
`font_hvar_test.v` for the delta sets and `font_varcomp_test.v` for
composites).
