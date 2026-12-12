# module layout


## Contents
- [Constants](#Constants)
- [advance_quads](#advance_quads)
- [apply_align](#apply_align)
- [apply_spacing](#apply_spacing)
- [apply_vertical_advances](#apply_vertical_advances)
- [break_kind](#break_kind)
- [break_opportunities](#break_opportunities)
- [break_opportunities_str](#break_opportunities_str)
- [byte_offset_of_rune](#byte_offset_of_rune)
- [clamp_index](#clamp_index)
- [cluster_prefix](#cluster_prefix)
- [effective_class](#effective_class)
- [ellipsize_line](#ellipsize_line)
- [ellipsize_line_str](#ellipsize_line_str)
- [grapheme_breaks](#grapheme_breaks)
- [hyphen_patterns](#hyphen_patterns)
- [hyphenate](#hyphenate)
- [is_break_after_hyphen_break](#is_break_after_hyphen_break)
- [is_line_end_space](#is_line_end_space)
- [is_mandatory_break](#is_mandatory_break)
- [is_mandatory_break_at](#is_mandatory_break_at)
- [is_markish](#is_markish)
- [is_prohibited_end](#is_prohibited_end)
- [is_prohibited_start](#is_prohibited_start)
- [is_prohibited_start_after_space](#is_prohibited_start_after_space)
- [is_space_at](#is_space_at)
- [is_space_or_mark](#is_space_or_mark)
- [kern_pairs](#kern_pairs)
- [larger](#larger)
- [layout_paragraph](#layout_paragraph)
- [layout_paragraph_profiled](#layout_paragraph_profiled)
- [layout_paragraph_profiled_str](#layout_paragraph_profiled_str)
- [layout_paragraph_str](#layout_paragraph_str)
- [layout_paragraph_str_with](#layout_paragraph_str_with)
- [layout_paragraph_with](#layout_paragraph_with)
- [line_ink_box](#line_ink_box)
- [log_attrs](#log_attrs)
- [mark_indices_by_cluster](#mark_indices_by_cluster)
- [mark_script](#mark_script)
- [measure_line](#measure_line)
- [measure_paragraph](#measure_paragraph)
- [measure_paragraph_str](#measure_paragraph_str)
- [measure_paragraph_str_with](#measure_paragraph_str_with)
- [measure_paragraph_with](#measure_paragraph_with)
- [measure_vertical_line](#measure_vertical_line)
- [neighbour_script](#neighbour_script)
- [place_glyphs](#place_glyphs)
- [place_glyphs_vertical](#place_glyphs_vertical)
- [position_marks](#position_marks)
- [run_origin](#run_origin)
- [segment_width](#segment_width)
- [sentence_breaks](#sentence_breaks)
- [sentence_tables](#sentence_tables)
- [shaped_mark_offset](#shaped_mark_offset)
- [single_positions](#single_positions)
- [slice_for_column](#slice_for_column)
- [slice_for_range](#slice_for_range)
- [substitute_in_fonts](#substitute_in_fonts)
- [vkern_pairs](#vkern_pairs)
- [width_of_range](#width_of_range)
- [word_breaks](#word_breaks)
- [word_tables](#word_tables)
- [wrap_paragraph](#wrap_paragraph)
- [wrap_paragraph_str](#wrap_paragraph_str)
- [wrap_paragraph_str_with](#wrap_paragraph_str_with)
- [wrap_paragraph_str_with_policy](#wrap_paragraph_str_with_policy)
- [wrap_paragraph_with](#wrap_paragraph_with)
- [wrap_paragraph_with_policy](#wrap_paragraph_with_policy)
- [Align.from](#Align.from)
- [BreakKind.from](#BreakKind.from)
- [EllipsizeMode.from](#EllipsizeMode.from)
- [QuadOrigin.from](#QuadOrigin.from)
- [Stage.from](#Stage.from)
- [WrapMode.from](#WrapMode.from)
- [BreakPolicy](#BreakPolicy)
- [Align](#Align)
- [BreakKind](#BreakKind)
- [EllipsizeMode](#EllipsizeMode)
- [QuadOrigin](#QuadOrigin)
- [Stage](#Stage)
- [WrapMode](#WrapMode)
- [BreakOpportunity](#BreakOpportunity)
- [GlyphQuad](#GlyphQuad)
- [GraphemeOpts](#GraphemeOpts)
- [Hit](#Hit)
- [HyphenBreaks](#HyphenBreaks)
  - [opportunities](#opportunities)
- [KernOptions](#KernOptions)
- [LayoutOptions](#LayoutOptions)
- [Line](#Line)
  - [hit_test](#hit_test)
  - [caret_xy](#caret_xy)
  - [selection_rects](#selection_rects)
  - [draw_order](#draw_order)
- [LogAttr](#LogAttr)
- [Profiler](#Profiler)
  - [stage_ticks](#stage_ticks)
  - [stage_calls](#stage_calls)
  - [stage_units](#stage_units)
  - [total_ticks](#total_ticks)
- [SelectionRect](#SelectionRect)
- [SentenceOpts](#SentenceOpts)
- [SentenceTables](#SentenceTables)
- [TextMetrics](#TextMetrics)
- [Uax14Breaks](#Uax14Breaks)
  - [opportunities](#opportunities)
- [WordOpts](#WordOpts)
- [WordTables](#WordTables)
- [WrappedLine](#WrappedLine)

## Constants
```v
const hyphen_left_min = 2
```

hyphen_left_min is how many characters of a word a break must leave on its left. TeX's \lefthyphenmin for English is 2.

[[Return to contents]](#Contents)

```v
const hyphen_right_min = 3
```

hyphen_right_min is how many characters of a word a break must leave on its right. TeX's \righthyphenmin for English is 3.

[[Return to contents]](#Contents)

## advance_quads
```v
fn advance_quads(line &Line, atlas_w int, atlas_h int, origin QuadOrigin) []GlyphQuad
```

advance_quads answers one quad per glyph in visual order. The box is the advance box (x to x+advance, baseline +- ascent/descent), which is what a caller needs to place ink; ink extents come from box_only on the font. atlas_w/h convert pixel edges to uv; origin selects y direction.

[[Return to contents]](#Contents)

## apply_align
```v
fn apply_align(ctx &shape.Context, mut line Line, cps []rune, from int, to int, base_dir shape.Direction, fs &shape.FontSet, em_px f64, options &LayoutOptions, target f64, is_last bool)
```

apply_align resolves a laid-out line against a target width: shifting for center and right, stretching for justify.

The target is the wrap width for a wrapped line and the caller's align_width for a single one; [from, to) is the line's range in cps, the whole text for a single line. Clusters arriving here are absolute — a slice keeps the paragraph's — so the kashida re-layout works on the slice and re-bases by from, while the space stretch reads the whole text. is_last marks the paragraph's last line, which justification leaves flush: stretching a closing half-line spreads its words across the whole width, which is what justification refuses to do, Pango included.

Kashida needs the text re-shaped, so it re-lays the line's own range out rather than editing glyphs, and only for a uniform Arabic line (letters, spaces and marks, nothing else): a mixed line re-laid from its slice can order differently from the paragraph it was cut out of. Everything else stretches its spaces, and a line with no stretchable point keeps its width: a short word is not an error.

[[Return to contents]](#Contents)

## apply_spacing
```v
fn apply_spacing(mut glyphs []shape.Glyph, props &ucd.Properties, cps []rune, letter_spacing f64,
	word_spacing f64)
```

apply_spacing adds the caller's letter and word spacing to the run's advances.

It runs on the shaped run before place_glyphs, and it edits advance rather than x. See the comment at the call site for why the order and the choice of field are the two that matter.

[[Return to contents]](#Contents)

## apply_vertical_advances
```v
fn apply_vertical_advances(mut glyphs []shape.Glyph, em_px f64)
```

apply_vertical_advances swaps each glyph's advance for its vertical one, so the downward pass accumulates vmtx steps. It runs after substitution because substitution and horizontal kerning both settle horizontal advances, which a vertical pen has no use for, and before spacing because spacing adds onto whatever advance the pen accumulates.

A glyph from a font with no vertical metrics keeps the horizontal advance it was shaped with: a zero step would pile every fallback glyph at one y, and a missing vmtx is the common case for a Latin fallback face, not an error.

[[Return to contents]](#Contents)

## break_kind
```v
fn break_kind(cps []rune, classes []ucd.LineBreakClass, quote []ucd.CodeRange,
	ea []ucd.CodeRange, eu []ucd.CodeRange, prev_broke bool, closes_span bool, i int,
	raw_classes []ucd.LineBreakClass) BreakKind
```

break_kind is the class of break between two characters, which is what rules LB3 through LB21 all answer.

The rules are in the specification's order and each one that answers stops the search, because a later rule may not override an earlier one. A rule that does not apply falls through to the next rather than returning nothing, because "no rule matched" and "a later rule matched" are the same thing to every rule below it.

[[Return to contents]](#Contents)

## break_opportunities
```v
fn break_opportunities(ctx &shape.Context, cps []rune, mandatory_first bool) []BreakOpportunity
```

break_opportunities returns every position in cps where a line may end, in the order the text is written.

mandatory_first says whether a mandatory break ends the run. A caller laying out one paragraph passes true and treats every mandatory break as a paragraph end. A caller measuring a single line passes false and takes the last opportunity that fits, which is a different question and needs the newline treated as a space.

The returned list is in logical order, not visual order, because the caller is walking the text and not the page.

[[Return to contents]](#Contents)

## break_opportunities_str
```v
fn break_opportunities_str(ctx &shape.Context, text string, mandatory_first bool) []BreakOpportunity
```

break_opportunities_str returns the break positions of text, the string form of break_opportunities.

[[Return to contents]](#Contents)

## byte_offset_of_rune
```v
fn byte_offset_of_rune(text string, idx int) int
```

byte_offset_of_rune answers the byte offset in text where rune idx starts.

The index counts runes the way `text.runes()` numbers them, which is also how clusters number them, so a hit test, a caret or a selection edge lands back on the source bytes through this call. Index `runes().len` — one past the last rune — answers `text.len`, which is where a selection ending at the text end stops. Any other out-of-range index answers -1 rather than a clamped offset, because a clamped answer would silently move a caret to a character the caller did not name.

The walk below matches the language's own decoder rune for rune: one rune per valid sequence, one U+FFFD per invalid byte with no consumption past it, and codepoints past U+10FFFF refused the way the language refuses them. `strings_test.v` holds the adversarial battery that pins the two together.

[[Return to contents]](#Contents)

## clamp_index
```v
fn clamp_index(i int, n int) int
```

clamp_index folds an index into [0, n): negatives count back from the end the way a caller indexing from it would, and anything past either end stops at the edge rather than addressing outside the table.

[[Return to contents]](#Contents)

## cluster_prefix
```v
fn cluster_prefix(line &Line, n int) []f64
```

cluster_prefix turns a shaped line's advances into running totals by input character.

cum[i] is the total advance of every glyph whose cluster is below i, so the width of a half-open range of characters is cum[to] - cum[from].

It exists to keep this linear. Asking width_of_range once per break opportunity instead walks every glyph of the paragraph once per opportunity, which is quadratic in the length of a text whose words are short, and short words are most of the text anyone measures.

Advances are gathered per input character rather than in visual order because the question is about a range of the caller's text, and a range of text is a range of clusters. A ligature puts its whole advance on its first character and a mark puts none anywhere, and both are right here: neither widens a line that is cut at its edge, which is what keeps the segments of a right-to-left paragraph summing to the same total as the paragraph.

[[Return to contents]](#Contents)

## effective_class
```v
fn effective_class(sa []ucd.CodeRange, cps []rune, i int,
	so_far []ucd.LineBreakClass, raw_classes []ucd.LineBreakClass) ucd.LineBreakClass
```

effective_class returns the class of a character, after the one change UAX#14 makes to the table before any rule reads it.

That change is LB4a: a mark that follows a character takes on the combining mark class, whatever the table says it is. So a letter and the accent on it are one unit, and a Persian letter and the non-joiner after it are one unit, and neither can be split by a break.

A zero width joiner is turned into a combining mark for the same reason and by a different rule, LB8a, because a joiner is an instruction about the letters around it rather than a mark of its own. A word joiner is left alone: it is already a class of its own, and it is the one that forbids a break on both sides of it, which is what makes it the character a caller reaches for when a word must not be split.

[[Return to contents]](#Contents)

## ellipsize_line
```v
fn ellipsize_line(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64, max_width f64, options &LayoutOptions, mode EllipsizeMode) Line
```

ellipsize_line lays one paragraph out on one line narrowed to max_width, cutting text out for an ellipsis glyph where the mode says.

end keeps the head, start keeps the tail, middle keeps both ends and cuts the middle out; none draws the whole line whatever its width. The kept ranges are maximal: the longest head (tail, ends) whose width beside the ellipsis still fits. When nothing of the text fits, the line is the ellipsis alone, which then overflows a width narrower than itself — the caller clips, because only it knows what clipping means.

The ellipsis is U+2026 HORIZONTAL ELLIPSIS, resolved from the font set the way wrap_paragraph_with_policy resolves its hyphen: the first font covering it, falling back to the flat pick. A set with no ellipsis glyph ellipsizes nothing and the full line comes back, the way a set with no hyphen glyph hyphenates nothing. Tabs are already expanded by layout_paragraph_with, so a tabbed line narrows against its stops; wrap modes do not apply, because there is only one line; vertical text is out of scope and comes back whole, the way hyphenation skips vertical columns.

[[Return to contents]](#Contents)

## ellipsize_line_str
```v
fn ellipsize_line_str(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, max_width f64, options &LayoutOptions, mode EllipsizeMode) Line
```

ellipsize_line_str ellipsizes text to max_width, the string form of ellipsize_line.

[[Return to contents]](#Contents)

## grapheme_breaks
```v
fn grapheme_breaks(ctx &shape.Context, cps []rune, opt GraphemeOpts) []bool
```

grapheme_breaks returns one decision per boundary: index i is the break before cps[i], and index cps.len is the break at the end of the text.

[[Return to contents]](#Contents)

## hyphen_patterns
```v
fn hyphen_patterns() []string
```

hyphen_patterns returns the generated US-English hyphenation patterns, one Liang row per line. It decodes ucd.hyphen_patterns_data the way the line breaker decodes its caller-owned tables: split on newlines, blanks and comment lines dropped, so the generator's exact trailing newline does not become a phantom empty pattern.

[[Return to contents]](#Contents)

## hyphenate
```v
fn hyphenate(word []rune, patterns []string) []int
```

hyphenate returns the hyphenation points of word: the indices at which a break may go, each naming the word index the next line would start at, in increasing order. A return of [2, 6] for "hyphenation" means hy-phen-ation.

word is matched lowercased, so "Hyphenation" and "hyphenation" agree; the returned indices are into the caller's word either way. patterns holds Liang rows in the form "hy3ph" (letters with interleaved levels, '.' for a word edge). Only ASCII letters, digits and '.' are read; a row with no letters is skipped, and a row longer than the padded word cannot match.

[[Return to contents]](#Contents)

## is_break_after_hyphen_break
```v
fn is_break_after_hyphen_break(props &ucd.Properties, cps []rune, classes []ucd.LineBreakClass,
	i int) bool
```

is_break_after_hyphen_break reports a break after a hyphen that ends an already-broken word, which is LB21b.

The case is a text that came in with a newline in the middle of a word, which is what happens when a line is copied out of a document and pasted back somewhere that does not know it was a line. Without this the text reads as two words with a space where the hyphen was.

[[Return to contents]](#Contents)

## is_line_end_space
```v
fn is_line_end_space(props &ucd.Properties, cp rune) bool
```

is_line_end_space reports whether a character ends a line without being content the caller measures.

A space is the ordinary case. A newline is here because a segment that ends at a mandatory break has it on its end, and a caller measuring a paragraph it is going to wrap again should not be charged for a character that draws nothing and that its own line breaker will discard. The classes are named rather than tested for two characters because a carriage return is a line end on its own account and U+0085 is one too, and a caller that had to remember which is which would eventually get it wrong.

[[Return to contents]](#Contents)

## is_mandatory_break
```v
fn is_mandatory_break(c ucd.LineBreakClass) bool
```

is_mandatory_break reports whether this class is one the text must break at.

[[Return to contents]](#Contents)

## is_mandatory_break_at
```v
fn is_mandatory_break_at(classes []ucd.LineBreakClass, pos int, n int, mandatory_first bool) bool
```

is_mandatory_break_at says whether the character before position pos is one the rules require a break after.

A mandatory break ends a run, so a caller walking the list in order stops there rather than continuing past a paragraph. Marking the opportunity is enough; the caller decides what a paragraph boundary means for it.

mandatory_first is passed rather than closed over because the same list is built both ways. A caller laying out one paragraph asks for mandatory breaks to be marked, and a caller measuring a single line asks for the newline to be treated as a space instead, which is a different question about the same positions.

[[Return to contents]](#Contents)

## is_markish
```v
fn is_markish(c ucd.LineBreakClass) bool
```

is_markish reports whether a class is one of the mark classes LB4a folds into a combining mark.

The list was six long and is now one. Every removal below is measured against the committee's file, and the shape that decided each one is the file's own.

.ak, .ap and .vi are the classes UAX#14's older table called aksara and virama. .ak went first: it is a base character — a Balinese letter — and the file says so with `× 2757 ÷ 1B05 ÷`, a break the engine refused. .ak and .ap and .vi were justified together on the reading that a prebase is a mark in the same sense a Devanagari prebase is, and the file disagrees in both directions: of the 1112 positions whose right-hand character is an AP or a VI, 497 ask for a break and 615 do not, so the class is not a mark on that side at all. Dropping .ap and .vi measured 3242 to 3127 — 132 cases fixed against 17 broken, so a net **115**. The 17 are all a base and a letter after a virama, `× 1B05 × 1B44 ÷` and `× 25CC × 1B44 × 1B2C ÷` among them, which LB28's sub-rules cover and this engine does not implement.

.h2 and .h3 are Hangul syllables, which are not marks: they are the letter itself, and U+AC00 is one of them. Folding them into a combining mark meant a syllable could not break before another syllable, so Korean text on an ID-based layout was one unbreakable run. Removing them measured 3041 to 2914, a net **127**, and the 13 cases it broke are LB26's own sub-rules — `× 1100 × AC00 ÷` is a leading jamo held on by LB26.01, and `× 0024 × AC00 ÷` a prefix numeral held on by LB27.02. Both are missing rules rather than wrong classes, so they are recorded as gaps rather than chased here.

.idcj, an ideographic closing bracket, measured **zero** in either direction: the committee never uses it as a right-hand class at a position the engine answers. It is not in the list because nothing measured was gained by keeping it, not because anything was measured by removing it.

What is left is the mark proper, which is the class UAX#14 LB4a is actually about: a Latin accent, an Arabic tashkil, a zero width non-joiner.

[[Return to contents]](#Contents)

## is_prohibited_end
```v
fn is_prohibited_end(c ucd.LineBreakClass) bool
```

is_prohibited_end reports whether a line may not end with this class, which is rules LB15 through LB19 and LB21.

EX is not in it: nothing refuses a break after `!` or `?`, and the committee breaks there at [31.01] — `× FE56 ÷ 2757 ÷` is an exclamation mark and a letter. A break before those marks is LB13's and lives in `is_prohibited_start`, and a mark or a space after them is LB9's and LB7's, which both answer first.

HY is not in it either: a hyphen establishes a break after itself everywhere but word-initially — `× 002D ÷ 1B05 ÷` is [31.01] — and the word-initial refusal is LB20a's pair, not a class list's. The numeric `HY × NU` half is LB25's and sits with the matrix. BB stays, because `× 00B4 × 2757 ÷` refuses 281 times at LB21 and the file breaks after an acute only before a contingency break, which the pair below answers. IS is not in it either: LB29 holds `IS × (AL|HL)` as its own pair and LB25 holds `IS × NU` the same way, so no break the file asks for needs the class list — `× 002C ÷ 1B05 ÷` is [31.01].

[[Return to contents]](#Contents)

## is_prohibited_start
```v
fn is_prohibited_start(c ucd.LineBreakClass) bool
```

is_prohibited_start reports whether a line may not begin with this class even when a space comes in front of it, which is LB7 for its zero width space, LB11 for a word joiner, and LB13.

The two halves of the old single list are split by LB18, and the split is measured rather than assumed. `ucd/LineBreakTest.txt` asks `× A × 0020 ÷ B ÷` for every class B, which is the whole question in one shape, and it answers it in two groups:

no break:  BK CR LF NL SP ZW WJ CL CP EX IS SY, and a final quotation mark break:     everything else — CM GL B2 BB HY BA NS PO PR QU_Pi IN NU OP and the rest

So only the first group belongs here. The second is `is_prohibited_start_after_space`, and a class that is in the wrong list fails in the direction the list says: a class held back here loses the break a space asks for, and one moved down there gains a break the spec refuses.

The inseparable class is spelled .insp here because .is is a V keyword, and it matters: a character that cannot be separated from its neighbour is the one case where a break on either side would put two marks on different lines.

[[Return to contents]](#Contents)

## is_prohibited_start_after_space
```v
fn is_prohibited_start_after_space(c ucd.LineBreakClass) bool
```

is_prohibited_start_after_space reports whether a line may not begin with this class once a space is allowed to break in front of it, which is LB17 for a break-before-and-after, LB19 for a quotation mark, LB21 for a break-before, a hyphen or a non-starter, and LB22 for an inseparable numeral infix.

This function also documents the two entries that were shape.removed from it, because the removal is the most instructive thing in the file. `.pr` and `.po` were here, on the reading that a numeric prefix or postfix is something a line may not begin with. It is, for *nine* left-hand classes — AL, HL, NU and CM by LB24.03 and LB25, and OP, BB, GL, QU and WJ by rules that already answer. It is not for the other thirty, and the file asks for a break before a prefix or postfix numeral in 244 places: `× 3000 ÷ 20A9 ÷` is an ideographic space and a won sign, tagged [31.01].

Removing the two entries measured **244 fixed against 216 newly broken**, and the 216 are the three rules below — LB24.03 with LB25.05 and LB25.06, LB23.13 and LB27.01 — which is the whole of why this reads as a mistake in a class list rather than as a missing rule. So the list was answering five questions at once with one entry, which is the shape of the mistake rather than the fact that it was a wrong class. A space in front of a prefix numeral is a break the file asks for and LB18 still gives it: `× 2757 × 0020 ÷ 20A9 ÷` is [18.0], because the space is answered before this list is ever reached.

LB12a's glue is here too, though not in this function: it is spelled out at its own site because its exclusion list is the point of it.

[[Return to contents]](#Contents)

## is_space_at
```v
fn is_space_at(props &ucd.Properties, cps []rune, i int) bool
```

is_space_at reports whether the input character at index i is one word spacing applies to.

The test is the pipeline's own line break class rather than a hard-coded rune, for the same reason pick_in uses the pipeline's script table: one answer to "which characters are spaces" is worth more than two that can drift. The cluster is an index into the caller's own text, not into the decomposed one, because layout mapped it back through the decomposition when it set it.

[[Return to contents]](#Contents)

## is_space_or_mark
```v
fn is_space_or_mark(c ucd.LineBreakClass) bool
```

is_space_or_mark reports whether this class is one a quotation mark's hold reaches across.

The mark is spelled `.cm` rather than asked of `is_markish`, because `effective_class` has already folded every markish class into `.cm` by LB4a: what a caller reads here is the resolved run, not the table's own spelling of it.

[[Return to contents]](#Contents)

## kern_pairs
```v
fn kern_pairs(mut glyphs []shape.Glyph, em_px f64, script string, lang string, rtl bool)
```

The kern folds into the advance of the visually first glyph of the pair — the first logical glyph going left to right, the second going right to left — which is where HarfBuzz reports it: AV tightens A's advance, and e-f in an RTL run tightens f's.

The legacy `kern` table is not read here: this keeps the default (GPOS-only) answer for every caller written before KernOptions.

[[Return to contents]](#Contents)

## larger
```v
fn larger(a f64, b f64) f64
```

larger is the larger of two pixel measurements.

[[Return to contents]](#Contents)

## layout_paragraph
```v
fn layout_paragraph(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64) Line
```

layout_paragraph runs normalization, the bidirectional algorithm and Arabic joining over cps, maps the result to glyphs through fs, and positions the glyphs on one line at em_px.

base_dir drives rules P2 and P3 of the bidirectional algorithm: .auto takes the direction from the first strong character, which is what a caller usually wants for a line of unknown language.

No discretionary features are applied. Use layout_paragraph_with to ask for any.

[[Return to contents]](#Contents)

## layout_paragraph_profiled
```v
fn layout_paragraph_profiled(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, options &LayoutOptions, mut prof Profiler) Line
```

layout_paragraph_profiled is layout_paragraph_with with the caller's profiler enabled: the returned line is identical, and prof carries the per-stage costs (see profiler.v for the stage map). A disabled profiler stays silent; this entry point is the opt-in.

[[Return to contents]](#Contents)

## layout_paragraph_profiled_str
```v
fn layout_paragraph_profiled_str(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, options &LayoutOptions, mut prof Profiler) Line
```

layout_paragraph_profiled_str lays out text, the string form of layout_paragraph_profiled.

[[Return to contents]](#Contents)

## layout_paragraph_str
```v
fn layout_paragraph_str(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64) Line
```

layout_paragraph_str lays out text, the string form of layout_paragraph. No discretionary features are applied. Use layout_paragraph_str_with to ask for any.

[[Return to contents]](#Contents)

## layout_paragraph_str_with
```v
fn layout_paragraph_str_with(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, options &LayoutOptions) Line
```

layout_paragraph_str_with lays out text, the string form of layout_paragraph_with.

[[Return to contents]](#Contents)

## layout_paragraph_with
```v
fn layout_paragraph_with(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, options &LayoutOptions) Line
```

layout_paragraph_with is layout_paragraph with the caller's options applied.

[[Return to contents]](#Contents)

## line_ink_box
```v
fn line_ink_box(line &Line) (f64, f64, f64, f64)
```

line_ink_box answers the ink extent a caller measures: width from the line advance, height from ascent+descent. It is the generic form of line_bounds/vert_metrics without any backend state.

[[Return to contents]](#Contents)

## log_attrs
```v
fn log_attrs(ctx &shape.Context, cps []rune) []LogAttr
```

log_attrs answers one LogAttr per boundary of cps: indexes 0..cps.len, where entry i describes the boundary before cps[i].

[[Return to contents]](#Contents)

## mark_indices_by_cluster
```v
fn mark_indices_by_cluster(glyphs []shape.Glyph) []int
```

mark_indices_by_cluster lists the line's marks, from the first cluster onwards, which is the order a stack is built in.

The order is by ascending input position, not by position on the line, because a right to left line is drawn in the opposite order to the one it was written in and stacking order is a property of the writing. A mark on another mark is measured from where the mark under it ended up, so the mark underneath has to be placed first: the under-mark was written before the over-mark, so ascending input order places it first. Two marks of one character keep their line order between themselves, which is the one case where there is no writing order to go by.

The sort is written out rather than handed to a comparison closure because a closure cannot reach the glyphs it would be comparing, and this is the only place in the module that needs an order defined against them.

[[Return to contents]](#Contents)

## mark_script
```v
fn mark_script(props &ucd.Properties, f &shape.Font, base shape.Glyph, cps []rune) string
```

mark_script resolves the script whose mark rules place this mark: the script of the letter it belongs to, read off the base glyph. A combining mark on its own is inherited script and answers nothing; the base letter's codepoint is what the font wrote its anchors against.

A base with no script of its own — Common, Inherited or Unknown, the dotted circle a dakuten sits on — resolves to the neighbouring strong script instead of falling back to arab: the mark sits among that script's letters, and the font wrote the anchors it needs under that script. The neighbours are read in logical order, preceding first, because a mark follows its base. With no strong character on either side the answer keeps arab, which is what every mark used before scripts were asked, so nothing that placed before moves.

[[Return to contents]](#Contents)

## measure_line
```v
fn measure_line(mut line Line, em_px f64, options &LayoutOptions)
```

measure_line fills in the line's width and vertical extent.

A line can be drawn from more than one font, and the fonts need not agree on how tall they are, so the extent is the largest of the contributors rather than the first one's. A mark that has been moved up onto its letter can reach above the font's own ascent, which is what makes a fatha stick out of the line box, so the marks are measured too.

The line height is resolved here rather than left to the caller because it depends on which fonts contributed, and only this loop knows that. The caller's value wins outright when there is one; the natural value is the largest over the contributors, so a paragraph that fell back mid-line is spaced for the tallest face in it rather than the first. A `mut` value receiver, not `mut line &Line`. V 0.5.2 computes the argument for a pointer parameter as `&&Line` at a call site written `measure_line(mut line, ...)`, and refuses the pair outright: "cannot use `harfara.Line` as `&&harfara.Line`". A value receiver is what the rest of this file already uses (`fn (mut lx Lexer) next`) and it does propagate the mutation to the caller's `mut` local.

[[Return to contents]](#Contents)

## measure_paragraph
```v
fn measure_paragraph(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64) TextMetrics
```

measure_paragraph reports what a caller needs to know about cps before it draws any of it.

It is a separate function rather than a field on Line because the common caller of it never wants a Line: a caller measuring a paragraph to choose a width, or to collapse text to its narrowest form, has no use for 400 positioned glyphs and would have to throw them away.

No discretionary features are applied. Use measure_paragraph_with to ask for any.

[[Return to contents]](#Contents)

## measure_paragraph_str
```v
fn measure_paragraph_str(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64) TextMetrics
```

measure_paragraph_str measures text, the string form of measure_paragraph. No discretionary features are applied. Use measure_paragraph_str_with to measure with the same options the line is drawn with.

[[Return to contents]](#Contents)

## measure_paragraph_str_with
```v
fn measure_paragraph_str_with(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, options &LayoutOptions) TextMetrics
```

measure_paragraph_str_with measures text, the string form of measure_paragraph_with.

[[Return to contents]](#Contents)

## measure_paragraph_with
```v
fn measure_paragraph_with(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64,
	options &LayoutOptions) TextMetrics
```

measure_paragraph_with is measure_paragraph with the caller's options applied.

The point of the _with form is that both widths have to agree with what layout_paragraph_with would produce for the same text and the same options. A measurement taken without the features, or taken with a different line height, is a measurement of a different line, and a caller that sizes a box from it has sized the box for something it will not draw.

[[Return to contents]](#Contents)

## measure_vertical_line
```v
fn measure_vertical_line(mut line Line, em_px f64, options &LayoutOptions)
```

measure_vertical_line fills in a vertical line's column geometry: width is the stacking step, height the column's length.

The width is the largest horizontal advance among the contributing glyphs, the way the horizontal line height is the largest natural one among its contributors: a column that fell back mid-line is spaced for the widest face in it rather than the first. The height is the furthest the pen reached, the same definition the horizontal width uses. Ascent and descent stay zero: the column's vertical extent is its height, and the horizontal ink metrics measure the wrong axis.

[[Return to contents]](#Contents)

## neighbour_script
```v
fn neighbour_script(props &ucd.Properties, cps []rune, at int) string
```

neighbour_script is the strong script around an input position: the nearest character in logical order whose script is its own, preceding first, then following. A position with no strong neighbour keeps arab, the historical default, rather than inventing one.

[[Return to contents]](#Contents)

## place_glyphs
```v
fn place_glyphs(placed []shape.Glyph, bidi shape.BidiResult, origin []int) []shape.Glyph
```

place_glyphs positions the glyphs on the line in visual order.

Rule L2 of the bidirectional algorithm gave a permutation of the input characters, not of the glyphs, and the two are not the same list: a lam-alef is one glyph standing for two characters, and a mark is a glyph for a character that a letter does not cover. So the permutation is walked and each character is asked for its glyph, which draws out exactly one glyph per character that has one and passes over the ones a glyph already drawn stands for.

[[Return to contents]](#Contents)

## place_glyphs_vertical
```v
fn place_glyphs_vertical(placed []shape.Glyph, bidi shape.BidiResult, origin []int, em_px f64) []shape.Glyph
```

place_glyphs_vertical positions the glyphs down one column in visual order.

It mirrors place_glyphs with the axes swapped: y accumulates the vertical advances from 0 and every glyph's advance box is centered in the column rather than sharing a left edge, because a half-width letter in a full-width column draws mid-column — HarfBuzz reports half the horizontal advance less of an x offset for it than for its full-width neighbours. The walk, the cluster mapping and the drawn-twice guard are the same, because a vertical line reorders the same way a horizontal one does — direction still runs along the line, and the line now runs down.

[[Return to contents]](#Contents)

## position_marks
```v
fn position_marks(mut line Line, em_px f64, ctx &shape.Context, vertical bool, cps []rune, lang string)
```

draw_order returns the glyphs in the order they should be painted: letters first, marks last.

position_marks moves each mark onto the letter it belongs to, using the font's own anchors.

A mark has no advance, so before this it sits wherever the pen happened to be when it came round, which for a letter is at the baseline and at the letter's left edge. The font says where it should really be: the mark has an anchor, the base has one per mark class, and the mark goes wherever the two agree.

The base is found by walking backwards in logical order, not visual order, because that is the order the mark was written in. In a right-to-left line the two are opposites, so looking backwards in visual order would attach the mark to the letter after it rather than the one it follows. A mark with no letter before it in its run, which happens at the start of a word carrying a stray vowel, is left at the pen position.

The anchors are the font's own in both modes: a vertical base is the vert variant the substitution pass already chose, and anchors are written per glyph, so the same tables answer. What changes is the frame: in a horizontal line every base sits at the baseline and the mark's absolute offset lands on it, while in a vertical line the base hangs below the pen by the vertical origin and the mark has to hang with it — measured from the base rather than from zero. A vertical line with no marks is unaffected either way. A `mut` value receiver for the reason given on measure_line: `mut line &Line` as a parameter is a pair V 0.5.2 will not accept at a `position_marks(mut line, ...)` call.

[[Return to contents]](#Contents)

## run_origin
```v
fn run_origin(classes []ucd.LineBreakClass, i int) int
```

run_origin returns the index of the character a run of spaces and marks ending at i hangs from, or -1 when the run reaches the start of the text.

LB15a needs this rather than the character in front of the space, because an opening quotation mark holds a run and not one space: `QU_Pi × SP × CM × SP × R` is one thing, and `QU_Pi × SP × SP × R` is one thing, and both are answered by the character the run grew out of. A run ends at the first character that is neither a space nor a mark, so it stops at a quotation mark itself, at a zero width space and at real text.

[[Return to contents]](#Contents)

## segment_width
```v
fn segment_width(props &ucd.Properties, cps []rune, cum []f64, from int, to int) f64
```

segment_width is the width of the characters in [from, to) with the trailing spaces left out.

The spaces are left out because a break falls after a space. The space is therefore the last thing on the line being measured rather than the first thing on the next one, and counting it would make every unbreakable unit one space wider than the characters in it.

A segment that is entirely spaces has no width at all, which is right rather than an edge case: a run of spaces is not an unbreakable unit a caller has to be able to fit on a line, and giving it the width of one space would make a paragraph of spaces report a non-zero minimum.

[[Return to contents]](#Contents)

## sentence_breaks
```v
fn sentence_breaks(cps []rune, t SentenceTables, opt SentenceOpts) []bool
```

sentence_breaks returns one decision per boundary, the way word_breaks does.

[[Return to contents]](#Contents)

## sentence_tables
```v
fn sentence_tables() SentenceTables
```

sentence_tables decodes the generated table once per run.

[[Return to contents]](#Contents)

## shaped_mark_offset
```v
fn shaped_mark_offset(f &shape.Font, mark_gid u16, base shape.Glyph, script string, lang string, lookups []u16) ?font.Offset2
```

shaped_mark_offset finds a mark's anchor offset, resolving across the joining-route boundary the engine deliberately straddles: it draws presentation forms by cmap lookup, but anchors are written against base letters and GSUB joining outputs, never against presentation forms.

The cascade is presentation glyph, then GSUB glyph of the same shape, then base letter. The middle step is the one that matters: the base letter's anchor is the isolated shape's number, but the drawn glyph may be initial, medial or final, whose anchors differ by hundreds of units — kasra on beh is 276 on the base but -133 on the initial form in Amiri lookup 50, and HarfBuzz reads the -133. Asking the font's joining tables for the glyph of the base's own shape recovers the number HarfBuzz reads. base_gid is only ever set on the Arabic presentation-form path, so 'arab' is that path's own script rather than a guess; a font with no such rule answers the base glyph and the last step behaves as before.

[[Return to contents]](#Contents)

## single_positions
```v
fn single_positions(mut glyphs []shape.Glyph, em_px f64, script string, lang string, features []string,
	vertical bool)
```

single_positions folds one glyph's single positioning into its advance and placement, after every substitution has run so the glyphs are the ones the font's rules are written against.

An advance adjustment moves the pen and everything after it, so it folds into the advance the placing pass accumulates from, the way kern_pairs folds pair kerns. A placement moves only its own glyph, so it rides in x and y, which the placing pass accumulates from rather than overwrites: every glyph enters the placing pass with x and y holding only what this pass put there, and place_glyphs adds the pen rather than assigning it.

Only non-marks are considered. Marks are placed by position_marks from the font's anchors, and a shift from here would move an anchored mark twice; an unanchored mark keeps today's answer rather than a new one. No rule at all leaves the glyph alone, which is the common case: most fonts carry no single positioning under the features a line applies.

[[Return to contents]](#Contents)

## slice_for_column
```v
fn slice_for_column(full &Line, from int, to int) Line
```

slice_for_column takes the glyphs of a vertical line that belong to a range of input characters.

It is slice_for_range with the axes swapped: y is made relative to the column's own top edge, because a column is drawn from its own top and not from the top of the paragraph it was cut out of. The width stays the whole paragraph's — every column stacks by the same step — and the height is how far the pen travels in the slice, the column's own length. A mark shares the position of the base it sits on, so it moves with it and needs nothing of its own.

[[Return to contents]](#Contents)

## slice_for_range
```v
fn slice_for_range(full &Line, from int, to int) Line
```

slice_for_range takes the glyphs of a shaped line that belong to a range of input characters.

The range is in input indices and the glyphs are in visual order, so this cannot stop when it reaches the index: for a right-to-left paragraph the first glyph on the line is the last character of it. The glyphs are gathered by cluster and then put back in the visual order the line already had, which is what keeps the result drawable without a second layout.

The x of each glyph is then made relative to the line's own left edge, because a line is drawn from its own left and not from the left of the paragraph it was cut out of. A mark shares the x of the base it sits on, so it moves with it and needs nothing of its own.

[[Return to contents]](#Contents)

## substitute_in_fonts
```v
fn substitute_in_fonts(glyphs []shape.Glyph, em_px f64, script string, lang string, features []string,
	vertical bool, rtl bool) []shape.Glyph
```

substitute_in_fonts hands each stretch of the run that came from one font to that font.

A substitution cannot straddle two fonts, because a glyph index in one font means nothing in another. A line that fell back mid-word therefore has its rules stop at the seam, and the two letters a ligature would have fused are drawn apart. That is the honest answer for a line whose characters came from different fonts: there is no single glyph to draw them as, and a mark composition that needs the letter before it is out of reach for the same reason.

[[Return to contents]](#Contents)

## vkern_pairs
```v
fn vkern_pairs(mut glyphs []shape.Glyph, em_px f64, script string, lang string, rtl bool)
```

vkern_pairs folds the font's vertical pair adjustments into advances, after the vertical swap has run so the advances it folds into are the downward steps. Substitution comes first for the same reason as in kern_pairs: the pairs are the glyphs the font's rules are written against, which in a vertical line means the vert variants, and asking before vert would pair the wrong glyphs — リィ kerns by -123 as drawn, not by the -82 its horizontal glyphs would kern by.

It mirrors kern_pairs with the axes agreed: a vkrn record carries a y advance, which is a step along the downward pen in the same units the vertical advances are read in, so it adds to the advance directly rather than being flipped the way a y offset is. Only plain adjacency is considered — same font on both sides, no marks in the pair — and the kern folds into the advance of the visually first glyph of the pair, the first logical glyph going down the column and the second in the rare right-to-left vertical run.

[[Return to contents]](#Contents)

## width_of_range
```v
fn width_of_range(full &Line, from int, to int) f64
```

width_of_range measures the glyphs of a shaped line that belong to a range of input characters.

Measuring a slice rather than laying out the slice is what makes wrapping affordable: the glyphs already have their advances, so adding them up costs nothing and shaping them again would cost the whole pipeline. The width a line needs is the sum of the advances of the glyphs on it, which is what line.width already is for a whole line.

[[Return to contents]](#Contents)

## word_breaks
```v
fn word_breaks(cps []rune, t WordTables, opt WordOpts) []bool
```

word_breaks returns one decision per boundary: index i is the break before character i, and index cps.len is the break at the end of the text.

[[Return to contents]](#Contents)

## word_tables
```v
fn word_tables() WordTables
```

word_tables decodes the generated tables once per run.

[[Return to contents]](#Contents)

## wrap_paragraph
```v
fn wrap_paragraph(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64,
	max_width f64) []WrappedLine
```

wrap_paragraph lays text out into as many lines as it takes to fit max_width, and returns them with the input range each covers.

This is separate from layout_paragraph rather than an option on it, for one reason: a line has to be measured before it can be broken. Laying out the whole paragraph once and splitting the glyphs at the chosen points works, and it costs one layout of the whole paragraph rather than one per line, which is what makes it affordable to try a narrower width without paying for a full shaping pass again.

The rules are the ones a caller would otherwise write and get subtly wrong.

Leading spaces go. A space at the start of a line is what a space before a break looks like once it has been put on the next one, and it pushes every letter on the line away from the margin. Trailing spaces stay. They are not drawn, but a caller measuring where a caret sits needs them counted, and dropping them would move the caret.

A word longer than the width is not split. It goes on a line of its own and overflows, because a caller whose word has been broken across two lines cannot map a click on either half back to the text, which is a worse failure than a line that is too wide.

A text with no break opportunity in it returns one line, however narrow the width. Squeezing it anyway would mean breaking inside a word.

No discretionary features are applied. Use wrap_paragraph_with to ask for any.

[[Return to contents]](#Contents)

## wrap_paragraph_str
```v
fn wrap_paragraph_str(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, max_width f64) []WrappedLine
```

wrap_paragraph_str wraps text to max_width, the string form of wrap_paragraph.

[[Return to contents]](#Contents)

## wrap_paragraph_str_with
```v
fn wrap_paragraph_str_with(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, max_width f64, options &LayoutOptions) []WrappedLine
```

wrap_paragraph_str_with wraps text to max_width, the string form of wrap_paragraph_with.

[[Return to contents]](#Contents)

## wrap_paragraph_str_with_policy
```v
fn wrap_paragraph_str_with_policy(ctx &shape.Context, text string, base_dir shape.Direction, fs &shape.FontSet,
	em_px f64, max_width f64, options &LayoutOptions, policy BreakPolicy) []WrappedLine
```

wrap_paragraph_str_with_policy wraps text to max_width under policy, the string form of wrap_paragraph_with_policy.

[[Return to contents]](#Contents)

## wrap_paragraph_with
```v
fn wrap_paragraph_with(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64,
	max_width f64, options &LayoutOptions) []WrappedLine
```

wrap_paragraph_with is wrap_paragraph with the caller's options applied.

This exists rather than an extra argument on wrap_paragraph because a caller that cannot pass features cannot pass anything, and the paragraph was then shaped without the features the caller asked for while the same text laid out with layout_paragraph_with was shaped with them. The two disagreed about the width of the same text, which is the one thing a text engine must never do.

In vertical mode the same loop cuts columns instead of lines: max_width binds the column height, each returned line is one column with y rebased to its own top, and the columns come out in text order, which is the order a caller stacks them right to left.

[[Return to contents]](#Contents)

## wrap_paragraph_with_policy
```v
fn wrap_paragraph_with_policy(ctx &shape.Context, cps []rune, base_dir shape.Direction, fs &shape.FontSet, em_px f64, max_width f64, options &LayoutOptions, policy BreakPolicy) []WrappedLine
```

wrap_paragraph_with_policy lays text out like wrap_paragraph_with but takes its breaks from a BreakPolicy: UAX #14 under Uax14Breaks (identical answers to wrap_paragraph_with), UAX #14 plus hyphenation points under HyphenBreaks.

A line broken at a hyphen point carries a hyphen glyph the text does not contain, drawn from the first font covering '-'. A set with no hyphen glyph hyphenates nothing: the hyphen points are stripped and the answers are the UAX ones. Vertical text hyphenates nothing either — hyphenation is horizontal — and the points are skipped there the same way.

[[Return to contents]](#Contents)

## Align.from
```v
fn Align.from[W](input W) !Align
```

from returns the `Align` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## BreakKind.from
```v
fn BreakKind.from[W](input W) !BreakKind
```

from returns the `BreakKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## EllipsizeMode.from
```v
fn EllipsizeMode.from[W](input W) !EllipsizeMode
```

from returns the `EllipsizeMode` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## QuadOrigin.from
```v
fn QuadOrigin.from[W](input W) !QuadOrigin
```

from returns the `QuadOrigin` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## Stage.from
```v
fn Stage.from[W](input W) !Stage
```

from returns the `Stage` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## WrapMode.from
```v
fn WrapMode.from[W](input W) !WrapMode
```

from returns the `WrapMode` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## BreakPolicy
```v
interface BreakPolicy {
	opportunities(ctx &shape.Context, cps []rune, mandatory_first bool) []BreakOpportunity
}
```

BreakPolicy is where line breaks come from: the seam GOAL.md names, with UAX #14 the default and dictionaries (hyphenation today) behind the same call. A policy answers positions, never glyphs: shaping stays exactly where it is, and wrap measures the same shaped line whatever policy cut it.

[[Return to contents]](#Contents)

## Align
```v
enum Align {
	left    = 0
	center  = 1
	right   = 2
	justify = 3
}
```

Align is where a line sits in the width it was given, in visual coordinates: left puts the line's left edge at the margin whatever the direction, right puts its right edge there, center splits the spare, and justify stretches the line to fill the width. Pango's LEFT/CENTER/RIGHT/FILL spell the same four in the same visual way, so a caller moving between the two keeps its numbers. The default left is what every line laid out before this control existed: the pen starts at zero and nothing shifts.

[[Return to contents]](#Contents)

## BreakKind
```v
enum BreakKind {
	no        // the text forbids a break here
	allowed   // a break may go here
	mandatory // the text requires one
}
```

BreakKind is the three answers a pair of characters can have, which are the three answers the specification's rules can give.

A distinction that looks like bookkeeping and is not: a break that is allowed and a break that is required are different kinds, because a caller may skip the first and may not skip the second. Collapsing them means either losing a newline or wrapping text in the middle of a paragraph.

[[Return to contents]](#Contents)

## EllipsizeMode
```v
enum EllipsizeMode {
	none   = 0
	start  = 1
	middle = 2
	end    = 3
}
```

EllipsizeMode is which end of a single line gives way to the ellipsis. none draws the whole line whatever its width; end keeps the head, start keeps the tail, middle keeps both ends and cuts the middle out.

[[Return to contents]](#Contents)

## QuadOrigin
```v
enum QuadOrigin {
	top_left
	bottom_left
}
```

[[Return to contents]](#Contents)

## Stage
```v
enum Stage {
	segment
	reorder
	gsub
	gpos
	place
}
```

F1 is the opt-in per-stage shaping profiler: five counters beside the pipeline, silent unless the caller asks. layout_paragraph_with runs the same code with a disabled profiler and answers exactly what it always did; layout_paragraph_profiled enables the caller's profiler and records every stage. Adding a script never touches this file: the stages are the pipeline's, not any script's.

The stage map, fixed where the calls sit in layout_paragraph_inner:
- segment: normalization, bidi resolution and run shaping (joining
forms through glyph lookup) — everything that turns text into shaped runs.
- reorder: indic_visual — the split-vowel growth plus the repha,
matra and script-tail moves, per bidi sequence.
- gsub: substitute_glyphs per font — the fusion pass.
- gpos: pair kern, singles and mark positioning — the placement pass.
- place: spacing, glyph placing, tabs, measuring and alignment —
the line-assembly pass.

Ticks are monotonic nanoseconds from time.sys_mono_now; counts and units are deterministic (spans entered, glyphs or runs seen), so tests pin the shape of a profile without depending on the clock.

[[Return to contents]](#Contents)

## WrapMode
```v
enum WrapMode {
	word      = 0
	char      = 1
	word_char = 2
}
```

WrapMode is where a wrapped line may end.

word breaks only at the policy's opportunities: UAX #14 boundaries, plus hyphenation points under HyphenBreaks. It is the default and what every wrap before this control did — a word longer than the width overflows whole rather than splitting, because a click on half a word maps nowhere.

char breaks between any two characters. A combining mark still rides its base (no break before one) and a CR|LF pair still holds, because splitting either would draw half a character; everything else parts, including inside words. Hyphenation points are dropped in this mode: a char split draws no hyphen, and a hyphen point that coincides with a char break would otherwise draw ink the mode never asked for.

word_char breaks at word boundaries like word, and splits overlong words between characters like char. The split draws no hyphen: hyphenation lives in word mode only, and a word_char fallback that hyphenated some splits and not others would report two different lineages for one word.

[[Return to contents]](#Contents)

## BreakOpportunity
```v
struct BreakOpportunity {
pub:
	// start is the input index the next line would begin at.
	start int
	// is_mandatory says the text requires a break here, which is a paragraph end
	// or a newline. A mandatory break is not a choice, so a caller may not skip it
	// the way it skips the others.
	is_mandatory bool
	// hyphen says the break falls inside a word and drawing it needs a hyphen
	// glyph appended: the text carries no character there. Only a hyphenation
	// policy sets it; the UAX #14 pass never does.
	hyphen bool
}
```

A BreakOpportunity is a position in the input where a line may end.

There is one position and one flag, and both are in the caller's own text rather than in a shaped line. That is a deliberate change: this struct used to carry a second field, `at`, documented as "the index in a shaped line's glyphs that the break falls before" and as being in visual order. It was assigned the input index at all three places it was built, so it always equalled `start`, and a caller reading it as the documentation said would have split a right-to-left line at the wrong place. It could not have been a glyph index: break_opportunities is handed text, not glyphs, so there was no line to take an index of.

The capability it claimed is real and does not need the field. A glyph's `cluster` is the index of the input character it came from, so the glyphs belonging to the line starting at `start` are the ones with `g.cluster >= start`, and a caller that already has the shaped line filters on that rather than shaping the text again:

for g in line.glyphs { if g.cluster >= op.start { draw(g) } }

That is also the rule this module's own slicing uses, which is why width_of_range and slice_for_range agree with it in both directions.

The struct is public because `break_opportunities` is, and a public function returning a private struct leaves its caller able to count the results and nothing else. Every field is read-only: these are the positions the line breaker found, and a caller that moved one would be laying out somewhere the rules do not say there is anywhere to lay out.

[[Return to contents]](#Contents)

## GlyphQuad
```v
struct GlyphQuad {
pub:
	// cluster is the input character index shape.Glyph carries.
	cluster int
	// advance quad in pixels: x0 left, x1 pen-after, y0/y1 baseline box.
	x0 f64
	y0 f64
	x1 f64
	y1 f64
	// uv answers normalized atlas coords for an atlas of the given size.
	s0      f64
	t0      f64
	s1      f64
	t1      f64
	is_mark bool
}
```

GlyphQuad is one drawable glyph as a textured quad: its advance box and its cluster, with uv filled in for one atlas size and origin. The line owns positions; the caller owns the texture and the draw call.

[[Return to contents]](#Contents)

## GraphemeOpts
```v
struct GraphemeOpts {
pub:
	// skip_gb9 neuters GB9's Extend/ZWJ hold: combining marks part from
	// their base, and ZWJ sequences split.
	skip_gb9 bool
}
```

GraphemeOpts are the break-fix knobs. Both default to false; setting one neuters the named rule and must move the conformance score, which is what proves the passing score actually depends on it.

[[Return to contents]](#Contents)

## Hit
```v
struct Hit {
pub:
	// index is the input rune index the caret belongs to.
	index int
	// trailing says the caret goes after index rather than before it.
	trailing bool
	// x and y are the caret point in line coordinates.
	x f64
	y f64
}
```

Hit is where a point in line coordinates lands.

index and trailing name the logical caret the way Pango does: the caret goes before character index when trailing is false, after it when true. x and y are where to draw it: (x, 0) on a horizontal line, (0, y) down a vertical column.

[[Return to contents]](#Contents)

## HyphenBreaks
```v
struct HyphenBreaks {
	// patterns holds Liang rows; empty takes the generated US-English table.
	patterns []string
}
```

HyphenBreaks is UAX #14 plus hyphenation points inside words, by Liang's algorithm over the patterns it carries. US English rides along by default; a caller with another language's table passes that instead and the algorithm is unchanged.

Only ASCII-letter runs are hyphenated: the patterns are ASCII, and a hyphenation point in another script would be a guess rather than a rule. A run shorter than the edge minima hyphenates to nothing by itself, so no minimum length is configured here.

[[Return to contents]](#Contents)

## opportunities
```v
fn (p HyphenBreaks) opportunities(ctx &shape.Context, cps []rune, mandatory_first bool) []BreakOpportunity
```

opportunities answers the break positions with hyphenation points merged in: UAX #14 first, then Liang points inside words (empty patterns take the generated US-English table). A hyphen break carries no hyphen glyph; the caller appends one when it draws the split.

[[Return to contents]](#Contents)

## KernOptions
```v
struct KernOptions {
pub mut:
	use_legacy_kern bool
}
```

KernOptions are the caller's choices about legacy `kern` handling.

use_legacy_kern applies the font's legacy `kern` table (format 0 ordered pairs, Microsoft variant) to pairs no GPOS rule covers, and to every pair of a font with no GPOS at all. False (the default) ignores the table entirely, even when it is the font's only kerning. A font that kerns a pair through GPOS is never double-kerned: GPOS speaks first and the legacy value fills the gaps it leaves.

[[Return to contents]](#Contents)

## LayoutOptions
```v
struct LayoutOptions {
pub mut:
	// features are the discretionary OpenType features to apply after the required ones, which
	// the engine always applies. calt, liga and clig are already on — the code ligatures and
	// the Persian pairs — so a `-tag` entry turns one of those back off (`-calt` draws `=>`
	// as two plain glyphs) and `+tag` is the same as naming the tag.
	features []string
	// script overrides the detected script every run resolves its features under.
	// Empty detects per run — the first strong script, arab when none — which is
	// what every line shaped before this control existed. Naming one forces all
	// runs under it, spelt the way the font spells it ('arab', 'latn').
	script string
	// language overrides the language system every run resolves its features
	// under. Empty is the script's default language system, which is what every
	// line shaped before this control existed. Naming one asks the tagged
	// language system instead ('URD', 'FAR'), falling back to the default when
	// the font does not tag it. It is the OpenType tag the font spells, not a
	// BCP 47 code: 'urd' is not 'URD'.
	language string
	// line_height is the baseline-to-baseline distance in pixels. Zero takes the font's own, which
	// is the largest natural line height among the fonts that contributed a glyph.
	//
	// A value smaller than the glyphs are tall does not shrink them. It reports the smaller box and
	// the caller decides what to clip, which is the same answer every layout engine gives and the
	// only one that can be right without knowing what the caller will draw.
	line_height f64
	// letter_spacing is added to the advance of every letter, in pixels. It can be negative, which
	// is how a caller tightens a line.
	//
	// A combining mark is not a letter and gets nothing: it shares its base's position and has no
	// advance of its own, so spacing one as well would apply the same letter spacing twice to one
	// character.
	letter_spacing f64
	// word_spacing is added to the advance of every space, in pixels, on top of letter_spacing.
	//
	// Only the line break class UAX #14 calls a space counts, which is U+0020 and the space
	// separators, not a tab or a newline. A newline ends the paragraph and a tab is rare enough in
	// running text that treating it as a word separator would be a surprise.
	word_spacing f64
	// vertical selects vertical writing: the engine collects the font's vert
	// variants for the run and places the line downward as one column. Each
	// glyph's advance box goes at x 0 with y accumulating by vertical
	// advances, so Line.width is the column width, Line.height its length, and
	// Line.line_height the step the next column stacks left by. What this is
	// not: glyphs are placed by advance box, not centered on the vertical
	// origin the way HarfBuzz offsets them, and marks keep their horizontal
	// anchors — centering and vertical mark positioning are the next slices.
	// wrap_paragraph_with cuts the column into columns of a given height the
	// way it cuts a line into lines of a given width.
	vertical bool
	// align is where the line sits in the target width: the caller's
	// align_width for a single line, the wrap width for every line
	// wrap_paragraph_with cuts. left is the default and what every line laid
	// out before this control existed. center and right shift the line;
	// justify stretches it. In wrap the last line of a paragraph stays flush,
	// the way Pango leaves it; a single line answers its explicit width, so a
	// caller wanting one justified line sets align_width on it.
	align Align
	// align_width is the target width align resolves against for a single
	// line. Zero takes the line's own width, which makes every mode a no-op.
	// Wrapped lines resolve against the wrap width instead and ignore this.
	align_width f64
	// wrap_mode is where a wrapped line may end: word breaks only at the
	// policy's opportunities (the default, and what every wrap before this
	// control did), char between any two characters, word_char at word
	// breaks with overlong words split between characters. Single lines
	// ignore it: nothing wraps them.
	wrap_mode WrapMode
	// tab_stops are the visual x positions a tab advances to, in pixels.
	// A tab takes the pen to the first stop past it; past the
	// last stop the last interval repeats, and with fewer than two stops the
	// tab keeps its font advance. Empty (the default) disables the whole
	// mechanism: every tab keeps its font advance exactly as before. Only
	// horizontal lines expand tabs; vertical columns ignore this.
	tab_stops []f64
	// legacy_kern reads the legacy `kern` table for pairs GPOS leaves
	// alone. Disabled by default, which kerns from GPOS alone exactly as
	// every line laid out before this control: old fonts that carry only
	// a `kern` table draw unkerned unless the caller asks.
	legacy_kern KernOptions
}
```

[[Return to contents]](#Contents)

## Line
```v
struct Line {
pub mut:
	// glyphs are the drawable glyphs in visual order: left to right in
	// horizontal mode, top to bottom in vertical mode. A combining mark
	// shares the position of the letter it sits on, so a mark and its base are both present and
	// both at the same place.
	glyphs []shape.Glyph
	// width is the total advance of the line in pixels, marks included, which for a mark is
	// nothing. In vertical mode it is the column's width instead: the largest
	// horizontal advance among the glyphs, which is the full em for full-width
	// CJK and what the next column steps left by.
	width f64
	// height is the column's length in pixels: the pen's final y, the sum of the
	// vertical advances. Zero in horizontal mode, where width plays this role.
	height f64
	// ascent and descent are the vertical extent of the line in pixels, taken from the
	// tallest font that contributed a glyph, with any mark that reaches above or below it.
	ascent  f64
	descent f64
	// paragraph_level is the resolved direction as a level: even is left to right, odd is
	// right to left.
	paragraph_level u8
	// line_height is the resolved baseline-to-baseline distance in pixels: the caller's
	// LayoutOptions.line_height when there is one, and otherwise the largest natural line height
	// among the fonts that contributed a glyph.
	//
	// It is a field because the caller stacks lines by it and there was no way to ask for it. The two
	// were separate numbers before, which is how every example in this repository ended up stacking by
	// `line.ascent + line.descent` and calling it line height: that is the ink's extent, not the
	// distance between two baselines, and the two differ by the font's line gap.
	//
	// It is deliberately not folded into ascent and descent. Those are the extent of the ink and of the
	// font's own metrics, and they stay that way: a caller asking for a line height below the glyphs
	// gets the smaller number here and clips the ink itself, because an engine that shrank the ascent to
	// fit a request would be reporting a box it cannot measure.
	line_height f64
	// vertical says the line is one vertical column rather than one horizontal
	// line: glyphs run top to bottom, Line.width is the column width and
	// Line.height its length. It is a field rather than an inference because
	// nothing else on the line says so reliably — height is zero for an empty
	// column too, and marks carry y offsets in horizontal lines as well — and
	// a caller reading the axis wrong would place every caret and selection
	// on the wrong one. The geometry calls in geometry.v read this flag; a
	// Line built before it existed reads as horizontal, which is what every
	// such line was.
	vertical bool
}
```

Line is a laid out paragraph: positioned glyphs, left to right in horizontal mode, top to bottom down one column in vertical mode.

A vertical line is one column, not a page: breaking text across columns and stacking them right to left is the caller's work, and this is what it stacks with — width is the column's width, height its length, and line_height the stacking step, so columns go leftward by line_height each.

[[Return to contents]](#Contents)

## hit_test
```v
fn (line &Line) hit_test(x f64, y f64) Hit
```

hit_test maps a point in line coordinates to the nearest logical caret.

The point is located along the line's axis — x for a horizontal line, y for a vertical column — and the cross axis is ignored, so a click above the ascender or below the descender still names the closest caret rather than nothing. Every point maps somewhere: there is no failure to report, which is why this returns a Hit rather than an optional.

At a bidi seam the two sides name different carets at one coordinate; the side the point approaches from wins, and an exact hit leans with the paragraph direction.

[[Return to contents]](#Contents)

## caret_xy
```v
fn (line &Line) caret_xy(pos int) (f64, f64)
```

caret_xy answers where to draw the caret for logical position pos: (x, 0) on a horizontal line, (0, y) down a vertical column. The bar itself runs from -line.ascent to line.descent; only its axis position is answered here because the cross extent is the line's, not the character's.

A position no stop names — inside a ligature, or beside an invisible character — snaps to the narrowest boundary spanning it; a position past either end clamps to that end. Snapping is reported by position alone: the answer is still the coordinate to draw at.

[[Return to contents]](#Contents)

## selection_rects
```v
fn (line &Line) selection_rects(start int, end int) []SelectionRect
```

selection_rects answers the highlight boxes for the half-open logical range [start, end): one rectangle per contiguous visual run, in visual order. A reversed range is normalized, an empty one answers nothing, and a range touching only part of a ligature highlights the whole glyph — carets do not split fusions, and neither does this.

[[Return to contents]](#Contents)

## draw_order
```v
fn (l &Line) draw_order() []shape.Glyph
```

draw_order returns the glyphs in the order they should be painted: letters first, marks last.

A mark occupies the same place as the letter it belongs to, so whichever is painted second ends up on top. The mark has to be that one, otherwise the letter hides its own accents.

[[Return to contents]](#Contents)

## LogAttr
```v
struct LogAttr {
pub:
	// is_line_break reports a UAX #14 opportunity here (soft or hard).
	is_line_break bool
	// is_mandatory_break reports a hard break here: a paragraph end or
	// newline, not a mere opportunity.
	is_mandatory_break bool
	// is_char_break reports a grapheme cluster boundary here: a cursor can
	// go here, and backspace stops here.
	is_char_break bool
	// is_cursor_position matches is_char_break. Pango reports both flags;
	// this engine moves by graphemes everywhere, so the two agree by
	// construction.
	is_cursor_position bool
	// is_white reports that cps[i] is white space (false at the end of
	// the text, which names no character).
	is_white bool
	// is_word_start reports that a word begins at cps[i]: the segment
	// starting here holds a word character.
	is_word_start bool
	// is_word_end reports that a word ends before cps[i]: the segment
	// ending here holds a word character.
	is_word_end bool
	// is_sentence_boundary reports a UAX #29 sentence break here,
	// including both ends of the text.
	is_sentence_boundary bool
	// backspace_deletes reports how many runes backspace consumes at this
	// boundary: the grapheme cluster ending here, so a combining mark
	// deletes with its base. Zero at the start of the text.
	backspace_deletes int
}
```

LogAttr is the per-boundary attribute set.

[[Return to contents]](#Contents)

## Profiler
```v
struct Profiler {
pub mut:
	enabled bool
	ticks   [5]i64
	calls   [5]int
	units   [5]int
}
```

Profiler collects per-stage shaping costs. The zero value is disabled: every record call returns without touching the clock, which is what keeps the default path exactly as fast as it was. The profiled entry point enables the caller's profiler for the run.

[[Return to contents]](#Contents)

## stage_ticks
```v
fn (p &Profiler) stage_ticks(s Stage) i64
```

stage_ticks answers the accumulated nanoseconds for one stage.

[[Return to contents]](#Contents)

## stage_calls
```v
fn (p &Profiler) stage_calls(s Stage) int
```

stage_calls answers how many spans one stage recorded.

[[Return to contents]](#Contents)

## stage_units
```v
fn (p &Profiler) stage_units(s Stage) int
```

stage_units answers how many glyphs or runs one stage saw.

[[Return to contents]](#Contents)

## total_ticks
```v
fn (p &Profiler) total_ticks() i64
```

total_ticks answers the sum over all five stages.

[[Return to contents]](#Contents)

## SelectionRect
```v
struct SelectionRect {
pub:
	x f64
	y f64
	w f64
	h f64
}
```

SelectionRect is one highlighted box in line coordinates: x left, y top (at -line.ascent), w width, h line.ascent + line.descent. A range crossing a bidi run boundary answers one rect per visual run, in visual order; an empty range answers no rects.

[[Return to contents]](#Contents)

## SentenceOpts
```v
struct SentenceOpts {
pub:
	// skip_sb8a neuters SB8a: a terminator stops holding to a following
	// SContinue or SATerm.
	skip_sb8a bool
}
```

SentenceOpts are the break-fix knobs for sentences.

[[Return to contents]](#Contents)

## SentenceTables
```v
struct SentenceTables {
pub:
	sb []ucd.CodeRange
}
```

SentenceTables carries the decoded UAX #29 sentence table.

[[Return to contents]](#Contents)

## TextMetrics
```v
struct TextMetrics {
pub:
	// min_content_width is the narrowest the text can be without a glyph breaking out of it: the
	// width of its widest unbreakable unit.
	//
	// Trailing spaces are not counted, and that is the difference between this and taking the number
	// from a wrapped line. A break opportunity falls after a space, so the space ends the line before
	// the break rather than starting the one after it, and a line measured as laid out includes one
	// space's width. At a 16 pixel size a space is about a twentieth of a line, so a caller copying
	// the number out of wrap_paragraph over-reports by a space on every word.
	min_content_width f64
	// max_content_width is the width of the text with no line break taken at all, which is the same
	// number layout_paragraph reports as its width.
	//
	// The two are computed from one shaping and are required to agree: the total of every glyph's
	// advance is the same as the furthest the pen reached, because place_glyphs accumulates x as a
	// running sum of advances from zero. If they ever disagreed, one of them would be measuring a
	// different paragraph from the other.
	max_content_width f64
	// ascent and descent are how far the ink reaches above and below the baseline, in pixels. They
	// are the extent of what was drawn rather than of the font, so a mark that reaches above its
	// font's own ascent makes them larger than the font's metrics.
	ascent  f64
	descent f64
	// line_height is the resolved baseline-to-baseline distance: the caller's
	// LayoutOptions.line_height when there was one, and otherwise the largest natural line height
	// among the fonts that contributed a glyph.
	line_height f64
}
```

TextMetrics is what a caller needs about a piece of text before it draws any of it.

The two widths are a pair because no single number answers the question. The widest is the text on one line with no break taken, which is what a caller laying out without wrapping needs. The narrowest is every unbreakable unit on a line of its own, which is what a caller collapsing text to its smallest possible size needs. They differ by however much the break opportunities are worth, so a caller that only ever learns one of them is wrong by an amount it cannot see.

[[Return to contents]](#Contents)

## Uax14Breaks
```v
struct Uax14Breaks {}
```

Uax14Breaks is the default policy: the committee's own breaks and nothing else. Wrapping under it is wrapping without hyphenation, which is what wrap_paragraph_with has always done.

[[Return to contents]](#Contents)

## opportunities
```v
fn (p Uax14Breaks) opportunities(ctx &shape.Context, cps []rune, mandatory_first bool) []BreakOpportunity
```

opportunities answers the break positions under the default policy: the committee's own breaks and nothing else. Wrapping here never hyphenates.

[[Return to contents]](#Contents)

## WordOpts
```v
struct WordOpts {
pub:
	// skip_wb4 neuters WB4's no-break arm: Extend, Format and ZWJ stop
	// holding to the character before them.
	skip_wb4 bool
	// drop_ri decodes the table with every Regional_Indicator range
	// removed, so an RI reads as Other.
	drop_ri bool
}
```

WordOpts are the break-fix knobs. Both default to false; setting one neuters the named piece and must move the conformance score, which is what proves the passing score actually depends on it.

[[Return to contents]](#Contents)

## WordTables
```v
struct WordTables {
pub:
	wb []ucd.CodeRange
	ep []ucd.CodeRange
}
```

WordTables carries the decoded UAX #29 word tables the engine asks.

[[Return to contents]](#Contents)

## WrappedLine
```v
struct WrappedLine {
pub mut:
	// line is the shaped and positioned line, ready to draw.
	line Line
	// from and to are the input character indices the line covers, half open.
	from int
	to   int
}
```

WrappedLine is one line of text laid out to fit a width, with the input range it came from.

The range is in input indices and it is the whole of what a caller needs to draw the line, place a caret in it, or lay it out again at a different width. A caller that only wants to draw does not have to look at the range, and a caller that wants to do anything else cannot do it without it.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:42
