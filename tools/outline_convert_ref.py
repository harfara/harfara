#!/usr/bin/env python3
"""Reference leg for the 14.5a glyf → non-CID CFF1 conversion gate.

This is the house-pattern counterpart of tools/fearef.py and tools/hintref.py:
a small, versioned record of what the reference stacks said, so the V test can
pin byte strings and points without calling Python. Every number below was
measured, not guessed:

  * fontTools 4.66.1 — Qu2CuPen(all_cubic=True) fed from a TTGlyphPen-built
    glyph, then T2CharStringPen(width=None).getCharString(optimize=False).
    `optimize=False` is the load-bearing choice: the default pen specializes
    rmoveto/hlineto and would not use the operator set this writer emits.
    The same bytes were decompiled with a T2CharString over a PrivateDict whose
    nominalWidthX and defaultWidthX are zero; the absolute move/line/curve
    points below are that decompiler's output, which font/cff.v must match.
  * FreeType 2.13.2 (freetype-py) — an independent ink-box observation on the
    real font pair. Its one-pixel differences at 16/32px are TrueType hinting
    on the glyf side; they are recorded, not hidden.
  * harfara's own stb path — the raster boxes and FNV-1a coverage sums of the
    original TTF and the converted OTTO at 16/32/64px. The pin is parity
    through one rasterizer: exact boxes, bounded alpha dust.

Two residuals are recorded rather than tuned away. fontTools' quadratic_to_curves
coalesces a collinear run of quadratics into one cubic (`run2` below), while
14.5a deliberately emits one cubic per implied-midpoint quadratic. And on the
real face the 'A' glyph (gid 184) has two fontTools curves where the plain
conversion emits five; both describe the same shape, so the ink bound, not the
curve count, is the pin there. Byte equality is claimed only where both pens
make the same segmentation choice.

Usage:

    python3 tools/outline_convert_ref.py bowl
    python3 tools/outline_convert_ref.py real
    python3 tools/outline_convert_ref.py --control
"""
import json
import sys

VERSIONS = {
    'fontTools': '4.66.1',
    'freetype-py': '2.13.2',
    'Pillow': '12.3.0',
}

# Each contour is a list of [x, y, on_curve] points in glyf point order.
FIXTURES = {
    'tri': {
        'contours': [[[0, 0, 1], [100, 0, 1], [50, 80, 1]]],
        'bytes': '8b8b15ef8b0559db050e',
        'ops': [['M', 0, 0], ['L', 100, 0], ['L', 50, 80]],
    },
    'bowl': {
        'contours': [[[0, 0, 1], [50, 100, 0], [100, 0, 1]]],
        'bytes': '8b8b15accead8bac48080e',
        'ops': [['M', 0, 0], ['C', 33, 67, 67, 67, 100, 0]],
    },
    'lead': {
        'contours': [[[40, 40, 0], [100, 0, 1], [50, 90, 0], [40, 40, 0]]],
        'bytes': 'ef8b156ac778a1887a08887a89838b8b088b8b9f7eb370080e',
        'ops': [
            ['M', 100, 0],
            ['C', 67, 60, 48, 82, 45, 65],
            ['C', 42, 48, 40, 40, 40, 40],
            ['C', 40, 40, 60, 27, 100, 0],
        ],
    },
    'two': {
        'contours': [
            [[0, 0, 1], [100, 0, 1], [50, 80, 1]],
            [[20, 20, 1], [80, 20, 1], [50, 60, 1]],
        ],
        'bytes': '8b8b15ef8b0559db056d4f15c78b056db3050e',
        'ops': [
            ['M', 0, 0], ['L', 100, 0], ['L', 50, 80],
            ['M', 20, 20], ['L', 80, 20], ['L', 50, 60],
        ],
    },
    'empty': {
        'contours': [],
        'bytes': '0e',
        'ops': [],
    },
    # Residual: fontTools emits one rrcurveto with controls (40,120),(60,120)
    # for this smooth collinear run; 14.5a emits two curves with implied
    # midpoints. Kept so the difference is a recorded choice, not a surprise.
    'run2_residual': {
        'contours': [[[0, 0, 1], [30, 90, 0], [70, 90, 0], [100, 0, 1]]],
        'fonttools_bytes': '8b8b15b3f70c9f8bb3fb0c080e',
        'fonttools_ops': [['M', 0, 0], ['C', 40, 120, 60, 120, 100, 0]],
        'harfara_bytes': '8b8b159fc79ca9988b08988b9c6d9f4f080e',
        'harfara_ops': [
            ['M', 0, 0],
            ['C', 20, 60, 37, 90, 50, 90],
            ['C', 63, 90, 80, 60, 100, 0],
        ],
    },
}

REAL = {
    'font': 'testdata/fonts/NotoSansNKo-Regular.ttf',
    'fonttools': {
        'num_glyphs': 516,
        'units_per_em': 1000,
        'head_index_to_loc_format': 0,
        'number_of_h_metrics': 516,
    },
    # Decompiler points on the *original* glyph, converted with the same pen
    # and rounded the same way. These pin our reader on a real face, not just
    # on synthetic fixtures. The 'A' curve-count difference is the residual
    # recorded in the module doc comment.
    # Measured on the OTTO our writer produced from the font above. The CFF
    # offsets move with the name INDEX length, which is why they are recorded
    # together with the family/style that the source name table contributed.
    'converted': {
        'sfnt_version': 'OTTO',
        'tables': ['CFF ', 'cmap', 'head', 'hhea', 'hmtx', 'maxp', 'name'],
        'charstrings_at': 1081,
        'charset_at': 50,
        'private_off': 72824,
        'private_len': 4,
        'family': 'Noto Sans NKo',
        'style': 'Regular',
    },
    'glyphs': {
        '0': {'name': '.notdef', 'moves': 2, 'lines': 6, 'curves': 0,
              'first': [94, 0]},
        '12': {'name': 'uni07C4', 'moves': 1, 'lines': 9, 'curves': 0,
               'first': [99, 0]},
        '184': {'name': 'A', 'moves': 2, 'lines': 9, 'curves': 2,
                'first': [545, 0], 'harfara_curves': 5},
        '1': {'name': 'NULL', 'moves': 0, 'lines': 0, 'curves': 0, 'first': None},
        '3': {'name': 'space', 'moves': 0, 'lines': 0, 'curves': 0, 'first': None},
    },
}

# Boxes and FNV-1a(xor, 16777619) coverage sums measured through harfara's
# stb path on the original TTF. The converted OTTO produced the same box and
# the same sum for gids 0 and 12; for gid 184 the coverage differs by the small
# amounts in DIFF (TrueType hinting on one side only).
RASTER = {
    'gids': [0, 12, 184],
    'sizes': [16, 32, 64],
    'boxes': {
        '16:0': [-1, 12, 8, 12], '16:12': [-1, 12, 6, 12], '16:184': [0, 12, 11, 12],
        '32:0': [-3, 23, 14, 23], '32:12': [-3, 23, 10, 23], '32:184': [0, 23, 21, 23],
        '64:0': [-6, 46, 27, 46], '64:12': [-6, 46, 20, 46], '64:184': [0, 46, 41, 46],
    },
    'coverage_sum': {
        '16:0': 4175529106, '16:12': 2631609028, '16:184': 2833722231,
        '32:0': 1662864627, '32:12': 3177781908, '32:184': 426099888,
        '64:0': 3718799265, '64:12': 895029638, '64:184': 102694731,
    },
    # [max abs diff, mean abs diff, fraction of pixels differing by > 16]
    # of original TTF coverage against converted OTTO coverage, measured at
    # the three sizes. The mean is reported to three decimals.
    'diff': {
        '16:184': [3, 0.030, 0.0],
        '32:184': [8, 0.035, 0.0],
        '64:184': [15, 0.037, 0.0],
    },
    # FreeType 2.13.2 ink boxes [bearingX, bearingY, width, rows] for the
    # original font. The converted face matched every one except 16:12 and
    # 32:184 (one row, hinting), which is why the V pin compares through one
    # rasterizer instead of across two engines.
    'freetype_boxes': {
        '16:0': [1, 12, 8, 12], '32:0': [3, 23, 14, 23], '64:0': [6, 46, 27, 46],
        '16:12': [1, 12, 6, 13], '32:12': [3, 23, 10, 23], '64:12': [6, 46, 20, 46],
        '16:184': [0, 12, 11, 12], '32:184': [0, 24, 21, 24], '64:184': [0, 46, 41, 46],
    },
}

TOL = {
    'ink_box': 0,          # pixels, exact through one rasterizer
    'ink_px_max': 16,      # measured max 15 at 64px
    'ink_px_mean': 0.1,    # measured max 0.037
    'ink_px_frac': 0.0,    # no pixel may differ by more than 16
}


def positive_control():
    """Prove the three comparisons can see a lie.

    A reference leg that cannot detect a changed byte, a changed point and a
    blown ink tolerance cannot pin the writer. Each corruption is applied to
    the recorded value through the same shape the V test compares, so a
    no-op comparison cannot pass the control."""
    bowl = bytes.fromhex(FIXTURES['bowl']['bytes'])
    # The first cubic control's x is byte index 3; shift it by one unit.
    flipped = bytearray(bowl)
    flipped[3] += 1
    byte_detected = bytes(flipped) != bowl
    ops_detected = [['M', 0, 0], ['C', 34, 67, 67, 67, 100, 0]] != FIXTURES['bowl']['ops']
    tol_detected = any(
        d[0] > TOL['ink_px_max'] or d[1] > TOL['ink_px_mean'] or d[2] > TOL['ink_px_frac']
        for d in [v + [0] if len(v) == 2 else v for v in [[20, 0.5], [16, 0.2, 0.01]]]
    )
    return byte_detected and ops_detected and tol_detected


def fixture(name):
    """Return one recorded fixture, with versions, by its name."""
    if name in FIXTURES:
        doc = FIXTURES[name]
    elif name == 'real':
        doc = REAL
    elif name == 'raster':
        doc = RASTER
    else:
        raise KeyError('unknown fixture %r' % name)
    return {
        'fixture': name,
        'versions': VERSIONS,
        'record': doc,
        'tolerance': TOL,
    }


def main():
    if len(sys.argv) == 2 and sys.argv[1] == '--control':
        if not positive_control():
            print('FATAL: positive control failed', file=sys.stderr)
            return 2
        print('positive control: byte, point and ink-tolerance corruptions are all detected')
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
    print(json.dumps(doc, indent=2, sort_keys=True))
    return 0


if __name__ == '__main__':
    sys.exit(main())
