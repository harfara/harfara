#!/usr/bin/env python3
"""Nanoemoji equivalence harness for HarfAra's COLR v1 slice.

This is the house-pattern reference leg: it records what a *real* nanoemoji
run said, regenerates the tiny fonts when nanoemoji is installed, and keeps a
fontTools structural pin that works without nanoemoji. nanoemoji_test.v reads
the same committed fixtures and pins the HarfAra side in V, so neither side
depends on the other at test time.

Measured on 2026-11-30 with nanoemoji 0.16.0, fontTools 4.69.1,
picosvg 0.23.0 and resvg 0.44.0. Those exact versions are recorded in
testdata/nanoemoji-fixtures/pin.json; other versions may compile different
bytes even when the paint tree is the same, so the harness compares table
bytes for the pinned versions and decompiled trees for the byte-exception.

Usage:
    python tools/nanoemoji_ref.py                # regenerate if possible, then pin
    python tools/nanoemoji_ref.py --no-run       # structural pin only
    python tools/nanoemoji_ref.py --nanoemoji /path/to/nanoemoji[.exe]

When nanoemoji is absent the harness says so on stdout with the exact reason
(e.g. "SKIP nanoemoji regeneration: executable not found on PATH ...") and
still runs the fontTools structural pin. It never invents a reference.

What is pinned:
  * one.ttf: nanoemoji emits a single PaintGlyph(3) -> PaintSolid(0, 1.0)
    plus a ClipList. HarfAra's build_colr_v1_clip with the same paint and
    clip_static(2,2,100,100,800,600) produces the exact 76 COLR bytes, and
    build_cpal_v0([red], 1) the exact 18 CPAL bytes.
  * overlap.ttf: with shape reuse disabled nanoemoji emits two PaintGlyph
    layers. CPAL is byte-identical. COLR differs only in LayerList paint
    interleaving (HarfAra keeps shared paints in the LayerList, nanoemoji's
    fontTools interleaves a PaintSolid after each PaintGlyph); fontTools
    decompiles both to the same tree, which is the pin.
  * reuse.ttf: nanoemoji's default reuse emits PaintTranslate (format 14).
    HarfAra refuses it with "COLR v1: paint format 14 is not supported,
    want 1, 2, 10 or 11". That refusal is pinned, not hidden.
  * Rendering: nanoemoji's own colr_to_svg conversion rasterized by its
    bundled resvg. At 80px the glyph edges are pixel-aligned and HarfAra's
    area, alpha sum and RGBA checksum match the reference exactly. At 8px
    the two rasterizers antialias differently, so only HarfAra's pixels are
    pinned byte-for-byte.

Not proven here: Skia colr_test (nanoemoji's own font renderer) was not
available; format 14/transform/gradient/var paints are refused rather than
compared; bitmap and SVG-in-OT color formats are out of scope. See the
"unproven" list in pin.json.
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIXTURES = ROOT / 'testdata' / 'nanoemoji-fixtures'
PIN = json.loads((FIXTURES / 'pin.json').read_text(encoding='utf-8'))


def require(ok, message):
    if not ok:
        raise AssertionError(message)


def note(message):
    print(message, flush=True)


def find_nanoemoji(explicit):
    candidates = []
    if explicit:
        candidates.append(explicit)
    for name in ('NANOEMOJI', 'HARFARA_NANOEMOJI'):
        if os.environ.get(name):
            candidates.append(os.environ[name])
    next_to_python = Path(sys.executable).parent
    candidates.append(str(next_to_python / 'nanoemoji.exe'))
    candidates.append(str(next_to_python / 'nanoemoji'))
    candidates.append('nanoemoji')
    tried = []
    for candidate in candidates:
        found = shutil.which(candidate)
        tried.append(candidate)
        if found:
            return found
    return None, 'executable not found on PATH; tried %s (pip install nanoemoji==%s, or set NANOEMOJI=...)' % (
        ', '.join(tried), PIN['versions']['nanoemoji'])


def import_fonttools():
    try:
        from fontTools.ttLib import TTFont, newTable
        return TTFont, newTable
    except Exception as exc:
        return None, '%s: %s' % (type(exc).__name__, exc)


def paint_dict(font, paint, colr):
    """Normalize one fontTools paint into the JSON shape used by pin.json."""
    fmt = int(paint.Format)
    if fmt == 1:
        layers = colr.LayerList.Paint
        return {
            'format': 1,
            'layers': [paint_dict(font, layers[paint.FirstLayerIndex + i], colr)
                       for i in range(paint.NumLayers)],
        }
    if fmt == 2:
        return {'format': 2, 'palette': int(paint.PaletteIndex),
                'alpha': float(paint.Alpha)}
    if fmt == 10:
        name = paint.Glyph
        gid = font.getGlyphID(name) if name in font.getGlyphOrder() else int(name)
        return {'format': 10, 'glyph': gid,
                'child': paint_dict(font, paint.Paint, colr)}
    if fmt == 14:
        return {'format': 14, 'dx': int(paint.dx), 'dy': int(paint.dy),
                'child': paint_dict(font, paint.Paint, colr)}
    return {'format': fmt}


def colr_snapshot(font):
    colr = font['COLR'].table
    records = {}
    for rec in colr.BaseGlyphList.BaseGlyphPaintRecord:
        records[rec.BaseGlyph] = paint_dict(font, rec.Paint, colr)
    clips = {}
    if colr.ClipList:
        for name, box in colr.ClipList.clips.items():
            clips[name] = [int(box.xMin), int(box.yMin),
                           int(box.xMax), int(box.yMax)]
    return records, clips


def cpal_snapshot(font):
    out = []
    for palette in font['CPAL'].palettes:
        out.append([[int(c.red), int(c.green), int(c.blue), int(c.alpha)]
                    for c in palette])
    return out


def check_bytes_and_tree(font, fixture, label):
    """fontTools decompilation of one fixture, checked against pin.json."""
    actual_colr = font.reader['COLR'].hex()
    actual_cpal = font.reader['CPAL'].hex()
    require(actual_colr == fixture['colr_hex'],
            '%s: COLR bytes moved: %s != %s' % (label, actual_colr, fixture['colr_hex']))
    require(actual_cpal == fixture['cpal_hex'],
            '%s: CPAL bytes moved: %s != %s' % (label, actual_cpal, fixture['cpal_hex']))
    records, clips = colr_snapshot(font)
    glyph = fixture['glyph']
    require(glyph in records, '%s: no base glyph %s in COLR' % (label, glyph))
    tree = records[glyph]
    expected_tree = fixture['paint_tree']
    require(tree == expected_tree,
            '%s: paint tree moved: %s != %s' % (label, tree, expected_tree))
    if 'clip_box' in fixture:
        require(clips.get(glyph) == fixture['clip_box'],
                '%s: clip box moved: %s != %s' % (label, clips.get(glyph),
                                                  fixture['clip_box']))
    colors = cpal_snapshot(font)
    require(len(colors) == 1 and colors[0] == fixture['palette_rgba'],
            '%s: CPAL palette 0 moved: %s != %s' % (label, colors, fixture['palette_rgba']))
    note('PASS %s: fontTools tree, clip, palette and table bytes' % label)
    return tree


def check_harfara_writer_claim(TTFont, newTable, fixture, name):
    """Check the recorded HarfAra writer bytes against the nanoemoji claim."""
    claim = fixture.get('harfara_writer')
    if not claim:
        return
    if name == 'one':
        require(claim['colr_hex'] == fixture['colr_hex'],
                'one: HarfAra COLR claim is not byte-identical to nanoemoji')
        require(claim['cpal_hex'] == fixture['cpal_hex'],
                'one: HarfAra CPAL claim is not byte-identical to nanoemoji')
        note('PASS one: HarfAra writer claim is byte-identical to nanoemoji')
        return
    # Two-layer COLR: compare decompiled trees, not byte order.
    ref_font = TTFont(str(FIXTURES / fixture['ttf']))
    our_font = TTFont()
    our_font.setGlyphOrder(list(ref_font.getGlyphOrder()))
    table = newTable('COLR')
    table.decompile(bytes.fromhex(claim['colr_hex']), our_font)
    our_font['COLR'] = table
    ref_tree = colr_snapshot(ref_font)[0][fixture['glyph']]
    our_tree = colr_snapshot(our_font)[0][fixture['glyph']]
    require(our_tree == ref_tree,
            '%s: HarfAra writer COLR decompiled to %s, nanoemoji to %s'
            % (name, our_tree, ref_tree))
    require(claim['cpal_hex'] == fixture['cpal_hex'],
            '%s: HarfAra CPAL claim is not byte-identical' % name)
    note('PASS %s: HarfAra writer tree matches nanoemoji; CPAL bytes match' % name)


def regenerate(TTFont, exe, tmpdir):
    """Run nanoemoji on the committed SVGs; return {name: TTFont}."""
    script_dir = str(Path(exe).resolve().parent)
    env = os.environ.copy()
    env['PATH'] = script_dir + os.pathsep + env.get('PATH', '')
    result = {}
    for name, fixture in PIN['fixtures'].items():
        build_dir = tmpdir / ('build-' + name)
        output = tmpdir / (name + '.ttf')
        cmd = [exe] + list(PIN['flags']) + list(fixture.get('extra_flags', []))
        cmd += ['--output_file=%s' % output, '--build_dir=%s' % build_dir,
                str(FIXTURES / fixture['svg'])]
        proc = subprocess.run(cmd, env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True)
        require(proc.returncode == 0,
                '%s: nanoemoji exited %d: %s' % (name, proc.returncode,
                                                proc.stdout[-2000:]))
        regenerated = TTFont(str(output))
        actual = (regenerated.reader['COLR'].hex(),
                  regenerated.reader['CPAL'].hex())
        expected = (fixture['colr_hex'], fixture['cpal_hex'])
        require(actual == expected,
                '%s: regenerated tables differ from pin: %s != %s'
                % (name, actual, expected))
        committed = TTFont(str(FIXTURES / fixture['ttf']))
        require(actual == (committed.reader['COLR'].hex(),
                           committed.reader['CPAL'].hex()),
                '%s: regenerated tables differ from committed font' % name)
        result[name] = regenerated
        note('PASS %s: nanoemoji 0.16.0 regenerated the pinned COLR/CPAL bytes' % name)
    return result


def png_metrics(path):
    from PIL import Image
    image = Image.open(str(path)).convert('RGBA')
    data = image.tobytes()
    return {
        'bbox': list(image.getbbox()),
        'alpha_sum': sum(data[i] for i in range(3, len(data), 4)),
        'opaque': sum(1 for i in range(3, len(data), 4) if data[i] == 255),
        'checksum': sum(data),
    }


def check_render(rendered, tmpdir):
    """nanoemoji's COLR->SVG plus resvg is the rendering oracle we can run."""
    try:
        from PIL import Image  # noqa: F401
    except Exception as exc:
        note('SKIP reference rendering: Pillow unavailable: %s: %s'
             % (type(exc).__name__, exc))
        return
    resvg = shutil.which('resvg')
    if not resvg:
        note('SKIP reference rendering: resvg executable not found on PATH '
             '(pip install resvg-cli)')
        return
    for name, font in rendered.items():
        fixture = PIN['fixtures'][name]
        reference = fixture.get('reference_render')
        if not reference:
            continue
        svg_dir = tmpdir / ('svg-' + name)
        svg_dir.mkdir(exist_ok=True)
        cmd = [sys.executable, '-m', 'nanoemoji.generate_svgs_from_colr',
               '--output_dir=%s' % svg_dir, str(FIXTURES / fixture['ttf'])]
        proc = subprocess.run(cmd, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True)
        require(proc.returncode == 0,
                '%s: colr_to_svg failed: %s' % (name, proc.stdout[-2000:]))
        svg = svg_dir / '00002.svg'
        require(svg.exists(), '%s: colr_to_svg wrote no base glyph SVG' % name)
        for size_str, expected in reference.items():
            if not size_str.isdigit():
                continue
            size = int(size_str)
            png = tmpdir / ('ref-%s-%d.png' % (name, size))
            proc = subprocess.run([resvg, '-w', str(size), '-h', str(size),
                                   str(svg), str(png)],
                                  stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT, text=True)
            require(proc.returncode == 0,
                    '%s/%s: resvg failed: %s' % (name, size, proc.stdout[-1000:]))
            actual = png_metrics(png)
            for key, value in expected.items():
                require(actual[key] == value,
                        '%s/%s: reference %s moved: %s != %s'
                        % (name, size, key, actual[key], value))
            note('PASS %s/%s: nanoemoji+resvg reference metrics' % (name, size))


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--nanoemoji', help='path to the nanoemoji executable')
    parser.add_argument('--no-run', action='store_true',
                        help='do not regenerate; still run the structural pin')
    parser.add_argument('--tmpdir', help='build directory (defaults to $TMPDIR)')
    args = parser.parse_args(argv)

    TTFont, newTable = import_fonttools()
    if TTFont is None:
        note('SKIP fontTools structural pin: %s (pip install fonttools==%s)'
             % (newTable, PIN['versions']['fontTools']))
        note('SKIP nanoemoji equivalence: fontTools is a nanoemoji dependency')
        return 0

    rendered = {}
    if not args.no_run:
        found = find_nanoemoji(args.nanoemoji)
        if isinstance(found, tuple):
            note('SKIP nanoemoji regeneration: %s' % found[1])
        else:
            # ninja, picosvg, resvg and the other nanoemoji helpers are
            # installed beside the executable in a pip venv.
            os.environ['PATH'] = str(Path(found).parent) + os.pathsep + os.environ.get('PATH', '')
            root = args.tmpdir or os.environ.get('TMPDIR') or None
            with tempfile.TemporaryDirectory(prefix='harfara-nanoemoji-',
                                             dir=root) as tmp:
                rendered = regenerate(TTFont, found, Path(tmp))
                check_render(rendered, Path(tmp))

    for name, fixture in PIN['fixtures'].items():
        font = rendered.get(name) or TTFont(str(FIXTURES / fixture['ttf']))
        check_bytes_and_tree(font, fixture, name)
        check_harfara_writer_claim(TTFont, newTable, fixture, name)
    reuse = PIN['fixtures']['reuse']
    require(any(node.get('format') == 14
                for node in reuse['paint_tree']['layers']),
            'reuse: pin no longer records PaintTranslate format 14')
    require('paint format 14 is not supported' in reuse['harfara_refusal'],
            'reuse: HarfAra refusal pin no longer names format 14')
    require('format 14 is not supported' in reuse['harfara_extended_refusal'],
            'reuse: HarfAra extended refusal pin no longer names format 14')
    note('PASS reuse: HarfAra refusals for nanoemoji PaintTranslate are recorded')
    note('PASS all fontTools structural pins; unproven items: %s'
         % '; '.join(PIN['unproven']))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except AssertionError as exc:
        note('FAIL %s' % exc)
        sys.exit(1)
