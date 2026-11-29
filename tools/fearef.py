#!/usr/bin/env python3
"""Reference leg for the 14.3h FEA integration gate.

This is the house-pattern counterpart of tools/hintref.py: a small, versioned
record of what the reference stack said, so a V test can pin it without calling
Python. The numbers below were measured with fontTools 4.66.1 (feaLib table
fields) and uharfbuzz 0.56.2 (shaped rows at scale == upem, so advances and
offsets are in design units). A .fea fixture here is a pair of source halves:
harfara.font.compile_fea refuses a source that mixes `sub` and `pos` rules, so
the fixture compiles one GSUB half and one GPOS half and the integration test
installs both tables in one scratch font. fontTools accepts both halves in one
source and wrote the fields recorded here.

Each shaped row is [gid, cluster, advance, x_offset, y_offset]. Lookup *indices*
are reference-side numbering: fontTools numbers the feature's own lookup before
a named one, while the V compiler keeps declaration order. The semantic fields
(tags, lookup types, coverages, values, and the shaped rows) are the pins; the
V test compares those, not the byte layout.

Usage:

    python3 tools/fearef.py all.fea
    python3 tools/fearef.py no_singlepos.fea
    python3 tools/fearef.py --control
"""
import json
import sys

VERSIONS = {
    'fontTools': '4.66.1',
    'uharfbuzz': '0.56.2',
}

GLYPH_ORDER = ['.notdef', 'A', 'B', 'C', 'D', 'f', 'i', 'fi']

CMAP = {
    '0x41': 'A', '0x42': 'B', '0x43': 'C', '0x44': 'D',
    '0x66': 'f', '0x69': 'i',
}

ALL_GSUB = (
    'languagesystem DFLT dflt;\n'
    'lookup Single { sub A by D; } Single;\n'
    'feature liga { sub f i by fi; } liga;\n'
    "feature calt { sub A' lookup Single C; } calt;\n"
)

ALL_GPOS = (
    'languagesystem DFLT dflt;\n'
    'lookup Kern { pos A B -40; } Kern;\n'
    'feature kern { pos D <-5 0 30 0>; lookup Kern; } kern;\n'
)

# The kern feature still exists after the SinglePos rule is deleted; it names
# only the PairPos lookup. This is the deletion arm of the integration gate.
NO_SINGLEPOS_GPOS = (
    'languagesystem DFLT dflt;\n'
    'lookup Kern { pos A B -40; } Kern;\n'
    'feature kern { lookup Kern; } kern;\n'
)

GSUB_FIELDS = {
    'version': 0x00010000,
    'scripts': ['DFLT'],
    'features': {'calt': [2], 'liga': [1]},
    'lookups': [
        {'type': 1, 'mapping': {'A': 'D'}},
        {'type': 4, 'ligatures': {'f': [['fi', ['i']]]}},
        {
            'type': 6, 'format': 3,
            'input': ['A'], 'lookahead': ['C'], 'backtrack': [],
            'records': [[0, 0]],
        },
    ],
}

FIXTURES = {
    'all.fea': {
        'sources': {'GSUB': ALL_GSUB, 'GPOS': ALL_GPOS},
        'fonttools': {
            'GSUB': GSUB_FIELDS,
            'GPOS': {
                'version': 0x00010000,
                'scripts': ['DFLT'],
                'features': {'kern': [1, 0]},
                'lookups': [
                    {
                        'type': 2, 'format': 1,
                        'value_format1': 4, 'value_format2': 0,
                        'pairs': {'A': [['B', -40]]},
                    },
                    {
                        'type': 1, 'format': 1, 'glyphs': ['D'],
                        'value_format': 5, 'value': [-5, 0, 30, 0],
                    },
                ],
            },
        },
        'uharfbuzz': {
            # pair kern only: A B tightens A by 40
            'AB': [[1, 0, 460, 0, 0], [2, 1, 500, 0, 0]],
            # chain single A->D, then SinglePos D: advance 530, xPlacement -5
            'AC': [[4, 0, 530, -5, 0], [3, 1, 500, 0, 0]],
            # liga f i -> fi (cluster 0), chain A->D before C, SinglePos D
            'fiAC': [[7, 0, 500, 0, 0], [4, 2, 530, -5, 0], [3, 3, 500, 0, 0]],
            # liga plus the pair kern; the chain needs C and does not fire
            'fiAB': [[7, 0, 500, 0, 0], [1, 2, 460, 0, 0], [2, 3, 500, 0, 0]],
        },
    },
    'no_singlepos.fea': {
        'sources': {'GSUB': ALL_GSUB, 'GPOS': NO_SINGLEPOS_GPOS},
        'fonttools': {
            'GSUB': GSUB_FIELDS,
            'GPOS': {
                'version': 0x00010000,
                'scripts': ['DFLT'],
                'features': {'kern': [0]},
                'lookups': [
                    {
                        'type': 2, 'format': 1,
                        'value_format1': 4, 'value_format2': 0,
                        'pairs': {'A': [['B', -40]]},
                    },
                ],
            },
        },
        'uharfbuzz': {
            'AB': [[1, 0, 460, 0, 0], [2, 1, 500, 0, 0]],
            'AC': [[4, 0, 500, 0, 0], [3, 1, 500, 0, 0]],
            'fiAC': [[7, 0, 500, 0, 0], [4, 2, 500, 0, 0], [3, 3, 500, 0, 0]],
            'fiAB': [[7, 0, 500, 0, 0], [1, 2, 460, 0, 0], [2, 3, 500, 0, 0]],
        },
    },
}

TOL = {'advance': 1.0}


def positive_control():
    """Corrupt one recorded advance by 50 units and require detection.

    A reference leg that cannot see a 50-unit lie cannot pin an integration
    test. The comparison runs over the whole recorded row, so it exercises the
    same field the V test reads rather than a separate arithmetic check."""
    recorded = FIXTURES['all.fea']['uharfbuzz']['AB']
    corrupted = [list(row) for row in recorded]
    corrupted[0][2] += 50
    return any(
        abs(got[2] - want[2]) > TOL['advance']
        for got, want in zip(corrupted, recorded)
    )


def fixture(name):
    """Return one recorded fixture by its .fea name."""
    key = name if name in FIXTURES else name + '.fea'
    if key not in FIXTURES:
        raise KeyError('unknown fixture %r' % name)
    return {
        'fixture': key,
        'versions': VERSIONS,
        'glyph_order': GLYPH_ORDER,
        'cmap': CMAP,
        'sources': FIXTURES[key]['sources'],
        'fonttools_4_66_1': FIXTURES[key]['fonttools'],
        'uharfbuzz_0_56_2': FIXTURES[key]['uharfbuzz'],
    }


def main():
    if len(sys.argv) == 2 and sys.argv[1] == '--control':
        if not positive_control():
            print('FATAL: positive control failed', file=sys.stderr)
            return 2
        print('positive control: a 50-unit advance corruption is detected')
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
