# module shape


## Contents
- [Constants](#Constants)
- [apply_i_rules](#apply_i_rules)
- [apply_l1](#apply_l1)
- [apply_n0](#apply_n0)
- [apply_n_rules](#apply_n_rules)
- [apply_w_rules](#apply_w_rules)
- [attach_marks](#attach_marks)
- [boundary_type](#boundary_type)
- [bracket_table](#bracket_table)
- [build_runs](#build_runs)
- [compose_hangul](#compose_hangul)
- [compose_hangul_runs](#compose_hangul_runs)
- [compute_joins](#compute_joins)
- [connect](#connect)
- [explicit_levels](#explicit_levels)
- [feature_plan_for](#feature_plan_for)
- [find_bracket_pairs](#find_bracket_pairs)
- [find_indic_conjuncts](#find_indic_conjuncts)
- [find_matching_pdi](#find_matching_pdi)
- [first_strong_direction](#first_strong_direction)
- [flatten_sequence](#flatten_sequence)
- [form_for](#form_for)
- [imax_u8](#imax_u8)
- [in_ranges](#in_ranges)
- [indic_positional_of](#indic_positional_of)
- [indic_positional_ranges](#indic_positional_ranges)
- [indic_syllabic_of](#indic_syllabic_of)
- [indic_syllabic_ranges](#indic_syllabic_ranges)
- [is_isolate_or_pdi](#is_isolate_or_pdi)
- [is_removed](#is_removed)
- [isolating_run_sequences](#isolating_run_sequences)
- [least_greater](#least_greater)
- [level_direction](#level_direction)
- [load_font_bytes](#load_font_bytes)
- [load_font_file](#load_font_file)
- [matching_pdi](#matching_pdi)
- [new_cache](#new_cache)
- [new_cache_key](#new_cache_key)
- [new_context](#new_context)
- [new_font_set](#new_font_set)
- [new_font_set_of](#new_font_set_of)
- [new_math_pass](#new_math_pass)
- [new_normalizer](#new_normalizer)
- [new_script_font_set](#new_script_font_set)
- [new_shaper](#new_shaper)
- [next_letter](#next_letter)
- [parse_bracket_table](#parse_bracket_table)
- [parse_compositions](#parse_compositions)
- [parse_decompositions](#parse_decompositions)
- [parse_form_entries](#parse_form_entries)
- [parse_ligature_entries](#parse_ligature_entries)
- [pop_to_isolate](#pop_to_isolate)
- [preceding_strong](#preceding_strong)
- [propagate_marks](#propagate_marks)
- [push_embedding](#push_embedding)
- [reorder_by_levels](#reorder_by_levels)
- [reorder_indic](#reorder_indic)
- [reorder_indic_mapped](#reorder_indic_mapped)
- [reorder_indic_mapped_with](#reorder_indic_mapped_with)
- [reorder_indic_syllable](#reorder_indic_syllable)
- [resolve_paragraph](#resolve_paragraph)
- [reverse_slice](#reverse_slice)
- [segment_indic_syllables](#segment_indic_syllables)
- [segment_indic_syllables_with](#segment_indic_syllables_with)
- [shaper_for_content](#shaper_for_content)
- [slice_types](#slice_types)
- [sort_table_info](#sort_table_info)
- [sort_tags](#sort_tags)
- [split_fields](#split_fields)
- [split_on_spaces](#split_on_spaces)
- [strong_as_r](#strong_as_r)
- [strong_at](#strong_at)
- [to_lower](#to_lower)
- [to_title](#to_title)
- [to_upper](#to_upper)
- [write_back_types](#write_back_types)
- [Direction.from](#Direction.from)
- [IndicPositional.from](#IndicPositional.from)
- [IndicSyllabic.from](#IndicSyllabic.from)
- [ScriptShaper](#ScriptShaper)
- [[]BracketPair](#[]BracketPair)
  - [find](#find)
  - [same_bracket](#same_bracket)
  - [canonical_form](#canonical_form)
- [Direction](#Direction)
- [IndicPositional](#IndicPositional)
- [IndicSyllabic](#IndicSyllabic)
- [BidiResult](#BidiResult)
  - [visual_string](#visual_string)
- [BracketPair](#BracketPair)
- [BracketPositions](#BracketPositions)
- [Cache](#Cache)
  - [get_or_rasterize](#get_or_rasterize)
  - [len](#len)
  - [clear](#clear)
- [CacheKey](#CacheKey)
  - [em_px](#em_px)
  - [==](#==)
  - [str](#str)
- [Composition](#Composition)
- [CondCase](#CondCase)
- [Context](#Context)
  - [normalize_nfd](#normalize_nfd)
  - [shape_for_trace](#shape_for_trace)
- [Decomposition](#Decomposition)
- [DirEntry](#DirEntry)
- [FeaturePlan](#FeaturePlan)
- [Font](#Font)
  - [path](#path)
  - [data](#data)
  - [units_per_em](#units_per_em)
  - [num_glyphs](#num_glyphs)
  - [is_monospaced](#is_monospaced)
  - [is_cff_outlined](#is_cff_outlined)
  - [ascent](#ascent)
  - [descent](#descent)
  - [line_height](#line_height)
  - [glyph_index](#glyph_index)
  - [codepoint_for](#codepoint_for)
  - [has_glyph](#has_glyph)
  - [glyph_index_variation](#glyph_index_variation)
  - [has_variation_sequence](#has_variation_sequence)
  - [substitute_glyphs](#substitute_glyphs)
  - [has_gsub](#has_gsub)
  - [has_mark_attachment](#has_mark_attachment)
  - [mark_glyphs_passthrough](#mark_glyphs_passthrough)
  - [is_mark_glyph](#is_mark_glyph)
  - [mark_offset](#mark_offset)
  - [mark_offset_in](#mark_offset_in)
  - [cursive_anchors](#cursive_anchors)
  - [kern_offset](#kern_offset)
  - [vkern_offset](#vkern_offset)
  - [single_adjustment](#single_adjustment)
  - [kerns](#kerns)
  - [has_legacy_kern](#has_legacy_kern)
  - [legacy_kern_offset](#legacy_kern_offset)
  - [context_placement](#context_placement)
  - [contextually_positions](#contextually_positions)
  - [places_marks_on_ligatures](#places_marks_on_ligatures)
  - [stacks_marks](#stacks_marks)
  - [shaped_glyph_index](#shaped_glyph_index)
  - [glyph_advance](#glyph_advance)
  - [has_vertical_metrics](#has_vertical_metrics)
  - [vertical_advance](#vertical_advance)
  - [vertical_origin_y](#vertical_origin_y)
  - [underline_thickness](#underline_thickness)
  - [underline_position](#underline_position)
  - [rasterize](#rasterize)
  - [rasterize_affine](#rasterize_affine)
  - [num_cmap_subtables](#num_cmap_subtables)
  - [set_var_coords](#set_var_coords)
  - [var_coords](#var_coords)
  - [instanced_glyph_points](#instanced_glyph_points)
  - [glyph_for](#glyph_for)
  - [mark_glyph](#mark_glyph)
  - [glyph_variation_for](#glyph_variation_for)
  - [tables](#tables)
  - [has_table](#has_table)
  - [table_length](#table_length)
  - [outlines](#outlines)
  - [num_lookups](#num_lookups)
  - [features](#features)
  - [num_features](#num_features)
  - [scripts](#scripts)
  - [cmap_counts](#cmap_counts)
  - [cmap_formats](#cmap_formats)
  - [cmap_table_formats](#cmap_table_formats)
  - [feature_lookups](#feature_lookups)
  - [lookup_type_counts](#lookup_type_counts)
  - [glyph_class_counts](#glyph_class_counts)
  - [is_variable](#is_variable)
  - [variable_axes](#variable_axes)
  - [variable_instances](#variable_instances)
  - [variable_instance_names](#variable_instance_names)
  - [has_math](#has_math)
  - [math_pass](#math_pass)
- [FontSet](#FontSet)
  - [lookup_font](#lookup_font)
  - [add](#add)
  - [len](#len)
  - [pick](#pick)
  - [pick_in](#pick_in)
  - [pick_script](#pick_script)
  - [glyph_in](#glyph_in)
  - [glyph_variation_in](#glyph_variation_in)
  - [glyph](#glyph)
  - [mark_glyph_in](#mark_glyph_in)
  - [covers](#covers)
  - [shaped_glyphs](#shaped_glyphs)
- [FormEntry](#FormEntry)
- [Glyph](#Glyph)
- [IndicConjunct](#IndicConjunct)
- [IndicShaper](#IndicShaper)
  - [claims](#claims)
  - [default_features](#default_features)
  - [pre_ccmp_features](#pre_ccmp_features)
  - [reorder_tail](#reorder_tail)
  - [split_run](#split_run)
- [IndicSyllable](#IndicSyllable)
- [KhmerShaper](#KhmerShaper)
  - [claims](#claims)
  - [default_features](#default_features)
  - [pre_ccmp_features](#pre_ccmp_features)
  - [reorder_tail](#reorder_tail)
  - [split_run](#split_run)
- [LigatureEntry](#LigatureEntry)
- [MathPass](#MathPass)
  - [units](#units)
  - [px](#px)
  - [italics_correction](#italics_correction)
  - [italics_px](#italics_px)
  - [top_accent_attachment](#top_accent_attachment)
  - [top_accent_with_fallback](#top_accent_with_fallback)
  - [is_extended_shape](#is_extended_shape)
  - [variants](#variants)
  - [select_variant](#select_variant)
  - [select_variant_px](#select_variant_px)
  - [assembly](#assembly)
  - [min_connector_overlap](#min_connector_overlap)
- [MyanmarShaper](#MyanmarShaper)
  - [claims](#claims)
  - [default_features](#default_features)
  - [pre_ccmp_features](#pre_ccmp_features)
  - [reorder_tail](#reorder_tail)
  - [split_run](#split_run)
- [NamedInstance](#NamedInstance)
- [Normalizer](#Normalizer)
  - [check_tables](#check_tables)
  - [is_nfd_qc_yes](#is_nfd_qc_yes)
  - [is_nfc_qc_yes](#is_nfc_qc_yes)
  - [is_normalized_nfd](#is_normalized_nfd)
  - [is_normalized_nfc](#is_normalized_nfc)
  - [nfd](#nfd)
  - [nfd_mapped](#nfd_mapped)
  - [reorder_mapped](#reorder_mapped)
  - [insertion_sort_mapped](#insertion_sort_mapped)
  - [marks_out_of_order](#marks_out_of_order)
  - [nfc](#nfc)
  - [append_decomposed](#append_decomposed)
  - [find_decomposition](#find_decomposition)
  - [reorder_canonical](#reorder_canonical)
  - [insertion_sort_marks](#insertion_sort_marks)
  - [compose_canonical](#compose_canonical)
  - [try_compose](#try_compose)
  - [find_composition](#find_composition)
- [ShapedGlyph](#ShapedGlyph)
- [ShapedRun](#ShapedRun)
- [Shaper](#Shaper)
  - [shape_arabic](#shape_arabic)
  - [find_form](#find_form)
  - [find_ligature](#find_ligature)
- [TableInfo](#TableInfo)
- [TibetanShaper](#TibetanShaper)
  - [claims](#claims)
  - [default_features](#default_features)
  - [pre_ccmp_features](#pre_ccmp_features)
  - [reorder_tail](#reorder_tail)
  - [split_run](#split_run)

## Constants
```v
const bidi_max_depth = 125
```

bidi_max_depth is the UAX#9 explicit embedding depth limit (BD2).

[[Return to contents]](#Contents)

```v
const no_override = ucd.BidiClass.class_none
```

no_override is the override value meaning "the character's own class".

[[Return to contents]](#Contents)

```v
const removed = ucd.BidiClass.x9_removed
```

removed is the type given to characters that rule X9 removes from the text.

[[Return to contents]](#Contents)

```v
const bracket_open = u8(0)
```

[[Return to contents]](#Contents)

```v
const bracket_close = u8(1)
```

[[Return to contents]](#Contents)

```v
const glyph_class_names = ['unclassified', 'base', 'ligature', 'mark', 'component']
```

glyph_class_names are GDEF's five glyph classes, indexed by the class number.

GDEF says what a glyph is with a number from 1 to 4, and every table that reads it uses those numbers, so a report that said "class 3" would be a report in the font's language rather than the reader's. Index zero is the class a glyph is in when no table says, which is not the same as being a base: it is the absence of a claim.

[[Return to contents]](#Contents)

```v
const zero_width_non_joiner = rune(0x200C)
```

The two controls that override what the letters around them would otherwise do.

[[Return to contents]](#Contents)

```v
const zero_width_joiner = rune(0x200D)
```

[[Return to contents]](#Contents)

```v
const normalizing_max_expansion = 8
```

/ normalizing_max_expansion bounds the recursive decomposition. The UCD's canonical / decompositions are at most two levels deep, so the bound is slack; it is there / so a malformed table degrades to less normalization instead of running forever.

[[Return to contents]](#Contents)

```v
const hangul_s_base = u32(0xAC00)
```

Hangul. UAX#15 defines the composition and decomposition of the 11172 precomposed syllables arithmetically, so they are not in a table: a stored entry for each would be larger than every other table in the module put together.

[[Return to contents]](#Contents)

```v
const hangul_l_base = u32(0x1100)
```

[[Return to contents]](#Contents)

```v
const hangul_v_base = u32(0x1161)
```

[[Return to contents]](#Contents)

```v
const hangul_t_base = u32(0x11A7)
```

[[Return to contents]](#Contents)

```v
const hangul_l_count = u32(19)
```

[[Return to contents]](#Contents)

```v
const hangul_v_count = u32(21)
```

[[Return to contents]](#Contents)

```v
const hangul_t_count = u32(28)
```

[[Return to contents]](#Contents)

```v
const hangul_n_count = hangul_v_count * hangul_t_count // 588
```

[[Return to contents]](#Contents)

```v
const hangul_s_count = hangul_l_count * hangul_n_count // 11172
```

[[Return to contents]](#Contents)

## apply_i_rules
```v
fn apply_i_rules(types []ucd.BidiClass, explicit []u8, mut levels []u8, idx []int)
```

apply_i_rules implements I1 and I2, turning resolved types into levels.

explicit holds the levels X1 to X8 assigned, which is what the parity is read from; levels is the output and receives the resolved level.

[[Return to contents]](#Contents)

## apply_l1
```v
fn apply_l1(orig []ucd.BidiClass, mut levels []u8, para_level u8)
```

apply_l1 implements rule L1: separators, and any run of whitespace or isolate formatting characters before a separator or at the end of the line, take the paragraph level.

[[Return to contents]](#Contents)

## apply_n0
```v
fn apply_n0(mut types []ucd.BidiClass, cps []rune, orig []ucd.BidiClass, idx []int, levels []u8,
	sos ucd.BidiClass, brackets []BracketPair)
```

apply_n0 implements the paired bracket rule. It runs whatever the embedding direction is.

Pairs are processed in the logical order of their *opening* brackets, and a pair sees the types left behind by the pairs resolved before it, which is what makes nested pairs settle correctly. The sequence need not be contiguous, so every scan here walks the dense sequence array and never the input as a whole.

The three outcomes, from UAX#9 N0: b   a strong type inside the pair matches the embedding direction, so both brackets take it; c   the only strong types inside are opposite, and the nearest strong type before the opening bracket is also opposite, so that direction is established and both brackets take it; otherwise either there is no strong type inside, in which case N1 and N2 will resolve the brackets on their own, or there is no supporting context, in which case both brackets fall back to the embedding direction.

[[Return to contents]](#Contents)

## apply_n_rules
```v
fn apply_n_rules(mut types []ucd.BidiClass, sos ucd.BidiClass, eos ucd.BidiClass, levels []u8, idx []int)
```

apply_n_rules implements N1 and N2.

N1 leaves a neutral run alone when the strong text on both sides agrees. N2 otherwise gives it the embedding direction, which is the parity of the run's own level, not the direction of sos: a sequence can start at a level lower than the level of the character before it.

The isolate formatting characters are neutrals for N1 and N2. X5a to X5c and X6a leave them with their own class unless an override rewrites it, so the current type is enough here: a bracket N0 already resolved to L or R is strong by now and is not dragged around again.

[[Return to contents]](#Contents)

## apply_w_rules
```v
fn apply_w_rules(mut types []ucd.BidiClass, orig []ucd.BidiClass, idx []int, sos ucd.BidiClass)
```

apply_w_rules implements W1 to W7.

orig holds the classes from before the copy was made, so idx has to be threaded through every read of it: the working array is dense and the original is not.

[[Return to contents]](#Contents)

## attach_marks
```v
fn attach_marks(p &ucd.Properties, cps []rune, from int, mut out &ShapedRun, types []ucd.JoiningType) int
```

attach_marks appends the combining marks that follow position from as glyphs of their own and returns the index just past them.

A mark is its own glyph rather than part of the letter's, because it is its own codepoint and has to reach the font's cmap: a letter's glyph can only name one codepoint, so a mark folded into it would be lost at the font lookup and never drawn. The mark still costs no advance and still sits where the letter is, so the layout pass places it from is_mark.

[[Return to contents]](#Contents)

## boundary_type
```v
fn boundary_type(types []ucd.BidiClass, levels []u8, para_level u8, at_index int, at_start bool) ucd.BidiClass
```

boundary_type computes sos or eos for a sequence (X10). at_start selects which.

The character on the other side of the boundary is the nearest surviving one: a character X9 removed is not part of the text, so the search steps over it.

[[Return to contents]](#Contents)

## bracket_table
```v
fn bracket_table() []BracketPair
```

bracket_table returns the decoded bracket table. It is rebuilt on each call: the table is a few hundred entries, so caching would save nothing measurable against the shaping work that surrounds a lookup.

[[Return to contents]](#Contents)

## build_runs
```v
fn build_runs(types []ucd.BidiClass, levels []u8) [][]int
```

build_runs splits the surviving text into maximal same-level spans.

Characters X9 removed are transparent: they do not start a run, do not end one, and do not break one. A run is therefore a maximal span of *surviving* characters that all carry the same level, even when removed characters sit between them. The list itself is the indices, because a rule that walks a sequence must never see a removed character.

[[Return to contents]](#Contents)

## compose_hangul
```v
fn compose_hangul(lead rune, trail rune) u32
```

compose_hangul returns the syllable a leading and trailing Jamo compose into, or 0. UAX#15 section 10.2 defines both the L+V and the LV+T steps.

[[Return to contents]](#Contents)

## compose_hangul_runs
```v
fn compose_hangul_runs(cps []rune, origin []int) ([]rune, []int)
```

Hangul conjoining-Jamo composition: the lead, vowel and trailing parts the NFD pass splits every precomposed syllable into, folded back into the syllable HarfBuzz draws.

The pipeline normalizes to NFD before shaping because joining keys on decomposed forms, and NFD splits U+AC00 into U+1100 U+1161. HarfBuzz composes those parts back through its Hangul shaper whenever the font carries the syllable — NotoSansKR maps both the parts and every one of the 11172 syllables — so a line that draws the parts is a line no other shaper draws: two glyphs with two advances where one syllable belongs. Compatibility Jamo (U+3131 and friends) never compose, and neither does a lone lead or vowel, which is why this folds only the conjoining runs UAX#15 section 10.2 names: L+V, then LV+T.

The mapping travels with the text the way nfd_mapped's does: a composed syllable reports the decomposed index it started at, so the cluster the layout pass reads still names the caller's character. A precomposed syllable's parts share one origin, and a typed Jamo run's parts report consecutive ones; either way the syllable takes the first, which is the cluster HarfBuzz reports the fusion on.

This is arithmetic over the Jamo block, not a table: the ranges are the same ones normalize.v decomposes with, so no generator feeds this and no UCD input is needed for it.

[[Return to contents]](#Contents)

## compute_joins
```v
fn compute_joins(cps []rune, mut join_prev []bool, mut join_next []bool, types []ucd.JoiningType)
```

compute_joins fills in whether each character connects to the one before it and to the one after it.

[[Return to contents]](#Contents)

## connect
```v
fn connect(cps []rune, left int, right int, mut join_prev []bool, mut join_next []bool, types []ucd.JoiningType)
```

connect decides the join between two letters that face each other. The two may have controls between them, and a control there overrides what the letters would do.

[[Return to contents]](#Contents)

## explicit_levels
```v
fn explicit_levels(p &ucd.Properties, cps []rune, orig []ucd.BidiClass, para_level u8, mut levels []u8) []ucd.BidiClass
```

explicit_levels implements X1 to X9, filling levels and returning the working types in which the X9-removed characters are marked `removed`.

[[Return to contents]](#Contents)

## feature_plan_for
```v
fn feature_plan_for(script string, extra []string) FeaturePlan
```

feature_plan_for answers the registry's plan for a run script: the asked before-ccmp features plus the script's defaults, in run order.

[[Return to contents]](#Contents)

## find_bracket_pairs
```v
fn find_bracket_pairs(brackets []BracketPair, cps []rune, types []ucd.BidiClass, idx []int) []BracketPositions
```

find_bracket_pairs implements BD16: a stack of exactly 63 elements, and a closing bracket pairs with the deepest opener it is the canonical partner of. A closer that matches nothing is not popped.

An opener that arrives with the stack full does not just get dropped: BD16 stops there and returns an empty list, so a run of more than 63 nested brackets resolves no pair at all and N1 and N2 settle every bracket on its own.

BD14 and BD15 decide what a bracket is by its *current* bidirectional type, not its original one, so a bracket that X6 gave a direction to - because it sat inside an LRO or RLO - is not a bracket any more and takes no part in pairing. That is why types is passed alongside the codepoints.

BD16 emits a pair when the closing bracket is seen, but N0 then works through the pairs in the logical order of their *opening* brackets, so the list is sorted before it is returned.

[[Return to contents]](#Contents)

## find_indic_conjuncts
```v
fn find_indic_conjuncts(cps []rune) []IndicConjunct
```

find_indic_conjuncts reports every consonant, halant, consonant run in a run of text. A halant-like joiner followed by a consonant-like character extends the run, with nuktas skipped before the joiner and join controls skipped after it; anything else ends it. A lone halant with no consonant after it forms no conjunct: an explicit halant showing as itself is not a fusion.

[[Return to contents]](#Contents)

## find_matching_pdi
```v
fn find_matching_pdi(types []ucd.BidiClass, start int, limit int) int
```

find_matching_pdi returns the index of the PDI matching the isolate initiator at start, or the text length when there is none.

[[Return to contents]](#Contents)

## first_strong_direction
```v
fn first_strong_direction(p &ucd.Properties, cps []rune, from int, to int) Direction
```

first_strong_direction implements P2 and P3 over cps[from..to]: the direction of the first strong character, skipping over isolate runs so a strong character inside an isolate cannot decide the paragraph.

[[Return to contents]](#Contents)

## flatten_sequence
```v
fn flatten_sequence(seq []int) []int
```

flatten_sequence returns the indices of a sequence in text order.

[[Return to contents]](#Contents)

## form_for
```v
fn form_for(join_prev bool, join_next bool) font.JoiningForm
```

form_for picks the shape from the two join decisions.

[[Return to contents]](#Contents)

## imax_u8
```v
fn imax_u8(a u8, b u8) u8
```

imax_u8 is the larger of two levels. V has no u8 max in this version.

[[Return to contents]](#Contents)

## in_ranges
```v
fn in_ranges(ranges []ucd.CodeRange, cp u32) bool
```

in_ranges reports whether cp falls in a sorted, non-overlapping range list.

[[Return to contents]](#Contents)

## indic_positional_of
```v
fn indic_positional_of(ranges []ucd.CodeRange, cp rune) IndicPositional
```

indic_positional_of returns the positional category of cp. Codepoints with no listed range are Not_Applicable, which is what the UCD missing line specifies.

[[Return to contents]](#Contents)

## indic_positional_ranges
```v
fn indic_positional_ranges() []ucd.CodeRange
```

indic_positional_ranges decodes the generated positional category table, for the same caller-decoded reason as the syllabic one.

[[Return to contents]](#Contents)

## indic_syllabic_of
```v
fn indic_syllabic_of(ranges []ucd.CodeRange, cp rune) IndicSyllabic
```

indic_syllabic_of returns the syllabic category of cp. Codepoints with no listed range are Other, which is what the UCD missing line specifies.

[[Return to contents]](#Contents)

## indic_syllabic_ranges
```v
fn indic_syllabic_ranges() []ucd.CodeRange
```

indic_syllabic_ranges decodes the generated syllabic category table.

It is decoded by the caller rather than held on Properties, the way quote_ranges is and for the same reason: a few hundred ranges asked about only where an Indic run needs segmenting, so a caller pays one small decode per call instead of every Properties value carrying a table nothing outside an Indic run is ever asked about.

[[Return to contents]](#Contents)

## is_isolate_or_pdi
```v
fn is_isolate_or_pdi(c ucd.BidiClass) bool
```

is_isolate_or_pdi reports whether a bidi class opens or closes an isolate (LRI, RLI, FSI) or pops one (PDI): the four classes the isolate machinery treats as a unit rather than as strong or weak characters.

[[Return to contents]](#Contents)

## is_removed
```v
fn is_removed(c ucd.BidiClass) bool
```

is_removed reports whether a working type marks a character removed by X9.

[[Return to contents]](#Contents)

## isolating_run_sequences
```v
fn isolating_run_sequences(types []ucd.BidiClass, orig []ucd.BidiClass, levels []u8) [][]int
```

isolating_run_sequences implements X10. Each sequence is the flattened list of input indices it covers, in text order.

[[Return to contents]](#Contents)

## least_greater
```v
fn least_greater(current u8, odd bool) u8
```

least_greater returns the smallest level strictly above current with the requested parity.

[[Return to contents]](#Contents)

## level_direction
```v
fn level_direction(level u8) ucd.BidiClass
```

level_direction maps an even level to L and an odd level to R.

[[Return to contents]](#Contents)

## load_font_bytes
```v
fn load_font_bytes(data []u8) !&Font
```

load_font_bytes parses a font already held in memory.

[[Return to contents]](#Contents)

## load_font_file
```v
fn load_font_file(path string) !&Font
```

load_font_file reads and parses a font from disk.

[[Return to contents]](#Contents)

## matching_pdi
```v
fn matching_pdi(p &ucd.Properties, cps []rune, start int, to int) int
```

matching_pdi returns the index just past the PDI matching an isolate initiator whose contents start at start, or `to` when there is none.

[[Return to contents]](#Contents)

## new_cache
```v
fn new_cache() Cache
```

new_cache returns an empty cache.

[[Return to contents]](#Contents)

## new_cache_key
```v
fn new_cache_key(font_id u64, gid u16, em_px f64, sub_x i32, sub_y i32) CacheKey
```

new_cache_key builds the key for one rasterization. em_px is stored as its exact bits, so two sizes that differ by one ulp are different keys.

[[Return to contents]](#Contents)

## new_context
```v
fn new_context() &Context
```

new_context decodes every table. The caller owns the result and keeps it for the lifetime of the text system.

[[Return to contents]](#Contents)

## new_font_set
```v
fn new_font_set() &FontSet
```

new_font_set returns an empty chain.

[[Return to contents]](#Contents)

## new_font_set_of
```v
fn new_font_set_of(fonts ...&Font) &FontSet
```

new_font_set_of returns a chain of the given fonts, most preferred first.

[[Return to contents]](#Contents)

## new_math_pass
```v
fn new_math_pass(table_data []u8, units_per_em int, enabled bool) ?MathPass
```

new_math_pass builds a pass over raw MATH table bytes, as returned by sfnt.table_data, with the font's units per em for pixel scaling. None means the bytes are not a usable MATH table. The pass starts disabled; set enabled to let it stretch.

[[Return to contents]](#Contents)

## new_normalizer
```v
fn new_normalizer(props ucd.Properties) &Normalizer
```

new_normalizer decodes the generated tables. It costs a few hundred microseconds, so it is built once next to the Properties rather than per call.

[[Return to contents]](#Contents)

## new_script_font_set
```v
fn new_script_font_set(primary &Font, general &Font) &FontSet
```

new_script_font_set returns a chain that prefers a font for the script each character belongs to.

A flat order cannot express what a mixed-script line wants. Both Segoe UI and Traditional Arabic cover Latin and Arabic, so a chain of (latin, arabic) draws every Arabic letter in the Latin font and the Arabic font is dead weight, and a chain of (arabic, latin) has the mirror problem. Neither order is wrong as an order; each is wrong as an answer to "draw this Persian line in a naskh face and that English word in a Latin one".

A per-script chain answers that, and the rule it applies is the obvious one: the specialised font wins inside the script it was chosen for, and the general font covers everything else. That is what a caller means when they hand over two fonts and one string.

The script comes from the pipeline's own script property rather than from a range check here, so Common and Inherited are not special-cased twice in two places: Common has no script of its own and falls to the general font, and Inherited takes the script of the character before it, which is what the joining pass already worked out.

The cost is that a codepoint is looked up more than once, once to ask which script it is and once to find the font. This is a fallback chain, so it is already the slow path; a cache here would be a second invalidation problem to keep correct for a cost nobody has measured.

[[Return to contents]](#Contents)

## new_shaper
```v
fn new_shaper() &Shaper
```

new_shaper decodes the generated tables.

[[Return to contents]](#Contents)

## next_letter
```v
fn next_letter(cps []rune, i int, types []ucd.JoiningType) int
```

next_letter returns the index of the nearest non-transparent character after i.

[[Return to contents]](#Contents)

## parse_bracket_table
```v
fn parse_bracket_table(data string) []BracketPair
```

parse_bracket_table decodes "cp paired o|c canonical" records, one per line.

Line based rather than character based: a codepoint may contain the hex digits a-f, which collide with the o and c markers when scanning a whole string.

[[Return to contents]](#Contents)

## parse_compositions
```v
fn parse_compositions(data string) []Composition
```

parse_compositions decodes the "starter second composite" table.

[[Return to contents]](#Contents)

## parse_decompositions
```v
fn parse_decompositions(data string) []Decomposition
```

parse_decompositions decodes the "cp d1 d2 ..." table. Each line is one slice allocation, which is why the table stays a const string rather than a const array of structs: this compiler materialises such an array with length zero.

[[Return to contents]](#Contents)

## parse_form_entries
```v
fn parse_form_entries(data string) []FormEntry
```

parse_form_entries decodes the "cp form glyph" table.

[[Return to contents]](#Contents)

## parse_ligature_entries
```v
fn parse_ligature_entries(data string) []LigatureEntry
```

parse_ligature_entries decodes the "first second form glyph" table.

[[Return to contents]](#Contents)

## pop_to_isolate
```v
fn pop_to_isolate(stack []DirEntry) []DirEntry
```

pop_to_isolate removes entries above the last isolate initiator and the initiator itself.

[[Return to contents]](#Contents)

## preceding_strong
```v
fn preceding_strong(types []ucd.BidiClass, position int, sos ucd.BidiClass) ucd.BidiClass
```

preceding_strong returns the nearest strong type before position, or sos when there is none. The types are read as they stand, so a bracket that N0 has already resolved counts as the strong type it became.

[[Return to contents]](#Contents)

## propagate_marks
```v
fn propagate_marks(mut types []ucd.BidiClass, orig []ucd.BidiClass, idx []int, position int, value ucd.BidiClass)
```

propagate_marks gives the marks that immediately follow position the new type, which is what N0 requires of NSMs that trailed a changed bracket.

[[Return to contents]](#Contents)

## push_embedding
```v
fn push_embedding(stack []DirEntry, new_level u8, ov ucd.BidiClass, overflow_embedding int,
	overflow_isolate int) ([]DirEntry, int)
```

push_embedding implements the common overflow handling of X2 to X5. It returns the updated stack and overflow counter, because V does not allow a mutable scalar parameter.

[[Return to contents]](#Contents)

## reorder_by_levels
```v
fn reorder_by_levels(levels []u8, visible []bool) []int
```

reorder_by_levels implements L2: from the highest level down to the lowest odd level, reverse every maximal run of characters at or above that level.

only_visible restricts the reordering to the characters rule X9 left in the text. The removed formatting controls are not part of the line, so they must not break up a run or take part in one.

lowest_odd_level returns the level L2 must stop at, which is the lowest odd level present, or 1 when the text has no odd level at all - a line of entirely even levels still gets one reversal at the top level and one at level 1, which cancel out and leave the line unreversed.

[[Return to contents]](#Contents)

## reorder_indic
```v
fn reorder_indic(cps []rune) []rune
```

reorder_indic reorders every syllable of a run, tiling the run the way the segmenter cut it. Syllables without a pre-base matra or a syllable-initial reph pass through unchanged, so the reorder is the identity everywhere the text is already in visual order.

[[Return to contents]](#Contents)

## reorder_indic_mapped
```v
fn reorder_indic_mapped(cps []rune) ([]rune, []int)
```

reorder_indic_mapped reorders every syllable of a run like reorder_indic and also answers the permutation it applied: map_[new] is the index in the input that the codepoint at new came from. The layout pass shapes the reordered run but reports clusters in the caller's order, so it needs both; a caller that only draws needs reorder_indic. An unchanged syllable maps to itself, so the map is the identity wherever the text was already in visual order.

[[Return to contents]](#Contents)

## reorder_indic_mapped_with
```v
fn reorder_indic_mapped_with(syl_ranges []ucd.CodeRange, pos_ranges []ucd.CodeRange, cps []rune) ([]rune, []int)
```

reorder_indic_mapped_with is reorder_indic_mapped over caller-decoded tables: the layout pass resolves each run against the tables its Context decoded once, instead of re-parsing the generator text for every run it shapes.

[[Return to contents]](#Contents)

## reorder_indic_syllable
```v
fn reorder_indic_syllable(syl []rune) []rune
```

reorder_indic_syllable moves a pre-base matra before the first consonant of its syllable. A matra whose positional category is Left or Visual_Order_Left is drawn before its consonant while sitting after it in the text, so visual order is the consonant run with the matra first. A syllable with no pre-base matra, or one where no consonant precedes the matra, comes back unchanged: the reorder never invents an anchor. reorder_indic_syllable moves a pre-base matra before the first consonant of its syllable and a syllable-initial reph to the end. It answers what reorder_indic_syllable_mapped answers without the map.

[[Return to contents]](#Contents)

## resolve_paragraph
```v
fn resolve_paragraph(p &ucd.Properties, cps []rune, base_dir Direction) BidiResult
```

resolve_paragraph runs the UAX#9 algorithm over cps and returns the resolved levels plus the visual reordering.

base_dir drives rules P2 and P3: .ltr and .rtl force the paragraph level, .auto takes it from the first strong character.

[[Return to contents]](#Contents)

## reverse_slice
```v
fn reverse_slice(mut order []int, from int, to int)
```

reverse_slice reverses order[from..to) in place.

[[Return to contents]](#Contents)

## segment_indic_syllables
```v
fn segment_indic_syllables(cps []rune) []IndicSyllable
```

segment_indic_syllables cuts a run into orthographic syllables. A syllable opens on a consonant-like character unless a halant-like joiner comes between it and the previous consonant, in which case the consonant extends the cluster; everything else attaches to the current syllable. A leading run of attachers with nothing to attach to forms a syllable of its own, which is the honest answer for ill-formed input rather than an empty span.

[[Return to contents]](#Contents)

## segment_indic_syllables_with
```v
fn segment_indic_syllables_with(ranges []ucd.CodeRange, cps []rune) []IndicSyllable
```

segment_indic_syllables_with cuts a run with a caller-decoded table: the F2 hot-path fix. The tables decode once per shaping run, not once per syllable — ucd.parse_ranges walks hundreds of rows, and the reorder below used to pay that walk for every syllable it touched.

[[Return to contents]](#Contents)

## shaper_for_content
```v
fn shaper_for_content(cps []rune) ?ScriptShaper
```

shaper_for_content resolves runes to the shaper claiming them, or none when no registered codepoint occurs. Reorder and split dispatch here because both run before the run script resolves.

[[Return to contents]](#Contents)

## slice_types
```v
fn slice_types(types []ucd.BidiClass, idx []int) []ucd.BidiClass
```

slice_types copies the working types of a sequence into a dense array.

[[Return to contents]](#Contents)

## sort_table_info
```v
fn sort_table_info(list []TableInfo) []TableInfo
```

sort_table_info orders a table list by tag.

The sort is written out rather than reached for because this V has no sort_with on a slice of a struct, and these lists are short enough that the straightforward version is also the readable one.

The list is sorted into a copy rather than in place. The caller's list belongs to the caller, and a report function that reordered what it was handed would be a surprise with a number in it.

[[Return to contents]](#Contents)

## sort_tags
```v
fn sort_tags(list []string) []string
```

sort_tags orders a list of tags, for the same reason sort_table_info orders a table list.

[[Return to contents]](#Contents)

## split_fields
```v
fn split_fields(s string) []string
```

split_fields splits a whitespace separated record. Splitting on a space alone leaves empty fields wherever the data has a double space or a trailing one, and an empty field parses as zero, which is a real codepoint.

[[Return to contents]](#Contents)

## split_on_spaces
```v
fn split_on_spaces(s string) []string
```

split_on_spaces splits on spaces, dropping the empty fields a double space or a trailing one would leave behind.

[[Return to contents]](#Contents)

## strong_as_r
```v
fn strong_as_r(c ucd.BidiClass) ucd.BidiClass
```

strong_as_r returns L or R, or .class_none when the type is not strong. Numbers count as R, which is what N0 specifies.

[[Return to contents]](#Contents)

## strong_at
```v
fn strong_at(types []ucd.BidiClass, pos int) ucd.BidiClass
```

strong_at returns the strong type at a position for the "last strong type" scans of W2 and W7, or .class_none when there is none.

Only L, R and AL are strong. A European or Arabic number is not, and it matters that the scan skips it: W2 changes an EN into an AN, and treating the new AN as the strong type it just came from would lose the AL that asked for the change.

[[Return to contents]](#Contents)

## to_lower
```v
fn to_lower(cps []rune, locale string) []rune
```

to_lower returns the full lowercase mapping of cps.

U+0130 lowercases to U+0069 U+0307 (i plus dot); in the `tr` and `az` locales it lowercases to U+0069 alone, U+0049 to U+0131 unless an U+0307 follows, and an U+0307 after an I deletes. A U+03A3 lowercases to U+03C2 at the end of a word and to U+03C3 elsewhere, where the end is decided by the immediately neighbouring cased letters with combining marks skipped.

[[Return to contents]](#Contents)

## to_title
```v
fn to_title(cps []rune, locale string) []rune
```

to_title returns cps in titlecase: the first cased letter of each word uses the titlecase mapping and every later cased letter uses lowercase.

A word is a maximal run of cased letters; anything else ends one, except a combining mark, which rides on the letter before it and neither ends a word nor starts one. Digraphs are why this uses the title table rather than the upper one: U+01F3 at the start of a word titles to U+01F2, which upper alone would give as U+01F1.

[[Return to contents]](#Contents)

## to_upper
```v
fn to_upper(cps []rune, locale string) []rune
```

to_upper returns the full uppercase mapping of cps.

Characters without a row map to themselves; characters with a 1-to-N row such as U+00DF expand to several (SS). In the `tr` and `az` locales U+0069 maps to U+0130 rather than to U+0049, which is the one rule that makes a hand table wrong.

[[Return to contents]](#Contents)

## write_back_types
```v
fn write_back_types(mut types []ucd.BidiClass, idx []int, values []ucd.BidiClass)
```

write_back_types copies a sequence's resolved types back into the full array.

[[Return to contents]](#Contents)

## Direction.from
```v
fn Direction.from[W](input W) !Direction
```

from returns the `Direction` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## IndicPositional.from
```v
fn IndicPositional.from[W](input W) !IndicPositional
```

from returns the `IndicPositional` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## IndicSyllabic.from
```v
fn IndicSyllabic.from[W](input W) !IndicSyllabic
```

from returns the `IndicSyllabic` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## ScriptShaper
```v
interface ScriptShaper {
	// claims reports whether this shaper handles content holding its
	// script's codepoints.
	claims(cps []rune) bool
	// default_features answers the shaping features that run without
	// being asked, in the order they run.
	default_features() []string
	// pre_ccmp_features answers the asked features this script runs
	// before ccmp, in order. Most scripts answer none: ccmp's mark
	// compositions have to exist before any feature reads them.
	pre_ccmp_features(extra []string) []string
	// reorder_tail applies the script's tail reorder to a syllable the
	// matra/repha moves already arranged, keeping its index map.
	reorder_tail(out []rune, map_ []int) ([]rune, []int)
	// split_run applies the script's run-level split, growing the run
	// and its index map together.
	split_run(cps []rune) ([]rune, []int)
}
```

ScriptShaper is the E1 extension seam: per-script shaping behaviour behind one interface, resolved through the registry below. Feature order, reorder and split become registry calls, so adding a script means implementing the three methods and registering the struct — not editing the pipeline in three files.

Khmer is first; Myanmar and Indic follow one commit per script. The reorder and split hooks dispatch on content rather than on the run script because both run before the script resolves: reorder and split see the runes while substitute_glyphs sees the script. A syllable with no registered codepoints answers none and takes exactly the old path.

[[Return to contents]](#Contents)

## []BracketPair
## find
```v
fn (b &[]BracketPair) find(cp u32) ?BracketPair
```

find returns the bracket entry for cp, if it has one. The table is sorted by codepoint, so this is a binary search.

[[Return to contents]](#Contents)

## same_bracket
```v
fn (b &[]BracketPair) same_bracket(open BracketPair, close_cp u32) bool
```

same_bracket reports whether an opening bracket and a closing codepoint are a pair under BD16, which compares the two "or its canonical equivalent".

Both sides are normalised before they are compared, which is what makes U+3008 pair with U+232A as well as with U+3009. The UCD notes that canonical equivalents exist only between U+3008/U+3009 and U+2329/U+232A and that none will be added, so the normalisation can never collapse two genuinely different brackets.

[[Return to contents]](#Contents)

## canonical_form
```v
fn (b &[]BracketPair) canonical_form(cp u32) u32
```

canonical_form returns the codepoint every member of its equivalence class shares: its canonical decomposition when it has one, and itself otherwise.

[[Return to contents]](#Contents)

## Direction
```v
enum Direction {
	ltr  = 0
	rtl  = 1
	auto = 2
}
```

Direction is the resolved direction of a paragraph.

[[Return to contents]](#Contents)

## IndicPositional
```v
enum IndicPositional {
	not_applicable           = 0
	bottom                   = 1
	bottom_and_left          = 2
	bottom_and_right         = 3
	left                     = 4
	left_and_right           = 5
	overstruck               = 6
	right                    = 7
	top                      = 8
	top_and_bottom           = 9
	top_and_bottom_and_left  = 10
	top_and_bottom_and_right = 11
	top_and_left             = 12
	top_and_left_and_right   = 13
	top_and_right            = 14
	visual_order_left        = 15
}
```

IndicPositional is the Indic_Positional_Category of a codepoint. The ordinals match indic_positional_names_data the way the syllabic ones match theirs. Ordinal 0 is Not_Applicable, the UCD missing default.

[[Return to contents]](#Contents)

## IndicSyllabic
```v
enum IndicSyllabic {
	other                       = 0
	avagraha                    = 1
	bindu                       = 2
	brahmi_joining_number       = 3
	cantillation_mark           = 4
	consonant                   = 5
	consonant_dead              = 6
	consonant_final             = 7
	consonant_head_letter       = 8
	consonant_initial_postfixed = 9
	consonant_killer            = 10
	consonant_medial            = 11
	consonant_placeholder       = 12
	consonant_preceding_repha   = 13
	consonant_prefixed          = 14
	consonant_subjoined         = 15
	consonant_succeeding_repha  = 16
	consonant_with_stacker      = 17
	gemination_mark             = 18
	invisible_stacker           = 19
	joiner                      = 20
	modifying_letter            = 21
	non_joiner                  = 22
	number                      = 23
	number_joiner               = 24
	nukta                       = 25
	pure_killer                 = 26
	register_shifter            = 27
	reordering_killer           = 28
	syllable_modifier           = 29
	tone_letter                 = 30
	tone_mark                   = 31
	virama                      = 32
	visarga                     = 33
	vowel                       = 34
	vowel_dependent             = 35
	vowel_independent           = 36
}
```

IndicSyllabic is the Indic_Syllabic_Category of a codepoint. The ordinals match indic_syllabic_names_data, which is what keeps this enum and the ordinals tools/gen_indic.v writes in step with each other. Ordinal 0 is Other, the UCD missing default, so an unlisted codepoint reads as Other.

[[Return to contents]](#Contents)

## BidiResult
```v
struct BidiResult {
pub mut:
	// levels holds the resolved embedding level of every character in the input,
	// after rule L1.
	levels []u8
	// visible reports whether a character is part of the text after rule X9. The
	// formatting controls that X9 removes are false; everything else is true.
	visible []bool
	// visual_order maps a visual index to a logical index into the input, which is
	// the result of rule L2. visual_order[0] is the leftmost character. It
	// includes the X9-removed characters, so a visual index is a direct index
	// into levels; use visible to skip them when drawing.
	visual_order []int
	// paragraph_level is the level from rules P2 and P3, or the level the caller
	// forced.
	paragraph_level u8
	// isolating_sequences counts the isolating run sequences rule X10 found. It
	// is a cheap signal when comparing against a reference implementation.
	isolating_sequences int
	// sequences holds the isolating run sequences themselves, each one the list of
	// input indices it covers in text order. Shaping runs on one sequence at a
	// time, because the rules that resolved a sequence had to treat it as a unit.
	// X9-removed characters are absent, so an index here is always a character
	// that will be drawn.
	sequences [][]int
}
```

BidiResult is the outcome of resolving one paragraph.

[[Return to contents]](#Contents)

## visual_string
```v
fn (b &BidiResult) visual_string(cps []rune) string
```

visual_string renders the visual order of the text as it would be drawn left to right, which is the one form a person can compare against the picture.

shape.BidiResult holds the order as indices, because that is what a renderer needs and an index cannot be misread as a character. This turns it into characters for a report, and it is lossy on purpose: a codepoint that appears twice cannot be told apart in the output, so a trace about repeated characters needs the index list and not this. The characters go in as bytes taken from each rune rather than as a []rune converted at the end. An Arabic or Devanagari character is two or three bytes and truncating each rune to one byte produces a string that looks like the visual order in ASCII and is not it in any script. `[]rune.str()` is not used either: on this V it renders the array as a bracketed list of the runes rather than as text, so both of the obvious answers are wrong and the bytes are assembled here.

[[Return to contents]](#Contents)

## BracketPair
```v
struct BracketPair {
pub:
	cp     u32
	paired u32
	// kind is bracket_open for an opening bracket and bracket_close for a closing
	// one.
	kind u8
	// canonical is the codepoint this one canonically decomposes to, or 0. BD16 pairs
	// brackets through their canonical equivalents, so U+2329 pairs with U+3009 even
	// though BidiBrackets.txt only records 2329 with 232A.
	canonical u32
}
```

BracketPair is one entry of the BidiBrackets table: a codepoint, the codepoint it pairs with, whether it opens or closes the pair, and its canonical equivalent.

[[Return to contents]](#Contents)

## BracketPositions
```v
struct BracketPositions {
pub mut:
	open  int
	close int
}
```

BracketPositions is a matched bracket pair, as offsets into a sequence's dense type array.

[[Return to contents]](#Contents)

## Cache
```v
struct Cache {
mut:
	entries map[string]raster.GlyphBitmap
pub mut:
	// hits and misses count lookups since construction or the last clear.
	hits   int
	misses int
}
```

Cache is a caller-owned store of rasterized glyphs, keyed on CacheKey. The caller creates it, holds it, clears it and drops it; the engine never sees it. It is not safe to share between threads without the caller's own lock, for the same reason Font carries no cache itself.

[[Return to contents]](#Contents)

## get_or_rasterize
```v
fn (mut c Cache) get_or_rasterize(font_id u64, font &Font, gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

get_or_rasterize answers the bitmap for one glyph, rasterizing on a miss and remembering the result. font is only touched on a miss: a hit returns the stored coverage without calling back into the font at all.

[[Return to contents]](#Contents)

## len
```v
fn (c &Cache) len() int
```

len is the number of stored bitmaps.

[[Return to contents]](#Contents)

## clear
```v
fn (mut c Cache) clear()
```

clear drops every stored bitmap and resets the hit and miss counts, so the cache reads as newly made. Call it when the budget says so: the map itself never evicts.

[[Return to contents]](#Contents)

## CacheKey
```v
struct CacheKey {
pub:
	// font_id is the caller's own id for the font, stable across calls by
	// the caller's own assignment. See the module comment for the limits.
	font_id u64
	// gid is the glyph index within the font. Zero is .notdef, which is a
	// legitimate cache entry: it rasterizes the same way every time.
	gid u16
	// size_bits is the em size as f64 bits. Read it back with em_px.
	size_bits u64
	// sub_x and sub_y are the quarter-pixel offsets rasterize takes.
	sub_x i32
	sub_y i32
}
```

CacheKey names one rasterization: a font id the caller assigned, a glyph index within that font, an em size, and a quarter-pixel subpixel offset.

[[Return to contents]](#Contents)

## em_px
```v
fn (k CacheKey) em_px() f64
```

em_px reads the size back out of the key.

[[Return to contents]](#Contents)

## ==
```v
fn (a CacheKey) == (b CacheKey) bool
```

== compares every field: two keys are equal only when the font, the glyph, the size bits and both subpixel offsets all agree.

[[Return to contents]](#Contents)

## str
```v
fn (k CacheKey) str() string
```

str is the canonical encoding of the key, and the hash story: V maps take no struct keys, so the Cache is keyed on this string. Every field appears in it, which is what makes dropping a field from the key a failing test rather than a silent alias.

[[Return to contents]](#Contents)

## Composition
```v
struct Composition {
pub:
	starter   u32
	second    u32
	composite u32
}
```

Composition is one canonical composition: a starter and a following character that combine into a composite.

[[Return to contents]](#Contents)

## CondCase
```v
struct CondCase {
pub:
	cp         u32
	lower      []rune
	title      []rune
	upper      []rune
	conditions string
}
```

CondCase is one language- or context-conditional row from SpecialCasing.txt.

[[Return to contents]](#Contents)

## Context
```v
struct Context {
pub:
	// properties holds the character properties: bidi class, joining type and group,
	// combining class, script, grapheme class and line break class.
	properties &ucd.Properties
	// normalizer holds the canonical decomposition and composition tables of UAX#15.
	normalizer &Normalizer
	// shaper holds the Arabic presentation forms, which the joining pass maps onto.
	shaper &Shaper
	// indic_syl_ranges and indic_pos_ranges are the decoded Indic
	// syllabic and positional category tables. The reorder machine
	// reads them for every run, and parsing the generator text per
	// run cost more than the reorder itself, so they decode once
	// here and travel with the caller-owned tables beside them.
	indic_syl_ranges []ucd.CodeRange
	indic_pos_ranges []ucd.CodeRange
}
```

Context holds the decoded Unicode tables the pipeline needs, and is built once per text system. The tables are immutable, so a single Context can be shared between threads and between faces.

Building one costs a few hundred microseconds, which is a lot compared with shaping a short string, so this is not something to do per call.

[[Return to contents]](#Contents)

## normalize_nfd
```v
fn (ctx &Context) normalize_nfd(cps []rune) []rune
```

normalize_nfd is the canonical decomposition of UAX#15, which is what the pipeline runs before shaping.

This is the decomposition rather than a normalized string, because the indices are what a trace needs: a mark written after another mark is reordered ahead of it, and a caller reading the output needs to see which input character each resulting codepoint came from.

[[Return to contents]](#Contents)

## shape_for_trace
```v
fn (ctx &Context) shape_for_trace(cps []rune) ShapedRun
```

shape_for_trace runs the joining pass over a run in logical order, which is the stage between bidi and the font.

The run it returns is the same one layout_paragraph gets, not a copy of it computed differently: a trace that reshapes to describe the pipeline would be describing itself.

[[Return to contents]](#Contents)

## Decomposition
```v
struct Decomposition {
pub:
	cp u32
	// to is the decomposition in canonical order. The UCD already lists it that way,
	// and the reordering pass relies on it.
	to []u32
}
```

Decomposition is one canonical decomposition.

[[Return to contents]](#Contents)

## DirEntry
```v
struct DirEntry {
pub mut:
	level    u8
	override ucd.BidiClass
	// isolate marks an isolate initiator, so X6a knows when to stop popping.
	isolate bool
}
```

DirEntry is one entry of the directional status stack built by rules X1 to X8.

[[Return to contents]](#Contents)

## FeaturePlan
```v
struct FeaturePlan {
pub:
	pre_ccmp []string
	defaults []string
}
```

FeaturePlan is the E2 data form of the per-script feature order: the before-ccmp slot beside the defaults in one value, so the pipeline fetches one plan instead of asking twice. An unregistered script gets the empty plan, which applies nothing.

[[Return to contents]](#Contents)

## Font
```v
struct Font {
pub mut:
	face &font.Face
	path string
}
```

Font is a loaded font file. It is the entry point for metrics, glyph lookup and rasterisation.

[[Return to contents]](#Contents)

## path
```v
fn (f &Font) path() string
```

path returns where the font was loaded from, or an empty string when it came from memory.

[[Return to contents]](#Contents)

## data
```v
fn (f &Font) data() []u8
```

data returns the bytes the face was parsed from: the whole file, which for a collection member is the whole collection, because the table offsets the inspection API reports are file offsets. It is a copy, made once per call, so the caller owns it outright and a font built from memory is subsettable the same way one built from a path is — the tool used to re-read the path, which meant a memory font could not be subsetted at all.

[[Return to contents]](#Contents)

## units_per_em
```v
fn (f &Font) units_per_em() int
```

units_per_em is the font's design grid size.

[[Return to contents]](#Contents)

## num_glyphs
```v
fn (f &Font) num_glyphs() int
```

num_glyphs is the number of glyphs the font contains.

[[Return to contents]](#Contents)

## is_monospaced
```v
fn (f &Font) is_monospaced() bool
```

is_monospaced reports whether every glyph shares one advance.

[[Return to contents]](#Contents)

## is_cff_outlined
```v
fn (f &Font) is_cff_outlined() bool
```

is_cff_outlined reports whether outlines are CFF rather than TrueType.

[[Return to contents]](#Contents)

## ascent
```v
fn (f &Font) ascent(em_px f64) f64
```

ascent is the distance above the baseline, in pixels at the given em size.

[[Return to contents]](#Contents)

## descent
```v
fn (f &Font) descent(em_px f64) f64
```

descent is the distance below the baseline, in pixels, always positive.

[[Return to contents]](#Contents)

## line_height
```v
fn (f &Font) line_height(em_px f64) f64
```

line_height is the baseline-to-baseline distance in pixels.

[[Return to contents]](#Contents)

## glyph_index
```v
fn (f &Font) glyph_index(cp rune) u16
```

glyph_index maps a codepoint to a glyph index. Zero means .notdef, which for a codepoint the font does not cover is the correct answer.

[[Return to contents]](#Contents)

## codepoint_for
```v
fn (f &Font) codepoint_for(gid u16) ?rune
```

codepoint_for maps a glyph index back to the character the font draws it for, or none when the font does not say.

This is the direction cmap lookup does not do, and a caller needs it to name anything it did not type: a tool listing a font's glyphs, a subsetter reporting what it kept, a caller mapping a glyph id that came back from a substitution. It is genuinely many-to-one — a font may map several codepoints to one glyph — so the lowest is returned, and glyph 0 has no answer at all because it is .notdef.

[[Return to contents]](#Contents)

## has_glyph
```v
fn (f &Font) has_glyph(cp rune) bool
```

has_glyph reports whether the font really covers cp. Font fallback needs this distinction: a font that maps cp to .notdef is not a candidate for it.

[[Return to contents]](#Contents)

## glyph_index_variation
```v
fn (f &Font) glyph_index_variation(cp rune, selectors []rune) u16
```

glyph_index_variation maps a codepoint to a glyph index with variation selectors after it.

This is the form to use for text that may contain a variation sequence, because it is the only one that can reach a cmap format 14 subtable. With an empty selector list it is exactly `glyph_index`, so a caller with no emoji in its text can use either.

The selectors are consumed by this lookup rather than looked up themselves. U+FE0F has no glyph of its own in any font, and asking for one is the mistake this function's existence makes impossible: a selector is a question about the character in front of it, not a character.

[[Return to contents]](#Contents)

## has_variation_sequence
```v
fn (f &Font) has_variation_sequence(cp rune, selector rune) bool
```

has_variation_sequence reports whether the font says anything about this base and selector together, as opposed to what it says about the base alone.

A font can cover a base and still have no opinion about the sequence, in which case the caller draws the base's text presentation. That is a result rather than a miss, and this is how a fallback chain tells the two apart.

[[Return to contents]](#Contents)

## substitute_glyphs
```v
fn (f &Font) substitute_glyphs(glyphs []Glyph, script string, lang string, em_px f64,
	extra []string, vertical bool) []Glyph
```

[[Return to contents]](#Contents)

## has_gsub
```v
fn (f &Font) has_gsub() bool
```

has_gsub reports whether the font carries glyph substitution, which is what decides whether it can draw a letter in anything but its base shape.

[[Return to contents]](#Contents)

## has_mark_attachment
```v
fn (f &Font) has_mark_attachment() bool
```

has_mark_attachment reports whether the font says where a mark goes on the letter it belongs to. A font without it draws the mark at the pen position, which for an Arabic letter is beside the letter rather than on it.

[[Return to contents]](#Contents)

## mark_glyphs_passthrough
```v
fn (f &Font) mark_glyphs_passthrough() bool
```

mark_glyphs_passthrough reports whether the mark glyphs a font uses in its positioning rules are the ones its cmap maps the marks to.

It exists because the two are not always the same and the difference matters. A font that composes its marks through a ccmp substitution has its positioning rules written against the composed glyph, not against the one the cmap hands out, so a mark that has not been through that substitution will not be found in any coverage.

The composition is run, so this is no longer a report of something the engine has not done. It is a report of a font whose composition rules are written against glyphs the pipeline never produces, which is Dubai's case and is not a thing the substitution pass can fix: the rules are reachable and parsed, and there is simply no path from the text to the glyphs they name.

[[Return to contents]](#Contents)

## is_mark_glyph
```v
fn (f &Font) is_mark_glyph(gid u16) bool
```

is_mark_glyph reports whether the font classifies this glyph as a combining mark. The classification comes from the font rather than from Unicode, because the font is what decides how its own glyphs are used.

[[Return to contents]](#Contents)

## mark_offset
```v
fn (f &Font) mark_offset(mark_gid u16, base_gid u16, base_is_mark bool) ?font.Offset2
```

mark_offset returns where to draw a mark relative to the origin of the glyph it belongs to, in design units, with y positive upwards as the font's own coordinates run.

base_is_mark says what the second glyph is, because the three rules a mark can be placed by are three different tables: over a letter is mark-to-base, over another mark is mark-to-mark, and over a ligature is mark-to-ligature. A font that uses one of them for a pair has nothing to say about the pair in the others, so the caller has to say which situation it is in.

found is false when the font has no rule for this pair, or has none for this mark's class on this glyph. That is not an error: it is a font that does not say, and the caller is expected to leave the mark where the pen is rather than invent a position.

[[Return to contents]](#Contents)

## mark_offset_in
```v
fn (f &Font) mark_offset_in(mark_gid u16, base_gid u16, base_is_mark bool, script string, lang string) ?font.Offset2
```

mark_offset_in is mark_offset for the script the run is in. Mark rules live under per-script features, and asking under the wrong script finds a rule written for another script's glyphs or -- more often -- nothing at all.

[[Return to contents]](#Contents)

## cursive_anchors
```v
fn (f &Font) cursive_anchors(gid u16, script string, lang string) ?font.CursiveAnchors
```

cursive_anchors returns where one glyph's joining stroke enters and leaves, in design units, with y positive upwards as the font's own coordinates run.

Joining two glyphs is placing one glyph's entry anchor on the previous glyph's exit anchor, so a caller walking a run in text order needs the exit of the glyph it has just placed and the entry of the one it is about to place, and each of those may be absent. A letter at the start of a word has an entry and no exit; a letter at the end is the other way round. A font that gives a glyph neither has no opinion about it, and none is returned.

[[Return to contents]](#Contents)

## kern_offset
```v
fn (f &Font) kern_offset(left_gid u16, right_gid u16, script string, lang string) ?font.Offset2
```

kern_offset returns how far to move one glyph when another follows it, in design units, with y positive upwards as the font's own coordinates run.

The two glyphs are given in the order the text reads them, which for a right-to-left script means the rightmost glyph first. That is the order the font's rules are written in, and the reverse order finds nothing: a font that kerns a pair tightly has a rule for that pair in reading order and none for it backwards, so the line comes out slightly too wide rather than visibly wrong.

script is the script the pair is in, because a font may kern one script differently from another and applying the wrong script's rules is worse than applying none.

A pair the font says nothing about returns none, and so does a pair it says is already correct as far as this position is concerned, because a zero adjustment and no adjustment cannot be told apart by the number alone and neither one moves the pen.

[[Return to contents]](#Contents)

## vkern_offset
```v
fn (f &Font) vkern_offset(left_gid u16, right_gid u16, script string, lang string) ?font.Offset2
```

vkern_offset returns how far to move left_gid down when right_gid follows it in a vertical line, in design units. It is the vkrn half of kern_offset: plain pairs, no answer when the font names no rule, and the y of the answer is the y advance the rule carries.

[[Return to contents]](#Contents)

## single_adjustment
```v
fn (f &Font) single_adjustment(gid u16, script string, lang string, extra []string, vertical bool) ?font.PairValue
```

single_adjustment returns one glyph's single positioning under the features the line applies, in design units: the placements and the advances together, with the format saying which fields the font wrote. No rule at all is none, which is not the same as a rule of zeros.

The lookup list is resolved by single_lookups, which is also what the layout pass memoizes per font per run; resolving it here keeps the one-glyph callers exact.

[[Return to contents]](#Contents)

## kerns
```v
fn (f &Font) kerns(script string, lang string) bool
```

kerns reports whether the font has any pair adjustment for a script.

This is the GPOS answer only: a legacy `kern` table is not counted, because the engine does not apply it unless the caller asks (see KernOptions). A font with only a `kern` table reports false here and true from has_legacy_kern below.

[[Return to contents]](#Contents)

## has_legacy_kern
```v
fn (f &Font) has_legacy_kern() bool
```

has_legacy_kern reports whether the font carries a usable legacy `kern` table: horizontal format-0 pairs (see new_kern). A font with only this table is drawn unkerned by default; the legacy pairs apply only behind KernOptions.use_legacy_kern.

[[Return to contents]](#Contents)

## legacy_kern_offset
```v
fn (f &Font) legacy_kern_offset(left_gid u16, right_gid u16) ?int
```

legacy_kern_offset answers the legacy adjustment for one pair of glyph ids, in design units: negative tightens, positive opens. The order is the text's own, the way kern_offset reads its pairs. None means the table names no rule for this pair, or the font carries no usable table at all.

Unlike kern_offset this takes no script: the `kern` table has no script or language records, which is the whole reason GPOS replaced it. A font that kerns one script differently from another cannot say so here.

[[Return to contents]](#Contents)

## context_placement
```v
fn (f &Font) context_placement(gids []u16, left int, right int, script string, lang string) ?font.Offset2
```

context_placement returns what the font says about a pair of adjacent glyphs in a run, where the answer may depend on what is around them.

This is the form to use when the two glyphs are known to be adjacent rather than picked out of the text. A font can place the same two letters differently depending on what precedes them, and that is a rule about a position in a run rather than about a pair of glyphs, so the run is what the question needs.

The answer is a placement or an advance in design units, whichever the font's rule says. A rule under the kern feature is usually a placement rather than a kern, so a caller asking for a kerning value and getting a placement is getting what the font asked for.

gids is the run in logical order, which is the order the font's patterns are written in. left and right are indices into it, and for a right-to-left run left is the rightmost of the two.

[[Return to contents]](#Contents)

## contextually_positions
```v
fn (f &Font) contextually_positions(script string, lang string) bool
```

contextually_positions reports whether the font moves a glyph based on what is around it.

This is what a script with stacked forms needs: the middle shape of a three-letter stack has to move depending on whether there is anything above it, and a font says so with a rule rather than with a fifth shape. A Latin font has none, because Latin has nothing to stack, so this is a question worth asking before expecting a mark to land somewhere particular.

[[Return to contents]](#Contents)

## places_marks_on_ligatures
```v
fn (f &Font) places_marks_on_ligatures() bool
```

places_marks_on_ligatures reports whether the font can position a mark on a fused pair, which decides whether a mark after a lam-alef has a chance of landing anywhere useful.

[[Return to contents]](#Contents)

## stacks_marks
```v
fn (f &Font) stacks_marks() bool
```

stacks_marks reports whether the font can position one mark on another, which is what a shadda carrying a fatha needs.

[[Return to contents]](#Contents)

## shaped_glyph_index
```v
fn (f &Font) shaped_glyph_index(gid u16, form font.JoiningForm, script string, lang string) u16
```

shaped_glyph_index asks the font which glyph carries a joining shape for one glyph.

This is a question, not a step: the pipeline shapes a run through substitute_glyphs, which can apply a rule that turns one glyph into several. This cannot, because it returns one glyph id. In Noto Nastaliq Urdu, 46 of the 68 rules under `init` replace one glyph with two or three, so for that font this answers nothing useful and the run-level path is the one that shapes the text. It remains for a caller that wants to ask about one glyph, and for the fonts whose joining rules are all one-for-one.

A font with no such table, or no rule for this letter, returns the base glyph.

script is the script of the letter, so a font offering the same feature tag for several scripts resolves the right rule.

[[Return to contents]](#Contents)

## glyph_advance
```v
fn (f &Font) glyph_advance(gid u16, em_px f64) f64
```

glyph_advance is the horizontal advance of a glyph in pixels.

[[Return to contents]](#Contents)

## has_vertical_metrics
```v
fn (f &Font) has_vertical_metrics() bool
```

has_vertical_metrics reports whether the font carries vhea/vmtx: CJK fonts do, and it is what a vertical line is measured with.

[[Return to contents]](#Contents)

## vertical_advance
```v
fn (f &Font) vertical_advance(gid u16, em_px f64) f64
```

vertical_advance is the vertical advance of a glyph in pixels: how far the pen moves down past this glyph in a vertical line.

[[Return to contents]](#Contents)

## vertical_origin_y
```v
fn (f &Font) vertical_origin_y(gid u16, em_px f64) f64
```

vertical_origin_y is the glyph's vertical origin in pixels above the baseline: the VORG entry when the font names one for this glyph, else the top of the vertical em box.

[[Return to contents]](#Contents)

## underline_thickness
```v
fn (f &Font) underline_thickness(em_px f64) f64
```

underline_thickness is the recommended underline weight in pixels.

[[Return to contents]](#Contents)

## underline_position
```v
fn (f &Font) underline_position(em_px f64) f64
```

underline_position is the recommended underline offset from the baseline, in pixels, positive downwards.

[[Return to contents]](#Contents)

## rasterize
```v
fn (f &Font) rasterize(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

rasterize renders a glyph. sub_x and sub_y select a quarter-pixel bin, so callers can round to 0, 0.25, 0.5 or 0.75 of a pixel. rasterize renders one glyph at em_px and returns its coverage in 8 bits, with the ink box placed relative to the pen on the baseline.

sub_x and sub_y are the subpixel offset of the pen, in **quarters of a pixel**: four is one whole pixel, and a whole pixel or more shifts the ink as far as it says. They are quarters rather than sixtieths because the rasteriser behind this counts a pixel in quarters, which keeps a glyph's cache key to four positions per pixel instead of sixty-four.

Passing sixtieths here is the mistake worth naming, because it is the other convention and the failure is not obviously a bad argument: sixtieths of a pixel read as quarters is sixteen times too far, so every glyph is drawn up to sixteen pixels from where the layout put it and a line of text comes out as overlapping ink. A glyph placed at x of 17.39 is drawn at 17 with sub_x of 2.

The bitmap's left is how far the ink reaches left of the pen and its top how far it reaches above the baseline, so the pixel the bitmap's own (0, 0) belongs at is (pen - left, baseline - top).

[[Return to contents]](#Contents)

## rasterize_affine
```v
fn (f &Font) rasterize_affine(gid u16, em_px f64, m raster.Affine) raster.GlyphBitmap
```

rasterize_affine renders a glyph under an arbitrary 2x3 affine transform (raster.Affine): rotate, shear, scale and translate ink without leaving the engine. The identity answers rasterize unchanged. The result is a plain coverage bitmap in y-down space; LCD masks, when wanted, are applied to it afterwards and stay axis-aligned.

[[Return to contents]](#Contents)

## num_cmap_subtables
```v
fn (f &Font) num_cmap_subtables() int
```

num_cmap_subtables reports how many character maps the font offers. More than one is normal; the highest-scoring Unicode subtable is used.

[[Return to contents]](#Contents)

## set_var_coords
```v
fn (mut f Font) set_var_coords(coords []f64) !
```

set_var_coords stores caller-chosen design coordinates on the face underneath, one per fvar axis in design units. It is the entry point that plays the FT_Set_Var_Design_Coordinates role: coordinates are kept, and instanced_glyph_points draws from them.

[[Return to contents]](#Contents)

## var_coords
```v
fn (f &Font) var_coords() []f64
```

var_coords answers the effective design coordinates: what the caller stored, or the fvar defaults when nothing was stored.

[[Return to contents]](#Contents)

## instanced_glyph_points
```v
fn (f &Font) instanced_glyph_points(gid u16) !font.InstancedOutline
```

instanced_glyph_points instances one glyph outline at the stored design coordinates through the fvar/gvar application in font.var: the default instance when the caller stored nothing, the chosen one once set_var_coords ran.

[[Return to contents]](#Contents)

## glyph_for
```v
fn (f &Font) glyph_for(cp rune, em_px f64) Glyph
```

glyph_for looks a codepoint up in one font and returns it with its advance at this em size.

A codepoint the font does not cover comes back as .notdef, which is the right answer for a single font and the wrong one for a whole line. That is what FontSet is for.

[[Return to contents]](#Contents)

## mark_glyph
```v
fn (f &Font) mark_glyph(cp rune, em_px f64) Glyph
```

mark_glyph returns a glyph for a combining mark. It has no advance, so it lands on the letter before it, and it is flagged so the layout pass draws it last.

[[Return to contents]](#Contents)

## glyph_variation_for
```v
fn (f &Font) glyph_variation_for(cp rune, selectors []rune, em_px f64) Glyph
```

glyph_variation_for looks a codepoint with variation selectors up in one font.

[[Return to contents]](#Contents)

## tables
```v
fn (f &Font) tables() []TableInfo
```

tables lists the font's tables, sorted by tag.

The directory carries no order of its own, and it is read into a map, so sorting here is what makes two reports of the same font comparable. A report that came out in a different order each time would be one nobody could read twice.

[[Return to contents]](#Contents)

## has_table
```v
fn (f &Font) has_table(tag string) bool
```

has_table reports whether the font carries a table with this tag.

This is the question "can this engine use the font's colouring", answered without trying to: COLR and CPAL are there, sbix and CBDT are there, and none of them is read. The engine draws outlines, so a colour table it cannot use is a fact about the font and not a promise about the output.

[[Return to contents]](#Contents)

## table_length
```v
fn (f &Font) table_length(tag string) int
```

table_length is how many bytes a table has, or zero when the font has no such table.

The zero is a choice worth naming. A table that is absent and a table that is empty mean different things to a font, so a caller asking for the length of a table it may not have needs to tell them apart, and `has_table` is how. Reporting minus one for absent would be tidier and would hide the difference from everyone who used the zero.

[[Return to contents]](#Contents)

## outlines
```v
fn (f &Font) outlines() string
```

outlines says which kind the font draws with: 'glyf' for TrueType outlines, 'CFF ' for PostScript outlines, 'CFF2' for variable PostScript outlines, and an empty string for neither, which is a font that draws nothing at all.

[[Return to contents]](#Contents)

## num_lookups
```v
fn (f &Font) num_lookups(table string) int
```

num_lookups says how many lookups a table has, or zero when the font has no such table.

The number is the lookup count in the table's own list, which is what a font's size is made of. It is not the number the engine did anything with: a lookup the engine did not read is counted here and nowhere else, which is exactly what makes the difference between a font that has a feature and a font this engine can use that feature from.

[[Return to contents]](#Contents)

## features
```v
fn (f &Font) features(table string) []string
```

features lists the feature tags a table offers, sorted.

This is a report about the table rather than about anything the engine does with it. A feature named under a script the engine never selects is still one the font offers, so it is listed. What the engine can reach with a feature is asked through `lookups_for`, which answers for one script at a time and says nothing when the answer is nothing.

The same tag under two scripts appears once. The count of tags is not the count of places a tag is named, and a font that names 'kern' under both arab and latn offers one kerning feature.

[[Return to contents]](#Contents)

## num_features
```v
fn (f &Font) num_features(table string) int
```

num_features says how many distinct feature tags a table offers, across every script and language it declares. It is `features(tag).len`, named on its own because a report line that had to spell the whole call out to count something would not get written.

[[Return to contents]](#Contents)

## scripts
```v
fn (f &Font) scripts(table string) []string
```

scripts lists the script tags a table declares, sorted.

This is the table's own list of scripts, which is not the same as the scripts the text in it needs. A font can declare 'arab' and carry nothing the engine can reach with it, which is Dubai's case for its mark attachment rules, and the difference between what is declared and what is usable is the reason to ask. A font that names DFLT rather than a real script tag is reported as naming DFLT.

[[Return to contents]](#Contents)

## cmap_counts
```v
fn (f &Font) cmap_counts() []int
```

cmap_counts says how many codepoints each of the font's cmap subtables maps, in the same order as `Font.num_cmap_subtables` counts subtables and `cmap_formats` lists their formats.

Every subtable is listed, including the ones the engine does not pick, because the engine picking one and a reader knowing that it picked are different questions. A font with one subtable of 94 mappings and another of 9472 is a font whose coverage depends on which one is read, and that is worth seeing.

The count is a walk of the codepoints rather than a field in the table, because no cmap format stores one: format 4 has a segment count and format 12 has a group count, and neither is the number of mappings. The walk covers the Basic Multilingual Plane, which is every mapping any font on this machine has. A font that maps something above it is counted short, which is stated here rather than left to be discovered by a count that did not add up.

[[Return to contents]](#Contents)

## cmap_formats
```v
fn (f &Font) cmap_formats() []int
```

cmap_formats lists the format number of each cmap subtable the engine parsed, in the same order as `cmap_counts`.

The format is the first field of a subtable and the count above it is not, so the two together say more than either: a format 4 with 94 mappings and a format 12 with 9472 are one font's coverage written twice, and a format 0 with 256 mappings is a byte table that no modern character is in.

[[Return to contents]](#Contents)

## cmap_table_formats
```v
fn (f &Font) cmap_table_formats() []int
```

cmap_table_formats lists the format of every cmap subtable in the font's own bytes, in directory order, including the ones the engine cannot parse.

cmap_formats lists what the engine reads; this lists what the font carries. A format here that parses to nothing is coverage the engine silently drops, which is what fontcheck reports. An empty list means the font has no cmap table at all rather than one the engine disliked.

[[Return to contents]](#Contents)

## feature_lookups
```v
fn (f &Font) feature_lookups(table string, script string, feature string) int
```

feature_lookups says how many lookups a script's feature names in a table, or zero when the script does not declare that feature.

This is the number that separates a font that offers a feature and implements it from a font that offers the name and leaves it empty. Both print the same feature tag, so a report that stops at the tag cannot tell them apart, and a caller chasing "the feature is there but nothing happens" needs to know which of the two they are looking at before they go looking anywhere else.

It counts the lookups for one script rather than for the whole table. The same feature under two scripts can have different lookup lists, and a sum over scripts would be a number about neither.

[[Return to contents]](#Contents)

## lookup_type_counts
```v
fn (f &Font) lookup_type_counts(table string) map[int]int
```

lookup_type_counts says how many lookups of each type a table holds, keyed by the type number.

This is the question behind every "can this engine use the font" answer. A font's lookup list holds every rule it implements, and the engine reads a subset of the kinds; a lookup of a kind it does not read is still in the list, still counted here, and does nothing when a feature reaches it. The difference between those two facts is invisible from the feature list alone, because a feature that names nothing reachable and a feature that names rules this engine skips look identical from outside.

Keyed by number rather than by name because the numbers are what the specification defines and what a caller comparing against another implementation will have. Type 5 in GSUB is ContextualSubst and type 6 is ChainingContextSubst, and the two are not the same rule at all: one matches a run and the other reads what is around it. A report that named them by their role in this engine would hide that.

[[Return to contents]](#Contents)

## glyph_class_counts
```v
fn (f &Font) glyph_class_counts() [5]int
```

glyph_class_counts counts the font's glyphs by what GDEF says each one is, in the order of `glyph_class_names`.

A font with no GDEF puts every glyph in "unclassified", which is what GDEF's absence means rather than a claim that the font has no bases and no marks: the table is where the classes come from, and without it there are none to count. The counts therefore add up to the glyph count either way, which is what makes a report of them worth printing.

[[Return to contents]](#Contents)

## is_variable
```v
fn (f &Font) is_variable() bool
```

is_variable says whether the font carries an `fvar` table, which is what makes it variable.

It does not say whether this engine reads one, and it does not: a variable font whose GPOS kerning has no variation index kerns identically at every weight, and the six variable fonts on this machine are all like that. So this is a fact about the font, and the engine's lack of variation support is a fact about the engine, and neither is dressed up as the other.

[[Return to contents]](#Contents)

## variable_axes
```v
fn (f &Font) variable_axes() []font.VariableAxis
```

variable_axes lists a variable font's axes, or nothing when the font is not variable.

The list is read from `fvar` whether or not this engine can act on a variation, because a caller laying out with a variable font wants to know it has axes before it draws. Finding out afterwards that the weight it asked for did nothing is worse than knowing in advance that nothing would happen, and this is the cheapest way to know.

An empty list here and an empty list from a font with no `fvar` are told apart by `is_variable`.

[[Return to contents]](#Contents)

## variable_instances
```v
fn (f &Font) variable_instances() []NamedInstance
```

variable_instances lists a variable font's named instances in fvar order.

The header is read here rather than through the axis reader, because the two answer different shapes: axes are the design space, instances are named points inside it. The axis records themselves are the same twenty-byte shape both readers use, and the coordinates below run in fvar axis order. A font with no `fvar` answers nothing, told apart from a variable font with no named instances by `is_variable`.

[[Return to contents]](#Contents)

## variable_instance_names
```v
fn (f &Font) variable_instance_names() []string
```

variable_instance_names lists just the names of a variable font's instances, in fvar order. A UI showing a weight menu reads this; one positioning the instances in the design space reads `variable_instances`.

[[Return to contents]](#Contents)

## has_math
```v
fn (f &Font) has_math() bool
```

has_math reports whether the font carries a MATH table: the Face half of the wiring, the way has_gsub reports substitution.

[[Return to contents]](#Contents)

## math_pass
```v
fn (f &Font) math_pass(enabled bool) ?MathPass
```

math_pass builds the opt-in MATH pass over this font's own MATH table and units per em: the Face half of the wiring, so a caller never parses the directory itself. None when the font carries no usable MATH table.

[[Return to contents]](#Contents)

## FontSet
```v
struct FontSet {
pub mut:
	// fonts is the chain, most preferred first.
	fonts []&Font
	// primary is the font to prefer for the script it was chosen for, or none for a flat chain.
	//
	// It sits outside fonts because it is not a fallback at all. In a flat chain the first font that
	// covers a character wins, which for two fonts that both cover Arabic means the Latin one always
	// does and the Arabic one never can. primary is consulted by script instead, so a character in the
	// chosen script reaches the chosen face even though a general font would also have covered it.
	primary ?&Font
	// general is the font that covers everything else, including the script of any character primary has
	// no glyph for.
	general ?&Font
}
```

FontSet is an ordered chain of fonts to look a codepoint up in.

Order is the whole meaning of the type. The first font is the wanted one, and the rest are progressively less likely, so a codepoint is taken from the earliest font that covers it. That is what lets one line hold Latin, Arabic and an emoji at once.

[[Return to contents]](#Contents)

## lookup_font
```v
fn (fs &FontSet) lookup_font(ctx &Context, cp rune) ?&Font
```

lookup_font returns the font that will be used for cp, or none when the chain cannot answer.

This is the decision new_script_font_set makes, exposed so a caller can ask it instead of guessing. A program that wants to label a run with the face it was drawn in has no other way to find out, and guessing from the FontSet's order would answer "the first font" to a question about "the first font that has this character in this script".

The script test is `Properties.is_arabic_script`, the same generated table the joining pass uses, so the set cannot disagree with the shaper about which characters are Arabic. A private range check here would be a second answer to that question and would drift from the first.

[[Return to contents]](#Contents)

## add
```v
fn (mut fs FontSet) add(f &Font)
```

add appends a font as the least preferred one, which is the usual order: the wanted font first, then the ones it is allowed to fall back to.

[[Return to contents]](#Contents)

## len
```v
fn (fs &FontSet) len() int
```

len is the number of fonts in the chain.

[[Return to contents]](#Contents)

## pick
```v
fn (fs &FontSet) pick(cp rune) ?&Font
```

pick returns the first font in the chain that really covers cp.

Falling back to the first font rather than reporting a miss matters: .notdef is how a font says "I have no letter for this", and drawing one is usually more useful than dropping the character, which would silently reflow the line.

none means the chain itself is empty, which is a wiring mistake rather than a missing character, so it is kept distinct.

[[Return to contents]](#Contents)

## pick_in
```v
fn (fs &FontSet) pick_in(ctx &Context, cp rune) ?&Font
```

pick_in resolves a codepoint to a font, consulting the script before the flat chain.

This is the lookup a per-script set needs and `pick` cannot serve, because `pick` has no way to ask what script a character is. It is kept separate rather than folded into `pick` with an optional context so that the flat chain's meaning stays one thing: first font that covers the character, in order.

For a flat set this is exactly `pick`, because a per-script set with no primary font falls through to the same walk. That is the property worth stating, since it is what lets a caller swap one for the other without changing anything else about the pipeline.

[[Return to contents]](#Contents)

## pick_script
```v
fn (fs &FontSet) pick_script(ctx &Context, cp rune, script string) ?&Font
```

pick_script resolves like pick_in but for a caller-known script tag rather than one read off the codepoint. A combining mark's own tag is Inherited, which no per-script set can route, so its caller passes the base letter's — the same answer mark_script reads off the base glyph for the anchor lookup. Anything else goes through pick_in, which reads the tag itself; the two agree whenever the tag is the codepoint's own.

[[Return to contents]](#Contents)

## glyph_in
```v
fn (fs &FontSet) glyph_in(ctx &Context, cp rune, em_px f64) Glyph
```

glyph_in is glyph through the script-aware lookup.

[[Return to contents]](#Contents)

## glyph_variation_in
```v
fn (fs &FontSet) glyph_variation_in(ctx &Context, cp rune, selectors []rune, em_px f64) Glyph
```

glyph_variation_in is glyph_in with variation selectors after the codepoint.

A chain has to answer a different question when there is a selector. Asking each font "do you have this codepoint" is not enough, because a font can cover the base and still have no opinion about the sequence — and then the right answer is the base's text presentation, which is a result rather than a miss. So a font that knows the sequence is asked first and takes it, and the chain falls through to the ordinary base lookup for every font that does not, including the first one.

The fallback chain is unchanged in shape: the selector does not add a stage, it changes which question the first stage asks.

[[Return to contents]](#Contents)

## glyph
```v
fn (fs &FontSet) glyph(cp rune, em_px f64) Glyph
```

glyph looks cp up through the chain and returns the glyph with the font that produced it.

[[Return to contents]](#Contents)

## mark_glyph_in
```v
fn (fs &FontSet) mark_glyph_in(ctx &Context, cp rune, em_px f64, script string) Glyph
```

mark_glyph_in is the mark's glyph through the script-aware lookup.

Marks ride the same chain as letters: a per-script set routes a mark to the font its script was given to. The flat `pick` cannot serve here, because a per-script set keeps its fonts in their own fields and `fonts` is empty, so `pick` reports a miss and every mark comes back gid zero with no font — which is what the mark_stack example drew before this took a context. A flat set ignores the context entirely, so this costs a flat chain nothing.

script is the mark's own shape.ShapedGlyph script, which the joining pass stamped with the base letter's: the codepoint alone answers Inherited, which no per-script set can route. A caller with no stamp passes '' and the tag is read off the codepoint, which is what every mark that is not Inherited answers anyway.

[[Return to contents]](#Contents)

## covers
```v
fn (fs &FontSet) covers(cp rune) bool
```

covers reports whether any font in the chain really has the codepoint. It is the question shaped_glyphs has to ask before it decides between a form and a base letter.

[[Return to contents]](#Contents)

## shaped_glyphs
```v
fn (fs &FontSet) shaped_glyphs(ctx &Context, sg ShapedGlyph, em_px f64) []Glyph
```

shaped_glyphs maps one shaped letter onto the glyphs that will draw it, which is one glyph in the usual case.

A font that carries the Unicode presentation forms answers for the form codepoint directly. Most modern Arabic fonts do not: they carry the base letters and put the four shapes in a GSUB table, so the form codepoint is .notdef in every font of the chain. Dubai on Windows is exactly such a font, and a line shaped against it would otherwise be nothing but .notdef boxes. So when no font has the form, the base letter is drawn and the font's own joining features pick the shaped variant of it, which happens over the whole run in substitute_glyphs rather than here.

A ligature is the one case that produces more than one glyph, because it stood for two letters and both have to be drawn. The lam keeps its own joins rather than the pair's: it joins the alef ahead of it, so with the pair joined behind it is medial, not final. Giving it the pair's final form starves the medial-masked joining lookups, and in Noto Nastaliq that is what keeps the rlig context for the .LA pair from ever forming. The alef connects backwards only when the lam did, so it takes a final form whenever the ligature joined to anything and an isolated one when the pair stood on its own.

ctx is here for one reason: a per-script FontSet has to ask which script a character is, and the answer comes from the pipeline's own generated tables rather than from a range check written a second time. A flat FontSet ignores it entirely, so this costs a flat chain nothing.

[[Return to contents]](#Contents)

## FormEntry
```v
struct FormEntry {
pub:
	cp    u32
	form  u16
	glyph u32
}
```

FormEntry is one presentation form of a single codepoint.

[[Return to contents]](#Contents)

## Glyph
```v
struct Glyph {
pub mut:
	// gid is the glyph index within font. Zero is .notdef.
	gid u16
	// advance is how far the pen moves past this glyph, in pixels. Zero for a mark.
	advance f64
	// x is the left edge of the glyph, in pixels from the start of the line.
	x f64
	// y is the offset of the baseline this glyph sits on, in pixels from the line's
	// baseline. It is zero until a later pass puts a glyph on another line.
	y f64
	// cluster is the index of the input character this glyph came from. A ligature
	// reports the first character it covers, so a caller can map a glyph back to the text
	// it came from and to a caret position. A character that a substitution split into
	// several glyphs has all of them reporting that same character, which is how a layout
	// pass knows to draw them all rather than only the first.
	cluster int
	// is_mark reports that this glyph is a combining mark: it is drawn at the position of
	// the letter before it and has no advance. Marks are drawn after the letters, so that
	// a mark lands on top of the letter it belongs to instead of under it.
	is_mark bool
	// form is the shape the joining pass chose for this letter. It is carried all the way
	// here because a font that keeps its Arabic shapes in a GSUB table is drawn from the
	// base letter, and picking the right variant of that base letter is what form decides.
	form font.JoiningForm
	// base_gid is the base letter's glyph when this glyph is a presentation form, and zero
	// otherwise. A mark attaches by anchor to a base letter, but anchors are written against
	// base glyphs — not against the presentation forms a cmap lookup returns. So a mark on a
	// presentation-form letter would find no anchor and stay at the pen. Recording the base
	// lets mark placement fall back to the base's anchor, which is where the font put it.
	base_gid u16
	// font is the font this glyph was found in, which is not necessarily the first in the
	// FontSet. It is none only when the chain was empty. The caller needs it to rasterise,
	// and the font carries the units the advance was scaled from.
	font ?&Font
	// rtl says the glyph belongs to a right-to-left run: the embedding level
	// of its isolating run sequence is odd. It is stamped per glyph where
	// runs are shaped, from the level of the letter itself, and every
	// transform after that copies the glyph whole, so the flag travels with
	// it untouched. Geometry reads it to tell a bidi seam — two runs
	// meeting — from a fusion inside one run, which cluster arithmetic
	// alone cannot do: reordering puts non-adjacent clusters next to each
	// other with either sign. A glyph built outside the pipeline reads as
	// left-to-right, which is what every such glyph was.
	rtl bool
}
```

Glyph is one drawable character at one place on a line, in pixels.

x is the left edge of the glyph's advance box and y the baseline offset, both relative to the start of the line. A mark shares the x of the letter it sits on and has no advance of its own, which is how two glyphs end up at the same place.

[[Return to contents]](#Contents)

## IndicConjunct
```v
struct IndicConjunct {
pub:
	start int
	end   int
}
```

IndicConjunct is a consonant, halant, consonant run: a half-open span of input indices the font fuses through its Indic features. The machine reports the span and leaves the fusion to the substitution pass.

[[Return to contents]](#Contents)

## IndicShaper
```v
struct IndicShaper {}
```

IndicShaper carries the Devanagari/Bengali defaults: the in-place shaping features that run without being asked, in specification order, for the same reason the joining features do. The repha and matra moves stay in the general machine above this registry: every syllable passes through them, and only the script-specific tails dispatch here.

[[Return to contents]](#Contents)

## claims
```v
fn (s IndicShaper) claims(cps []rune) bool
```

claims reports whether this shaper handles any character of the run: a Devanagari or Bengali block codepoint claims it for the Indic shaper.

[[Return to contents]](#Contents)

## default_features
```v
fn (s IndicShaper) default_features() []string
```

default_features are the Indic shaping features that run without being asked, in specification order, for the same reason the joining features do. Reph positioning (rphf) rides the reordering machine; pref stays caller-asked until a corpus word proves its order against HarfBuzz (no committed face fuses one by default).

[[Return to contents]](#Contents)

## pre_ccmp_features
```v
fn (s IndicShaper) pre_ccmp_features(extra []string) []string
```

pre_ccmp_features answers nothing: every Indic feature reads the ccmp compositions, so none runs ahead of them.

[[Return to contents]](#Contents)

## reorder_tail
```v
fn (s IndicShaper) reorder_tail(out []rune, map_ []int) ([]rune, []int)
```

reorder_tail is the identity: the repha and matra moves are the general machine's head, shared by every syllable, and Indic adds no script-specific tail move behind them.

[[Return to contents]](#Contents)

## split_run
```v
fn (s IndicShaper) split_run(cps []rune) ([]rune, []int)
```

split_run is the identity: Indic has no split vowels to decompose.

[[Return to contents]](#Contents)

## IndicSyllable
```v
struct IndicSyllable {
pub:
	start int
	end   int
}
```

IndicSyllable is one orthographic syllable: a half-open span of input indices, so syllables tile the run with no gaps and no overlap.

[[Return to contents]](#Contents)

## KhmerShaper
```v
struct KhmerShaper {}
```

KhmerShaper carries the Khmer below/above-base machinery: the coeng fusions (pref, blwf, pstf) with the pres-group behind them, the COENG+RO prepose, and the split-vowel decomposition. Every number below was measured against HarfBuzz when each half landed; the registry only moves the code, it changes no decision.

[[Return to contents]](#Contents)

## claims
```v
fn (s KhmerShaper) claims(cps []rune) bool
```

claims reports whether this shaper handles any character of the run: a Khmer block codepoint claims it for the Khmer shaper.

[[Return to contents]](#Contents)

## default_features
```v
fn (s KhmerShaper) default_features() []string
```

default_features are the Khmer shaping features that run without being asked, for the same reason the Indic ones do: a line whose coeng subscripts stay unfused is not the text. Each is a HarfBuzz default-on feature proven by toggling it off under uharfbuzz: -pref unfolds COENG+RO (0xdc), -blwf unfolds COENG+TA (0xcc) and -pstf unfolds COENG+KHO (0xba); -pres unfolds the preposed pair's low variant (SA+COENG+RO+COENG+TA draws 0xdc with -pres), -abvs unfolds RO+Nikahit to 0x69 and KA+Nikahit+Killer to three glyphs, -blws unfolds SA+COENG+RO+U to plain 0x73, -psts unfolds SA+17C4 to 0x86 and SA+YA to plain 0x7a, -abvf unfolds SA+OE to plain 0x79. pref runs first so it claims the preposed pair before the blwf chains see it; blwf and pstf are disjoint plain ligatures, so no order is owed between them; pres runs after both because its lookahead names the blwf subscript (neutered pres-before-blwf leaves the low variant unfolded, which is the order break-fix). abvs, blws, psts and abvf follow in specification order pres/abvs/blws/psts/abvf, the same order the Indic pres-group keeps.

[[Return to contents]](#Contents)

## pre_ccmp_features
```v
fn (s KhmerShaper) pre_ccmp_features(extra []string) []string
```

pre_ccmp_features answers nothing: every Khmer feature reads the ccmp compositions, so none runs ahead of them.

[[Return to contents]](#Contents)

## reorder_tail
```v
fn (s KhmerShaper) reorder_tail(out []rune, map_ []int) ([]rune, []int)
```

reorder_tail preposes each adjacent COENG+RO pair to its syllable front: HarfBuzz preposes the pair with or without the pref fusion behind it (the fusion then claims the pair through lookup 12), the way a reph moves for the Indic scripts. Only directly adjacent pairs move; a join control between them is unevidenced, and each pair keeps its order when several prepose at once.

[[Return to contents]](#Contents)

## split_run
```v
fn (s KhmerShaper) split_run(cps []rune) ([]rune, []int)
```

split_run decomposes the Khmer split vowels the way HarfBuzz shapes them: SRA OE 17BE, SRA YA 17BF, SRA IE 17C0 and SRA AU 17C4/17C5 draw as SRA E 17C1 before the base consonant plus the right part through the vowel's own GSUB rule, so a line without the split is missing a whole 288-unit glyph. The right part keeps working because the consonant and the vowel stay adjacent: the SRA E goes before the syllable's first consonant, never between the consonant and the vowel, which is the context the abvf and psts rules match. A syllable with no consonant keeps its vowel whole: with no base there is nowhere to anchor the halves, and HarfBuzz draws a dotted circle there that this engine does not insert. A run without the five vowels comes back identical with the identity map.

[[Return to contents]](#Contents)

## LigatureEntry
```v
struct LigatureEntry {
pub:
	first  u32
	second u32
	form   u16
	glyph  u32
}
```

LigatureEntry is one presentation form of a lam followed by an alef.

[[Return to contents]](#Contents)

## MathPass
```v
struct MathPass {
pub mut:
	table        font.MathTable
	units_per_em int
	enabled      bool
}
```

MathPass is an opt-in MATH layout pass over one font's MATH table.

enabled is the whole opt-in: a disabled pass answers every query with the unstretched value — the base glyph, zero correction — so a caller that builds one and never enables it gets plain text shaping with no math.

[[Return to contents]](#Contents)

## units
```v
fn (p &MathPass) units(c font.MathConstant) int
```

units returns one MATH constant in the units the table stores: a percentage for the two script scales, design units for the rest.

[[Return to contents]](#Contents)

## px
```v
fn (p &MathPass) px(c font.MathConstant, em_px f64) f64
```

px scales a design-unit constant to pixels at the given em size. The two script percentages are not design units and scale to their ratio instead — seventy percent is 0.7 at any size — which is why they do not go through the same multiplication.

[[Return to contents]](#Contents)

## italics_correction
```v
fn (p &MathPass) italics_correction(gid u16) int
```

italics_correction returns how far right of the glyph's right edge a superscript or limit sits, in design units. Zero with an enabled pass means the font names none for this glyph.

[[Return to contents]](#Contents)

## italics_px
```v
fn (p &MathPass) italics_px(gid u16, em_px f64) f64
```

italics_px is the italics correction in pixels at the given em size.

[[Return to contents]](#Contents)

## top_accent_attachment
```v
fn (p &MathPass) top_accent_attachment(gid u16) int
```

top_accent_attachment returns where a top accent centres over the glyph, measured from the glyph origin in design units. Zero means the font names none in its table — not that HarfBuzz answers zero. The reference synthesizes half the glyph's advance for anything uncovered (see top_accent_with_fallback and the Face convenience beside it); this stays the raw table read so a caller can tell named from synthesized.

[[Return to contents]](#Contents)

## top_accent_with_fallback
```v
fn (p &MathPass) top_accent_with_fallback(gid u16, advance_units int) int
```

top_accent_with_fallback answers the HarfBuzz value for a top accent: the table entry when gid is covered, else half of advance_units, the glyph's horizontal advance in design units. That fallback is the reference's documented and implemented rule — MathTopAccentAttachment's get_value in hb-ot-math-table.hh answers h_advance / 2 for anything the coverage misses, including fonts with no MATH table at all — and integer division truncates the way it does. A disabled pass answers zero for everything. advance_units comes from the caller, usually face.glyph_advance_units, because this pass never maps glyphs itself.

[[Return to contents]](#Contents)

## is_extended_shape
```v
fn (p &MathPass) is_extended_shape(gid u16) bool
```

is_extended_shape reports whether the glyph may be drawn larger by variant choice or assembly.

[[Return to contents]](#Contents)

## variants
```v
fn (p &MathPass) variants(gid u16, vertical bool) []font.MathVariant
```

variants lists the glyph's larger sizes along the stretch direction, in order starting with the base size. A disabled pass answers empty: no larger size is ever chosen for it.

[[Return to contents]](#Contents)

## select_variant
```v
fn (p &MathPass) select_variant(gid u16, target_units int, vertical bool) u16
```

select_variant picks the glyph that covers target_units along the stretch direction: the first variant reaching at least that far, or the largest when none does. With no variants — or a disabled pass — the answer is the base glyph, and the caller falls back to assembly or draws it as is.

[[Return to contents]](#Contents)

## select_variant_px
```v
fn (p &MathPass) select_variant_px(gid u16, target_px f64, vertical bool, em_px f64) u16
```

select_variant_px is select_variant with the target in pixels.

[[Return to contents]](#Contents)

## assembly
```v
fn (p &MathPass) assembly(gid u16, vertical bool) ?font.MathAssembly
```

assembly returns the glyph's part-built form for when no variant is tall enough, or none when the font names no assembly — or the pass is disabled, in which case nothing is ever part-built.

[[Return to contents]](#Contents)

## min_connector_overlap
```v
fn (p &MathPass) min_connector_overlap() int
```

min_connector_overlap returns how much two assembly parts overlap, in design units.

[[Return to contents]](#Contents)

## MyanmarShaper
```v
struct MyanmarShaper {}
```

MyanmarShaper carries the kinzi machinery: the abvs/blws defaults, the kinzi trio prepose, and the asked-blwf-before-ccmp carve-out. No run split: Myanmar has no split vowels, so split_run is the identity.

[[Return to contents]](#Contents)

## claims
```v
fn (s MyanmarShaper) claims(cps []rune) bool
```

claims reports whether this shaper handles any character of the run: a Myanmar block codepoint claims it for the Myanmar shaper.

[[Return to contents]](#Contents)

## default_features
```v
fn (s MyanmarShaper) default_features() []string
```

default_features are the Myanmar shaping features that run without being asked: a line whose kinzi stays unfolded is not the text. abvs is a HarfBuzz default-on feature proven by toggling it off under uharfbuzz: -abvs unfolds the kinzi trio NGA/ASAT/VIRAMA (lookup 52 fuses it to the kinzi mark) and the asat beside it. blws is default-on the same way: -blws unfolds a VIRAMA+DHA stack back to virama and DHA while -abvs, -blwf and -ccmp change nothing on it. abvs runs first because HarfBuzz orders it there: with abvs off, blws subjoins the surviving virama, and with abvs on the kinzi consumes it first. blwf stays caller-asked: its medial-dot rules fire on no corpus word, so the order they need is unproven.

[[Return to contents]](#Contents)

## pre_ccmp_features
```v
fn (s MyanmarShaper) pre_ccmp_features(extra []string) []string
```

pre_ccmp_features answers the asked blwf before ccmp: the medial-dot fusion consumes DOT BELOW whole, and ccmp splits DOT BELOW into spacing and dummy marks first, which starves the rule when blwf runs late. Asked early it fuses the way HarfBuzz fuses with +blwf. Default lines never reach it: blwf is not a Myanmar default, and an unasked tag names nothing, so the unfused answer does not move. A `-blwf` spelling names nothing either: only `blwf` and `+blwf` ask.

[[Return to contents]](#Contents)

## reorder_tail
```v
fn (s MyanmarShaper) reorder_tail(out []rune, map_ []int) ([]rune, []int)
```

reorder_tail preposes the consonant after a kinzi trio ahead of it: HarfBuzz preposes the base before the NGA/ASAT/VIRAMA trio it kinzis, and the abvs lookup then fuses the trio into the kinzi mark behind it (lookup 52: nga/asat/virama to kinzi). The trio opens on NGA or RA — KA with the same tail draws in place with a dotted circle for the dangling virama — and the preposed character has to be a consonant: a vowel sign after the trio draws after it, unevidenced for a prepose.

[[Return to contents]](#Contents)

## split_run
```v
fn (s MyanmarShaper) split_run(cps []rune) ([]rune, []int)
```

split_run is the identity: Myanmar has no split vowels to decompose.

[[Return to contents]](#Contents)

## NamedInstance
```v
struct NamedInstance {
pub:
	// name_id is the fvar record's subfamily name ID: the number the `name`
	// table was asked for, kept so a caller comparing against another reader
	// has the raw record as well as the resolved string.
	name_id int
	// name is the resolved string, or empty when the font names no entry for
	// the ID. The records carry only the number, so an empty name here is what
	// a dropped name-table join looks like.
	name string
	// coords holds one coordinate per axis, in the order `variable_axes`
	// reports them. A UI offering the instances as a list reads the name; one
	// offering them as positions reads these.
	coords []f64
}
```

NamedInstance is one named point in a variable font's design space: the name a UI shows, and where it sits along each axis.

[[Return to contents]](#Contents)

## Normalizer
```v
struct Normalizer {
pub:
	// decompositions is sorted by cp.
	decompositions []Decomposition
	// compositions is sorted by starter, then by second.
	compositions []Composition
	// nfd_no and nfc_no are the quick check sets: the characters that are never
	// already in the corresponding form. Sorted, non-overlapping ranges.
	nfd_no []ucd.CodeRange
	nfc_no []ucd.CodeRange
	props  ucd.Properties @[heap]
}
```

Normalizer holds the decoded normalization tables, and the Properties it needs the canonical combining class from. It is immutable once built, so one instance can be shared.

The Properties are held on the heap rather than by reference, because a reference field would have to be proven non-escaping at every assignment; the tables are small and a value copy is not worth worrying about.

[[Return to contents]](#Contents)

## check_tables
```v
fn (n &Normalizer) check_tables() string
```

check_tables verifies the invariants the binary searches rely on. A table that arrives unsorted or unterminated from a generator change would otherwise make every lookup quietly return the wrong answer, and the conformance run would report it as hundreds of unrelated failures.

[[Return to contents]](#Contents)

## is_nfd_qc_yes
```v
fn (n &Normalizer) is_nfd_qc_yes(cp rune) bool
```

is_nfd_qc_yes reports whether cp is already canonically decomposed, and so whether a string of such characters is already NFD.

[[Return to contents]](#Contents)

## is_nfc_qc_yes
```v
fn (n &Normalizer) is_nfc_qc_yes(cp rune) bool
```

is_nfc_qc_yes reports whether cp is already canonically composed.

[[Return to contents]](#Contents)

## is_normalized_nfd
```v
fn (n &Normalizer) is_normalized_nfd(cps []rune) bool
```

is_normalized_nfd reports whether cps is already in NFD, which the caller can use to skip the copy entirely.

[[Return to contents]](#Contents)

## is_normalized_nfc
```v
fn (n &Normalizer) is_normalized_nfc(cps []rune) bool
```

is_normalized_nfc reports whether cps is already in NFC.

[[Return to contents]](#Contents)

## nfd
```v
fn (n &Normalizer) nfd(cps []rune) []rune
```

nfd returns the canonically decomposed form of cps.

[[Return to contents]](#Contents)

## nfd_mapped
```v
fn (n &Normalizer) nfd_mapped(cps []rune) ([]rune, []int)
```

nfd_mapped decomposes and also says which input character each output character came from.

Decomposition changes the length of the text: a precomposed letter becomes two or three, and canonical reordering can move a mark ahead of the one it was written after. Both mean an index into the result is not an index into the input, and a caller that needs to trace a mark back to the character a reader typed has no way to do it from the decomposed text alone.

The mapping is one entry per output character, holding the input index it came from. A character that decomposes into several gives all of them its own index, and a reordered mark keeps the index it had, which is the whole point: the text the user wrote is the text a mark is reported against, however many combining characters the font draws it with.

[[Return to contents]](#Contents)

## reorder_mapped
```v
fn (n &Normalizer) reorder_mapped(mut out []rune, mut source []int)
```

reorder_mapped applies canonical reordering to a decomposed string and to the input indices beside it, moving both together.

Reordering the two separately cannot work, and the failure is quiet. A comparison that reads the combining class of the original character gets a different answer from one that reads the decomposed character, because one character can decompose into marks of several classes: a Vietnamese letter that decomposes into a base and two marks is a single input index, so the original character has no class to compare with at all. The classes that decide the order belong to the characters in the decomposed text, and the index has to travel with the character it belongs to.

[[Return to contents]](#Contents)

## insertion_sort_mapped
```v
fn (n &Normalizer) insertion_sort_mapped(mut run []rune, mut source []int)
```

insertion_sort_mapped sorts a run of non-starters by combining class, carrying each character's input index along with it.

The comparison is the one insertion_sort_marks makes, and it has to be the same one: stable, so that marks sharing a class keep the order they were written in. Sorting the two arrays in step is what keeps every index beside the character it names.

[[Return to contents]](#Contents)

## marks_out_of_order
```v
fn (n &Normalizer) marks_out_of_order(cps []rune) bool
```

marks_out_of_order reports whether any run of non-starters is not in combining class order, which is the one thing the NFD quick check cannot see.

[[Return to contents]](#Contents)

## nfc
```v
fn (n &Normalizer) nfc(cps []rune) []rune
```

nfc returns the canonically composed form of cps.

[[Return to contents]](#Contents)

## append_decomposed
```v
fn (n &Normalizer) append_decomposed(cp rune, depth int, mut out []rune)
```

append_decomposed appends the full canonical decomposition of cp to out.

[[Return to contents]](#Contents)

## find_decomposition
```v
fn (n &Normalizer) find_decomposition(cp u32) ?Decomposition
```

find_decomposition returns the canonical decomposition of cp, if the UCD has one.

[[Return to contents]](#Contents)

## reorder_canonical
```v
fn (n &Normalizer) reorder_canonical(mut cps []rune)
```

reorder_canonical sorts each run of non-starters by combining class, which is what makes a decomposition canonical rather than merely complete.

The rule from UAX#15 is about every maximal run of non-starters, including one at the very start of the string: a leading run sorts as a unit, and only a starter in front of it would hold it in place. Within a run the marks sort by class, and the sort is stable, so marks that share a class keep the order they arrived in.

[[Return to contents]](#Contents)

## insertion_sort_marks
```v
fn (n &Normalizer) insertion_sort_marks(mut run []rune)
```

insertion_sort_marks sorts a run of non-starters by combining class. Insertion rather than a general sort because the runs are short, almost always one or two marks, and because it is stable without extra work.

[[Return to contents]](#Contents)

## compose_canonical
```v
fn (n &Normalizer) compose_canonical(cps []rune) []rune
```

compose_canonical composes a canonically decomposed string as far as it can go.

This is the algorithm UAX#15 specifies. It carries the position of the last starter and the combining class of the last character it emitted, and tries to compose each following character onto the starter.

The rule that decides whether a character is blocked from the starter is the whole subtlety: a character is blocked when something between them has a combining class greater than or equal to its own, because that intervening mark is what the starter would have had to combine with first. A character with class zero is never blocked, and neither is anything that follows a class zero directly.

[[Return to contents]](#Contents)

## try_compose
```v
fn (n &Normalizer) try_compose(starter rune, second rune) rune
```

try_compose returns the composite a starter and a following character make, or 0 when the pair does not compose. Hangul is handled arithmetically, before the table, because the table has no entry for it.

[[Return to contents]](#Contents)

## find_composition
```v
fn (n &Normalizer) find_composition(starter u32, second u32) u32
```

find_composition returns the composite a starter and a following character make, or
0. The table is sorted by starter then second, so the starter is bisected and its
run walked.

[[Return to contents]](#Contents)

## ShapedGlyph
```v
struct ShapedGlyph {
pub:
	// cps is the presentation form, or the base character when the UCD has no
	// presentation form for this shape. It is one codepoint, except for a lam-alef
	// ligature.
	cps []rune
	// base is the character or characters cps was made from, unchanged. It is what the
	// font layer draws when no font carries cps, which is the usual case for a font that
	// keeps its shapes in a GSUB table rather than in the cmap.
	base []rune
	// form is the shape the joining algorithm chose. It is meaningful even when neither
	// cps nor base can be drawn as itself, because a caller driving a font's positional
	// feature table needs to know the shape rather than the codepoint.
	form font.JoiningForm
	// script is the script tag of the letter, which is what selects the script a font
	// resolves its positional features under. A font may offer 'fina' for more than one
	// script, and the rules differ.
	script string
pub mut:
	// start and end index the run of input characters this glyph covers, which is more
	// than one for a lam-alef ligature.
	start int
	end   int
	// is_mark marks a combining mark. A mark is drawn at the position of the letter it
	// follows and adds no advance of its own, so the layout pass has to know which
	// glyphs to place without moving the pen and to draw last so they land on top.
	is_mark bool
	// selectors are the variation selectors written immediately after this glyph's character, in
	// order. They are not glyphs and are never drawn; they are carried because the font lookup that
	// follows needs them, and because there is nowhere else for them to be.
	//
	// They used to be dropped here. A variation selector has combining class zero and joining type
	// Transparent, which is exactly the shape of an invisible format character, so attach_marks
	// treated it as one and gave it no glyph. That is right for a ZWNJ and wrong for U+FE0F, which
	// changes which glyph the character in front of it draws as: a heart with the selector draws as
	// an emoji and without it draws as text, and the two are different glyphs with different
	// outlines and usually different widths.
	selectors []rune
}
```

ShapedGlyph is one letter after joining, and the characters it stands for.

The fields split into two groups because they are written at two different times. What the letter is — its codepoints, its shape, its script — is decided before the glyph exists and is read-only afterwards. What the engine learns while walking the run, which includes where the letter starts and whether a selector followed it, is filled in afterwards and is mutable so that it can be.

[[Return to contents]](#Contents)

## ShapedRun
```v
struct ShapedRun {
pub mut:
	glyphs []ShapedGlyph
}
```

ShapedRun is a whole run of text after joining, in logical order. Reordering it is the bidirectional pass's job, not this one's.

[[Return to contents]](#Contents)

## Shaper
```v
struct Shaper {
pub:
	// forms maps a base codepoint and a shape to a presentation form, sorted by
	// codepoint then shape.
	forms []FormEntry
	// ligatures maps a lam and an alef to a ligature form, sorted by the pair then the
	// shape.
	ligatures []LigatureEntry
}
```

Shaper holds the presentation form tables. Like the normalizer it is immutable once built and shared.

[[Return to contents]](#Contents)

## shape_arabic
```v
fn (s &Shaper) shape_arabic(p &ucd.Properties, cps []rune) ShapedRun
```

shape_arabic runs the joining algorithm over a run of text in logical order and returns the shaped glyphs in the same order. Reordering the result is the bidirectional pass's job, not this one's.

The text is expected to be canonically decomposed first: the algorithm keys on joining types, and a precomposed character is a different codepoint with a different one.

[[Return to contents]](#Contents)

## find_form
```v
fn (s &Shaper) find_form(cp rune, form u16) u32
```

find_form returns the presentation form of a base in a shape, or 0 when there is none.

[[Return to contents]](#Contents)

## find_ligature
```v
fn (s &Shaper) find_ligature(first u32, second u32, form u16) u32
```

find_ligature returns the ligature form of a lam and an alef, or 0 when there is none.

[[Return to contents]](#Contents)

## TableInfo
```v
struct TableInfo {
pub:
	// tag is the four character tag, which is not always four characters: 'OS/2' is three with a slash,
	// and the last table's tag is padded with a space rather than shortened.
	tag string
	// offset is where the table's bytes begin in the file. In a collection that is inside the file of the
	// whole collection rather than of the member, which is what a caller slicing the file wants.
	offset int
	// length is how many bytes the table has. A table's bytes are padded to a four byte boundary in the
	// file, and this counts the bytes rather than the padding.
	length int
}
```

TableInfo is one table a font carries: its tag, where it is, and how long it is.

[[Return to contents]](#Contents)

## TibetanShaper
```v
struct TibetanShaper {}
```

TibetanShaper carries the Tibetan stacking defaults. Unlike the Indic scripts, Tibetan has no Left or Visual_Order_Left vowel signs in the UCD positional table, so the general matra/repha machine performs an identity reorder and the stacks are composed entirely by GSUB (abvs/blws) and placed by GPOS (abvm/blwm/mkmk). HarfBuzz pins on the committed OFL face show abvs and blws default-on: -blws unfolds བཀྲ to its base and plain subjoined letter at zero offset, and -abvs turns the narrow vowel of གྱི back to its wide form. ccmp and locl are already handled by the general pipeline, so only the two stacking features are named here.

[[Return to contents]](#Contents)

## claims
```v
fn (s TibetanShaper) claims(cps []rune) bool
```

claims reports whether the run holds a Tibetan codepoint.

[[Return to contents]](#Contents)

## default_features
```v
fn (s TibetanShaper) default_features() []string
```

default_features answers the two stacking features HarfBuzz proves default-on; ccmp and locl are already run by the general pipeline.

[[Return to contents]](#Contents)

## pre_ccmp_features
```v
fn (s TibetanShaper) pre_ccmp_features(extra []string) []string
```

pre_ccmp_features answers nothing: every Tibetan feature reads the ccmp compositions, so none runs ahead of them.

[[Return to contents]](#Contents)

## reorder_tail
```v
fn (s TibetanShaper) reorder_tail(out []rune, map_ []int) ([]rune, []int)
```

reorder_tail is the identity: the UCD positional table has no Left vowel for Tibetan, so the general machine performs no matra move.

[[Return to contents]](#Contents)

## split_run
```v
fn (s TibetanShaper) split_run(cps []rune) ([]rune, []int)
```

split_run is the identity: Tibetan has no split vowels to decompose.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 18 Dec 2026 13:32:11
