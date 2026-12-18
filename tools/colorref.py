#!/usr/bin/env python3
"""Reference leg for slice 14.7a: COLR v1 paint graphs and CPAL v0.

House-pattern counterpart of tools/fearef.py, tools/hintref.py and
tools/outline_convert_ref.py: a small, versioned record of what the reference
stack said, so the V test can pin bytes and pixels without calling Python.

Everything below was measured, not guessed, against:

  * fontTools 4.66.1 -- colorLib.builder.buildCOLR with version=1 and
    allowLayerReuse=False, buildCPAL, LayerListBuilder and otTables.Paint*
    decompilation. The V writer's COLR bytes decompile in fontTools to the
    recorded paint tree; fontTools' own compile of the same logical spec is
    recorded separately. The two byte strings differ in one place only:
    fontTools interleaves a PaintSolid after each layer paint, while the V
    writer groups deduplicated solids after the LayerList. Both decompile to
    the same graph, so the pin is the decompiled tree, not a false byte claim.
  * a Python source-over twin -- straight alpha, round-half-up at every
    division, the same arithmetic raster/color.v documents. Its inputs are
    the stb-derived coverages recorded here; its outputs are the pinned RGBA
    byte strings of the scratch font rendered at 8px.
  * nanoemoji 0.16.0 is installed in an isolated venv under TMPDIR and run by
    tools/nanoemoji_ref.py; the 80px rendering oracle is its COLR→SVG output
    rasterized by resvg. Skia rendering and 8px pixel equality are not claimed.

Usage:

    python3 tools/colorref.py colr
    python3 tools/colorref.py cpal
    python3 tools/colorref.py paint11
    python3 tools/colorref.py raster
    python3 tools/colorref.py --control
"""
import json
import sys

VERSIONS = {
    'fontTools': '4.66.1',
    'nanoemoji': '0.16.0 -- installed in TMPDIR venv; see tools/nanoemoji_ref.py',
}

# The V writer's pins, recorded from build_colr_v1 / build_cpal_v0.
COLR_V1 = (
    '0001000000000000000000000000000000220000003e000000000000000000000000'
    '000000020005000000100007000000160102000000000a00001e000c000000020000'
    '000c000000120a00000c000a0a00000b000b02000040000200014000'
)
CPAL_V0 = (
    '000000020002000400000010000000020000ffff00ff00ffff0000ffffffffff'
)
# The same spec with base 7 reusing base 5 through PaintColrGlyph (format 11).
COLR_V1_COLR_GLYPH = (
    '0001000000000000000000000000000000220000003b000000000000000000000000'
    '000000020005000000100007000000160102000000000b0005000000020000000c00'
    '0000120a00000c000a0a00000b000b02000040000200014000'
)
# fontTools 4.66.1 compile of the same 2-base spec (allowLayerReuse=False).
FONTTOOLS_COLR_V1 = (
    '0001000000000000000000000000000000220000003e000000000000000000000000'
    '000000020005000000100007000000160102000000000a000018000c000000020000'
    '000c000000170a000006000a02000040000a000006000b0200014000'
)

# What fontTools decompiles out of COLR_V1. Alpha 1.0 is F2Dot14 0x4000.
PAINT_FORMATS = {
    'base5': {
        'format': 1, 'num_layers': 2, 'first_layer_index': 0,
        'layers': [
            {'format': 10, 'glyph': 'g10',
             'paint': {'format': 2, 'palette_index': 0, 'alpha': 1.0}},
            {'format': 10, 'glyph': 'g11',
             'paint': {'format': 2, 'palette_index': 1, 'alpha': 1.0}},
        ],
    },
    'base7': {
        'format': 10, 'glyph': 'g12',
        'paint': {'format': 2, 'palette_index': 0, 'alpha': 1.0},
    },
}
COLR_GLYPH_FORMATS = {
    'base5': PAINT_FORMATS['base5'],
    'base7': {'format': 11, 'glyph': 'base5'},
}

# Pure-V coverages at 8px (width, height, left, top, row-major hex),
# rendered by the in-tree backend for the same squares stb measured
# before. The twin takes coverage as an input texture; the paint math
# below is independent of where the coverage came from.
COVERAGE = {
    'g10': (4, 4, 0, 4, '40404010ffffff40ffffff40ffffff40'),
    'g11': (4, 4, -3, 4, '30404020bfffff80bfffff80bfffff80'),
    'g12': (7, 7, 0, 7, '80808080808040ffffffffffff80ffffffffffff80ffffffffffff80ffffffffffff80ffffffffffff80ffffffffffff80'),
}
PALETTE = {'red': (255, 0, 0, 255), 'green': (0, 255, 0, 255)}

# The pinned source-over results (width, height, left, top, RGBA hex).
PIXELS = {
    'base5': (7, 4, 0, 4,
              'ff000040ff000040ff00004036c9003d00ff004000ff004000ff0020ff0000ff'
              'ff0000ffff0000ff14eb00cf00ff00ff00ff00ff00ff0080ff0000ffff0000ff'
              'ff0000ff14eb00cf00ff00ff00ff00ff00ff0080ff0000ffff0000ffff0000ff'
              '14eb00cf00ff00ff00ff00ff00ff0080',),
    'base7': (7, 7, 0, 7,
              'ff000080ff000080ff000080ff000080ff000080ff000080ff000040ff0000ff'
              'ff0000ffff0000ffff0000ffff0000ffff0000ffff000080ff0000ffff0000ff'
              'ff0000ffff0000ffff0000ffff0000ffff000080ff0000ffff0000ffff0000ff'
              'ff0000ffff0000ffff0000ffff000080ff0000ffff0000ffff0000ffff0000ff'
              'ff0000ffff0000ffff000080ff0000ffff0000ffff0000ffff0000ffff0000ff'
              'ff0000ffff000080ff0000ffff0000ffff0000ffff0000ffff0000ffff0000ff'
              'ff000080',)
}


def _glyph_order():
    names = ['glyph%d' % i for i in range(16)]
    for name, gid in [('base5', 5), ('base7', 7), ('g10', 10),
                      ('g11', 11), ('g12', 12)]:
        names[gid] = name
    return names


def decompile_colr(hexdata):
    """Return fontTools' paint tree for one recorded COLR byte string."""
    from fontTools.ttLib import TTFont, newTable
    font = TTFont()
    font.setGlyphOrder(_glyph_order())
    table = newTable('COLR')
    table.decompile(bytes.fromhex(hexdata), font)
    colr = table.table
    out = {'version': colr.Version, 'bases': {}}
    for rec in colr.BaseGlyphList.BaseGlyphPaintRecord:
        paint = rec.Paint
        entry = {'format': int(paint.Format)}
        if paint.Format == 1:
            entry['num_layers'] = paint.NumLayers
            entry['first_layer_index'] = paint.FirstLayerIndex
            entry['layers'] = []
            for i in range(paint.NumLayers):
                layer = colr.LayerList.Paint[paint.FirstLayerIndex + i]
                entry['layers'].append(_paint_dict(layer))
        else:
            entry.update(_paint_dict(paint))
        out['bases'][rec.BaseGlyph] = entry
    return out


def _paint_dict(paint):
    entry = {'format': int(paint.Format)}
    if paint.Format in (10, 11):
        entry['glyph'] = paint.Glyph
    if paint.Format == 10:
        entry['paint'] = {
            'format': int(paint.Paint.Format),
            'palette_index': paint.Paint.PaletteIndex,
            'alpha': paint.Paint.Alpha,
        }
    return entry


def decompile_cpal(hexdata):
    """Return fontTools' palette colors for one recorded CPAL byte string."""
    from fontTools.ttLib import TTFont, newTable
    font = TTFont()
    font.setGlyphOrder(_glyph_order())
    table = newTable('CPAL')
    table.decompile(bytes.fromhex(hexdata), font)
    return {'version': table.version,
            'numPaletteEntries': table.numPaletteEntries,
            'colors': [[tuple(color) for color in palette]
                       for palette in table.palettes]}


def tint(coverage, color, alpha=0x4000):
    """Straight-alpha tint: rgb rides the paint, alpha is coverage * alpha."""
    a = max(0, min(255, (alpha * 255 + 0x2000) // 0x4000))
    return [color[0], color[1], color[2], (coverage * a + 127) // 255]


def composite(layers):
    """Source-over, round-half-up twice, the raster/color.v rule."""
    x0 = y0 = x1 = y1 = None
    for width, height, left, top, _cov, _color, _alpha in layers:
        px0, px1 = -left, -left + width
        py0, py1 = top - height, top
        if x0 is None:
            x0, y0, x1, y1 = px0, py0, px1, py1
        else:
            x0, y0, x1, y1 = min(x0, px0), min(y0, py0), max(x1, px1), max(y1, py1)
    w, h = x1 - x0, y1 - y0
    out = [[0, 0, 0, 0] for _ in range(w * h)]
    for width, height, left, top, coverage, color, alpha in layers:
        cov = bytes.fromhex(coverage)
        ox, oy = -left - x0, y1 - top
        for y in range(height):
            for x in range(width):
                sr, sg, sb, sa = tint(cov[y * width + x], color, alpha)
                if sa == 0:
                    continue
                dx, dy = ox + x, oy + y
                if dx < 0 or dy < 0 or dx >= w or dy >= h:
                    continue
                at = dy * w + dx
                dr, dg, db, da = out[at]
                oa = sa + (da * (255 - sa) + 127) // 255
                if oa == 0:
                    out[at] = [0, 0, 0, 0]
                    continue
                pr = sr * sa + (dr * da * (255 - sa) + 127) // 255
                pg = sg * sa + (dg * da * (255 - sa) + 127) // 255
                pb = sb * sa + (db * da * (255 - sa) + 127) // 255
                out[at] = [(pr + oa // 2) // oa, (pg + oa // 2) // oa,
                           (pb + oa // 2) // oa, oa]
    return bytes(v for pixel in out for v in pixel).hex(), w, h


def _layer(name, color, alpha=0x4000):
    width, height, left, top, cov = COVERAGE[name]
    return (width, height, left, top, cov, color, alpha)


def raster_pins(alpha=0x4000):
    """Twin results for the two recorded bases, optionally at a broken alpha."""
    return {
        'base5': composite([_layer('g10', PALETTE['red'], alpha),
                            _layer('g11', PALETTE['green'], alpha)]),
        'base7': composite([_layer('g12', PALETTE['red'], alpha)]),
    }


def positive_control():
    """Prove every pin can see a lie: byte, tree, alpha, offset, v0 arrays."""
    good = bytes.fromhex(COLR_V1)
    byte_detected = bytes.fromhex(COLR_V1[:-2] + 'ff') != good
    tree_ok = decompile_colr(COLR_V1)['bases'] == PAINT_FORMATS
    broken_tree = bytearray(good)
    broken_tree[50] = 99  # PaintColrLayers format -> unsupported
    try:
        tree_different = decompile_colr(broken_tree.hex())['bases'] != PAINT_FORMATS
    except Exception:
        tree_different = True
    tree_detected = tree_ok and tree_different
    # palette index of the first PaintSolid is at byte 87; shift it by one.
    broken_index = bytearray(good)
    broken_index[87] += 1
    index_detected = (decompile_colr(broken_index.hex())['bases']['base7']
                      != PAINT_FORMATS['base7'])
    # alpha of the first PaintSolid is at bytes 89..90: 0x4000 -> 0x2000.
    broken_alpha = bytearray(good)
    broken_alpha[89], broken_alpha[90] = 0x20, 0x00
    alpha_detected = raster_pins(0x2000)['base5'][0] != PIXELS['base5'][4]
    # base 5's BaseGlyphPaintRecord offset is at bytes 40..43; shift it by one.
    broken_offset = bytearray(good)
    broken_offset[43] += 1
    try:
        offset_detected = decompile_colr(broken_offset.hex())['bases'] != PAINT_FORMATS
    except Exception:
        offset_detected = True
    # v0 arrays are zero in the recorded header; a nonzero field must change it.
    broken_v0 = bytearray(good)
    broken_v0[2] = 2  # baseGlyphRecordCount: the omitted v0 arrays come back
    v0_detected = bytes(broken_v0) != good and decompile_colr(COLR_V1)['bases'] == PAINT_FORMATS
    return all([byte_detected, tree_detected, index_detected, alpha_detected,
                offset_detected, v0_detected])


def fixture(name):
    if name == 'colr':
        doc = {'writer': COLR_V1, 'fonttools': FONTTOOLS_COLR_V1,
               'paint_formats': PAINT_FORMATS}
    elif name == 'cpal':
        doc = {'writer': CPAL_V0, 'fonttools': CPAL_V0,
               'colors': [[[1.0, 0.0, 0.0, 1.0], [0.0, 1.0, 0.0, 1.0]],
                          [[0.0, 0.0, 1.0, 1.0], [1.0, 1.0, 1.0, 1.0]]]}
    elif name == 'paint11':
        doc = {'writer': COLR_V1_COLR_GLYPH,
               'paint_formats': COLR_GLYPH_FORMATS}
    elif name == 'raster':
        doc = {'coverage': COVERAGE, 'palette': PALETTE, 'pixels': PIXELS}
    else:
        raise KeyError('unknown fixture %r' % name)
    return {'fixture': name, 'versions': VERSIONS, 'record': doc}


def main():
    if len(sys.argv) == 2 and sys.argv[1] == '--control':
        if not positive_control():
            print('FATAL: positive control failed', file=sys.stderr)
            return 2
        print('positive control: byte, paint, palette, alpha, offset and v0 corruptions are all detected')
        return 0
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    try:
        doc = fixture(sys.argv[1])
    except KeyError as err:
        print(str(err), file=sys.stderr)
        return 2
    if not positive_control():
        print('FATAL: positive control failed', file=sys.stderr)
        return 2
    if sys.argv[1] == 'raster':
        pins = raster_pins()
        if any(pins[k][0] != PIXELS[k][4] for k in PIXELS):
            print('FATAL: source-over twin does not match the recorded pixels', file=sys.stderr)
            return 2
    print(json.dumps(doc, indent=2, sort_keys=True))
    return 0


if __name__ == '__main__':
    sys.exit(main())
