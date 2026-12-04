// caret draws what layout/geometry.v answers: every caret of three lines
// and one selection highlight per line, over the ink.
//
// There is no window here on purpose, the way examples/hello has none: the
// picture is the proof. `v run .` writes caret.png beside this file and
// prints the caret coordinates it drew, so the numbers and the image check
// each other: every bar in the picture is one number in the table.
//
// The three lines are one per direction. The mixed line's seam shows the
// paragraph-side rule directly: carets 6 and 10 share one bar at the
// space/meem edge, the way geometry_test.v pins.
module main

import harfara.layout
import harfara.shape
import corpus
import paint

const em_px = 32.0
const margin = 30.0
const gap = 34.0

struct DemoLine {
	text string
	from int
	to   int
}

const demo = [
	DemoLine{'Hello', 1, 4},
	DemoLine{'سلام', 0, 4},
	DemoLine{'Hello سلام', 6, 10},
]

fn main() {
	ctx := shape.new_context()
	arabic := shape.load_font_file(corpus.font('Amiri-Regular.ttf')) or {
		panic('cannot open Amiri: ${err}')
	}
	mut fs := shape.new_font_set()
	fs.add(arabic)

	// Lay every line out once: the canvas is measured from the answers, so
	// changing the text cannot silently crop the last line.
	mut lines := []layout.Line{cap: demo.len}
	mut width := 0.0
	mut ascent := 0.0
	mut descent := 0.0
	for d in demo {
		line := layout.layout_paragraph(ctx, d.text.runes(), .auto, fs, em_px)
		if line.width > width {
			width = line.width
		}
		if line.ascent > ascent {
			ascent = line.ascent
		}
		if line.descent > descent {
			descent = line.descent
		}
		lines << line
	}
	canvas_w := int(width) + int(2 * margin) + 1
	canvas_h := int((ascent + descent + gap) * f64(demo.len)) + int(2 * margin)
	mut canvas := paint.new_canvas(canvas_w, canvas_h, 0xff)

	mut baseline := margin + ascent
	for i, d in demo {
		line := lines[i]
		cps := d.text.runes()
		// The highlight goes under the ink: one box per visual run.
		for r in line.selection_rects(d.from, d.to) {
			x0 := int(margin + r.x)
			y0 := int(baseline + r.y)
			canvas.rect(x0, y0, int(margin + r.x + r.w + 0.5), int(baseline + r.y + r.h + 0.5),
				0xe2)
		}
		for g in line.glyphs {
			f := g.font or { continue }
			canvas.draw_glyph(f, g, baseline, em_px)
		}
		// One bar per caret, drawn after the ink.
		top := int(baseline - line.ascent)
		bottom := int(baseline + line.descent)
		mut stops := []f64{}
		for p in 0 .. cps.len + 1 {
			cx, _ := line.caret_xy(p)
			stops << cx
			canvas.vline(int(margin + cx + 0.5), top, bottom, 0x66)
		}
		println('${d.text} | width=${line.width:.2f} carets=${stops}')
		baseline += ascent + descent + gap
	}
	canvas.write_png('caret.png')
	println('drew ${demo.len} lines to caret.png')
}
