#!/usr/bin/env python3
"""Reference leg for the 14.5 glyph/outline-format conversion gates (14.5a+b).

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

14.5b adds the reverse leg, measured the same way:

   * fontTools 4.66.1 — Cu2QuPen(TTGlyphPen(None), max_err=1,
     all_quadratic=True) fed the decompiler's absolute cubic ops from the same
     two real faces (SourceSans3-Regular.otf for CFF1 and
     SourceSans3VF-Upright.otf for the CFF2 default instance), and from the
     14.5a synthetic cubic fixtures. The recorded arrays are the pen's points
     after otRound and before any implied-on-curve removal — exactly what a
     simple glyf stores. CU2QU below holds those arrays verbatim.
   * harfara's stb/CFF paths — the ink boxes and coverage sums of the original
     OTF against the converted TTF at 16/32/64px. Boxes agree exactly on every
     case; alpha differs because the CFF backend and the glyf backend draw with
     different coverage rules. The recorded bound is deliberately loose (max
     mean 16.977, max fraction 0.466 over 16); the coverage sums of both sides
     are pinned exactly so a changed conversion is still caught.

Two one-unit point residuals are recorded rather than hidden: on CFF1 'B'
(gid 3) two y controls land exactly on a half unit and fontTools rounds up
where our f64 arithmetic lands a hair below, and CFF2 'a' (gid 28) has one such
control. Every other recorded point array matches exactly.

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
    python3 tools/outline_convert_ref.py cu2qu
    python3 tools/outline_convert_ref.py reverse_raster
    python3 tools/outline_convert_ref.py --control
"""
import json
import sys

VERSIONS = {
    'fontTools': '4.66.1',
    'freetype-py': '2.13.2',
    'Pillow': '12.3.0',
}

# Cu2QuPen(TTGlyphPen(None), max_err=1, all_quadratic=True) point arrays on
# the 14.5a cubic fixtures and on the two committed CFF faces at their default
# instance. `on` uses 1/0 for on/off-curve so the V pin can compare ints.
# These are the pen's own points after otRound, with implied midpoints left
# implicit — the glyf encoding stores the off-curve controls verbatim.
CU2QU = {
    'max_err': 1.0,
    'all_quadratic': True,
    # The unrounded intersection fontTools computes for the bowl cubic, which
    # otRound turns into the pinned integer control (50, 102).
    'float_bowl_control': [50.0, 101.51515151515152],
    # Break-fix: shifting C1 from (33,67) to (33,69) moves the rounded control
    # from (50,102) to (49,103). The V test pins the exact changed pair.
    'breakfix_bowl': {'c1': [33, 69], 'point': [49, 103]},
    'fixtures': {
        'tri': {'xs': [0, 100, 50], 'ys': [0, 0, 80], 'on': [1, 1, 1], 'ends': [2]},
        'bowl': {'xs': [0, 50, 100], 'ys': [0, 102, 0], 'on': [1, 0, 1], 'ends': [2]},
        'lead': {'xs': [100, 50, 45, 43, 40, 40, 40, 70],
                 'ys': [0, 91, 65, 52, 40, 40, 40, 20],
                 'on': [1, 0, 1, 0, 0, 1, 0, 0], 'ends': [7]},
        'run2': {'xs': [0, 30, 50, 70, 100], 'ys': [0, 90, 90, 90, 0],
                 'on': [1, 0, 1, 0, 1], 'ends': [4]},
        'cff1_0': {
            'xs': [89, 565, 565, 89, 197, 271, 325, 329, 381, 454, 325, 275,
                   209, 444, 378, 329, 154, 154, 281, 498, 372, 498],
            'ys': [0, 0, 660, 660, 58, 190, 293, 293, 190, 58, 387, 481, 600,
                   600, 481, 387, 110, 572, 340, 110, 340, 572],
            'on': [1] * 22, 'ends': [3, 9, 15, 18, 21]},
        'cff1_2': {
            'xs': [203, 221, 253, 268, 272, 288, 320, 338, 369, 172, 3, 88,
                   151, 390, 452, 541, 319, 225],
            'ys': [367, 422, 531, 588, 588, 531, 422, 367, 267, 267, 0, 0,
                   200, 200, 0, 0, 656, 656],
            'on': [1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            'ends': [9, 17]},
        'cff1_28': {
            'xs': [194, 240, 319, 355, 358, 365, 433, 433, 433, 353, 264, 206,
                   107, 73, 105, 134, 208, 250, 290, 333, 350, 351, 195, 51,
                   51, 51, 133, 217, 182, 132, 132, 132, 173, 269, 351, 351,
                   316, 252],
            'ys': [-12, -12, 29, 58, 58, 0, 0, 298, 389, 498, 498, 498, 458,
                   435, 379, 397, 429, 429, 429, 394, 340, 309, 292, 208, 126,
                   60, -12, 56, 56, 91, 131, 163, 209, 241, 250, 119, 88, 56],
            'on': [1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0,
                   0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 1, 0, 0],
            'ends': [26, 37]},
        'cff2_0': {
            'xs': [96, 528, 528, 96, 144, 246, 310, 314, 376, 476, 310, 254,
                   160, 462, 368, 314, 134, 134, 288, 488, 336, 488],
            'ys': [0, 0, 660, 660, 32, 208, 314, 314, 208, 32, 366, 458, 626,
                   626, 458, 366, 74, 610, 340, 74, 340, 610],
            'on': [1] * 22, 'ends': [3, 9, 15, 18, 21]},
        'cff2_2': {
            'xs': [10, 42, 182, 203, 240, 258, 262, 280, 317, 338, 476, 510,
                   274, 246, 112, 405, 405, 112],
            'ys': [0, 0, 396, 456, 565, 626, 626, 565, 456, 396, 0, 0, 660,
                   660, 236, 236, 264, 264],
            'on': [1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1],
            'ends': [13, 17]},
        'cff2_3': {
            'xs': [100, 284, 397, 528, 528, 528, 448, 382, 382, 433, 486, 486,
                   486, 371, 272, 100, 132, 132, 258, 354, 454, 454, 454, 360,
                   252, 132, 132, 272, 379, 496, 496, 496, 376, 272],
            'ys': [0, 0, 0, 98, 192, 261, 342, 352, 356, 371, 448, 500, 581,
                   660, 660, 660, 366, 632, 632, 632, 572, 498, 437, 366, 366,
                   28, 338, 338, 338, 265, 190, 106, 28, 28],
            'on': [1, 1, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 1, 1, 1, 1,
                   0, 0, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1],
            'ends': [15, 24, 33]},
    },
    # Half-unit rounding boundaries where the two f64 implementations differ
    # by one unit. Kept as a recorded residual, not a tolerance on the exact
    # fixtures above.
    'boundary_residual': {
        'cff1_3': {'axis': 'ys', 'indices': [4, 13], 'delta': 1},
        'cff2_28': {'axis': 'ys', 'indices': [27], 'delta': 1},
    },
}

# Original OTF vs converted TTF through harfara's own rasterizers at three
# sizes. Every box matches exactly. The sums are FNV-1a(xor, 16777619) of the
# coverage bytes on each side. diff is [max abs, mean abs, fraction > 16].
REVERSE_RASTER = {
    'gids': [0, 2, 3, 28],
    'sizes': [16, 32, 64],
    'cff1': {
        'boxes': {
            '16:0': [-1, 11, 9, 11], '16:2': [0, 11, 9, 11],
            '16:3': [-1, 11, 8, 11], '16:28': [0, 8, 7, 9],
            '32:0': [-2, 22, 17, 22], '32:2': [0, 21, 18, 21],
            '32:3': [-2, 21, 16, 21], '32:28': [-1, 16, 13, 17],
            '64:0': [-5, 43, 32, 43], '64:2': [0, 42, 35, 42],
            '64:3': [-5, 42, 31, 42], '64:28': [-3, 32, 25, 33],
        },
        'sum_orig': {
            '16:0': 3347044954, '16:2': 145962528, '16:3': 2806801105,
            '16:28': 2395843395, '32:0': 3025408556, '32:2': 2914902663,
            '32:3': 1430230370, '32:28': 2151914968, '64:0': 4063024550,
            '64:2': 463953126, '64:3': 1447204199, '64:28': 3639583608,
        },
        'sum_conv': {
            '16:0': 3347044954, '16:2': 1187273492, '16:3': 2832088012,
            '16:28': 1078501590, '32:0': 3025408556, '32:2': 1802594248,
            '32:3': 3114171690, '32:28': 2558018201, '64:0': 4063024550,
            '64:2': 1405641695, '64:3': 891150023, '64:28': 2000318693,
        },
        'diff': {
            '16:2': [7, 0.242, 0.0], '16:3': [37, 5.852, 0.159],
            '16:28': [55, 5.921, 0.111], '32:2': [15, 0.272, 0.0],
            '32:3': [70, 3.381, 0.080], '32:28': [51, 3.905, 0.095],
            '64:2': [23, 0.120, 0.002], '64:3': [49, 1.633, 0.036],
            '64:28': [76, 3.652, 0.079],
        },
    },
    'cff2': {
        'boxes': {
            '16:0': [-1, 11, 8, 11], '16:2': [0, 11, 9, 11],
            '16:3': [-1, 11, 8, 11], '16:28': [0, 8, 7, 9],
            '32:0': [-3, 22, 14, 22], '32:2': [0, 22, 17, 22],
            '32:3': [-3, 22, 14, 22], '32:28': [-1, 16, 12, 17],
            '64:0': [-6, 43, 28, 43], '64:2': [0, 43, 33, 43],
            '64:3': [-6, 43, 28, 43], '64:28': [-3, 32, 23, 33],
        },
        'sum_orig': {
            '16:0': 4048987166, '16:2': 1936394055, '16:3': 674272861,
            '16:28': 14502830, '32:0': 368503243, '32:2': 2572887164,
            '32:3': 3884271506, '32:28': 2650074863, '64:0': 405205613,
            '64:2': 295898768, '64:3': 394364360, '64:28': 3836540962,
        },
        'sum_conv': {
            '16:0': 3167089512, '16:2': 2406173056, '16:3': 2194132701,
            '16:28': 2095419863, '32:0': 1075293804, '32:2': 3945487078,
            '32:3': 25117432, '32:28': 479581067, '64:0': 2172354215,
            '64:2': 3976557174, '64:3': 2487657693, '64:28': 425563411,
        },
        'diff': {
            '16:0': [36, 9.886, 0.136], '16:2': [39, 3.101, 0.040],
            '16:3': [66, 16.977, 0.466], '16:28': [59, 7.286, 0.127],
            '32:0': [31, 8.263, 0.237], '32:2': [115, 3.128, 0.016],
            '32:3': [84, 7.422, 0.172], '32:28': [53, 8.069, 0.235],
            '64:0': [27, 3.365, 0.063], '64:2': [255, 2.085, 0.027],
            '64:3': [98, 5.914, 0.140], '64:28': [89, 5.714, 0.130],
        },
    },
}

REVERSE_TOL = {
    'ink_box': 0,          # pixels, exact through one rasterizer pair
    'ink_px_mean': 20.0,   # measured max 16.977 at 16:3 on the CFF2 face
    'ink_px_frac': 0.5,    # measured max 0.466 at 16:3 on the CFF2 face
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
    # The reverse leg's point pin must see a shifted control, and its ink bound
    # must reject a blown mean or fraction, through the same comparison shapes
    # the V test uses.
    bowl_pts = CU2QU['fixtures']['bowl']
    cu_detected = [0, 51, 100] != bowl_pts['xs']
    reverse_detected = any(
        d[1] > REVERSE_TOL['ink_px_mean'] or d[2] > REVERSE_TOL['ink_px_frac']
        for d in [[200.0, 25.0, 0.01], [200.0, 16.0, 0.6]]
    )
    return byte_detected and ops_detected and tol_detected and cu_detected and reverse_detected


def fixture(name):
    """Return one recorded fixture, with versions, by its name."""
    if name in FIXTURES:
        doc = FIXTURES[name]
    elif name == 'real':
        doc = REAL
    elif name == 'raster':
        doc = RASTER
    elif name == 'cu2qu':
        doc = CU2QU
    elif name == 'reverse_raster':
        doc = REVERSE_RASTER
    else:
        raise KeyError('unknown fixture %r' % name)
    return {
        'fixture': name,
        'versions': VERSIONS,
        'record': doc,
        'tolerance': TOL,
        'reverse_tolerance': REVERSE_TOL,
    }


def main():
    if len(sys.argv) == 2 and sys.argv[1] == '--control':
        if not positive_control():
            print('FATAL: positive control failed', file=sys.stderr)
            return 2
        print('positive control: byte, point, cu2qu and ink-tolerance corruptions are all detected')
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
