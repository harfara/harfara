# module font


## Contents
- [Constants](#Constants)
- [alternate_lookup](#alternate_lookup)
- [apply_cursive](#apply_cursive)
- [apply_ift_patches](#apply_ift_patches)
- [apply_patches](#apply_patches)
- [ascii_lower](#ascii_lower)
- [attach_colr_clip](#attach_colr_clip)
- [build_cff_table](#build_cff_table)
- [build_cmap4](#build_cmap4)
- [build_colr_v1](#build_colr_v1)
- [build_colr_v1_clip](#build_colr_v1_clip)
- [build_colr_v1_paint](#build_colr_v1_paint)
- [build_cpal_v0](#build_cpal_v0)
- [build_empty_glyf_loca](#build_empty_glyf_loca)
- [build_fvar](#build_fvar)
- [build_glyf_loca](#build_glyf_loca)
- [build_gvar](#build_gvar)
- [build_head](#build_head)
- [build_hhea](#build_hhea)
- [build_hmtx](#build_hmtx)
- [build_maxp](#build_maxp)
- [build_maxp_05](#build_maxp_05)
- [build_name_minimal](#build_name_minimal)
- [build_name_with_extras](#build_name_with_extras)
- [bytecode_hint_reason](#bytecode_hint_reason)
- [bytecode_refusal_reason](#bytecode_refusal_reason)
- [cff2_to_gvar](#cff2_to_gvar)
- [cff_dict_int](#cff_dict_int)
- [cff_subr_bias](#cff_subr_bias)
- [cff_to_glyf](#cff_to_glyf)
- [cff_write_index](#cff_write_index)
- [class_def_at](#class_def_at)
- [clip_color_bitmap](#clip_color_bitmap)
- [clip_static](#clip_static)
- [clip_var](#clip_var)
- [cmap_format_readable](#cmap_format_readable)
- [codepoint_for](#codepoint_for)
- [colr_v1_colr_glyph](#colr_v1_colr_glyph)
- [colr_v1_glyph](#colr_v1_glyph)
- [colr_v1_layers](#colr_v1_layers)
- [colr_v1_solid](#colr_v1_solid)
- [compile_fea](#compile_fea)
- [compile_fea_contextpos](#compile_fea_contextpos)
- [coverage_glyph_at](#coverage_glyph_at)
- [coverage_index](#coverage_index)
- [covered_count](#covered_count)
- [cp_colr_glyph](#cp_colr_glyph)
- [cp_delta](#cp_delta)
- [cp_glyph](#cp_glyph)
- [cp_layers](#cp_layers)
- [cp_linear](#cp_linear)
- [cp_radial](#cp_radial)
- [cp_render_node](#cp_render_node)
- [cp_scalar](#cp_scalar)
- [cp_solid](#cp_solid)
- [cp_sweep](#cp_sweep)
- [cp_transform](#cp_transform)
- [cp_var_linear](#cp_var_linear)
- [cp_var_radial](#cp_var_radial)
- [cp_var_solid](#cp_var_solid)
- [cp_var_sweep](#cp_var_sweep)
- [cq_curve_to_quad](#cq_curve_to_quad)
- [cubic_to_quad](#cubic_to_quad)
- [cursive_record_plausible](#cursive_record_plausible)
- [cvar_delta](#cvar_delta)
- [cvar_parse](#cvar_parse)
- [default_auto_hint_options](#default_auto_hint_options)
- [default_bytecode_options](#default_bytecode_options)
- [disabled_bytecode_options](#disabled_bytecode_options)
- [edit_at](#edit_at)
- [edits_preserve_matching](#edits_preserve_matching)
- [eff_at_or_after](#eff_at_or_after)
- [embedded_bitmap](#embedded_bitmap)
- [encode_charstring](#encode_charstring)
- [feature_tag_for](#feature_tag_for)
- [font_has_hint_bytecode](#font_has_hint_bytecode)
- [glyf_to_cff](#glyf_to_cff)
- [glyph_index_for](#glyph_index_for)
- [glyph_index_variation_for](#glyph_index_variation_for)
- [gvar_f2dot14](#gvar_f2dot14)
- [has_chain_classes](#has_chain_classes)
- [has_chain_glyphs](#has_chain_glyphs)
- [has_chain_rules](#has_chain_rules)
- [has_context_rules](#has_context_rules)
- [has_variation_sequence](#has_variation_sequence)
- [hvar_adv_var_idx](#hvar_adv_var_idx)
- [hvar_advance_delta](#hvar_advance_delta)
- [hvar_lsb_delta](#hvar_lsb_delta)
- [hvar_lsb_var_idx](#hvar_lsb_var_idx)
- [hvar_ot_round](#hvar_ot_round)
- [hvar_parse](#hvar_parse)
- [hvar_rsb_delta](#hvar_rsb_delta)
- [hvar_rsb_var_idx](#hvar_rsb_var_idx)
- [hvar_store_delta](#hvar_store_delta)
- [hvar_var_store_end](#hvar_var_store_end)
- [ift_header_from_font](#ift_header_from_font)
- [ift_patches_from_font](#ift_patches_from_font)
- [imax](#imax)
- [imin](#imin)
- [instantiate_partial](#instantiate_partial)
- [instantiate_static](#instantiate_static)
- [interpret_bytecode](#interpret_bytecode)
- [is_percent_constant](#is_percent_constant)
- [is_woff](#is_woff)
- [is_woff2](#is_woff2)
- [langsys_features](#langsys_features)
- [langsys_features_at](#langsys_features_at)
- [longest_ligature_of](#longest_ligature_of)
- [lookup_kind_of](#lookup_kind_of)
- [lookup_substitutes](#lookup_substitutes)
- [match_chain_position](#match_chain_position)
- [match_class_chain_rule](#match_class_chain_rule)
- [match_class_rule](#match_class_rule)
- [match_glyph_chain_rule](#match_glyph_chain_rule)
- [match_glyph_rule](#match_glyph_rule)
- [maybe_woff_to_sfnt](#maybe_woff_to_sfnt)
- [multiple_lookup](#multiple_lookup)
- [mvar_delta](#mvar_delta)
- [mvar_parse](#mvar_parse)
- [new_builder](#new_builder)
- [new_face](#new_face)
- [new_gdef](#new_gdef)
- [new_gpos](#new_gpos)
- [new_gsub](#new_gsub)
- [new_kern](#new_kern)
- [new_reader](#new_reader)
- [new_shaper](#new_shaper)
- [no_snap_auto_hint_options](#no_snap_auto_hint_options)
- [no_stem_snap_auto_hint_options](#no_stem_snap_auto_hint_options)
- [one_at](#one_at)
- [opcode_name](#opcode_name)
- [ot_lang_tag](#ot_lang_tag)
- [ot_script_tag](#ot_script_tag)
- [pair_value_size](#pair_value_size)
- [parse_alternate_subst](#parse_alternate_subst)
- [parse_anchor](#parse_anchor)
- [parse_anchor_at](#parse_anchor_at)
- [parse_cff](#parse_cff)
- [parse_cff2](#parse_cff2)
- [parse_cff2_from_sfnt](#parse_cff2_from_sfnt)
- [parse_cff_from_sfnt](#parse_cff_from_sfnt)
- [parse_chain1](#parse_chain1)
- [parse_chain2](#parse_chain2)
- [parse_chain3](#parse_chain3)
- [parse_chain_class](#parse_chain_class)
- [parse_chain_class_rule](#parse_chain_class_rule)
- [parse_chain_glyph](#parse_chain_glyph)
- [parse_chain_glyph_rule](#parse_chain_glyph_rule)
- [parse_chain_position](#parse_chain_position)
- [parse_chain_records](#parse_chain_records)
- [parse_class_chain_rule](#parse_class_chain_rule)
- [parse_class_def](#parse_class_def)
- [parse_cmap](#parse_cmap)
- [parse_colr](#parse_colr)
- [parse_colr_clip](#parse_colr_clip)
- [parse_colr_paints](#parse_colr_paints)
- [parse_context1](#parse_context1)
- [parse_context2](#parse_context2)
- [parse_context3](#parse_context3)
- [parse_context_class_rule](#parse_context_class_rule)
- [parse_context_rule](#parse_context_rule)
- [parse_coverage](#parse_coverage)
- [parse_cpal](#parse_cpal)
- [parse_cursive](#parse_cursive)
- [parse_eblc](#parse_eblc)
- [parse_features](#parse_features)
- [parse_glyph_chain_rule](#parse_glyph_chain_rule)
- [parse_gpos_lookups](#parse_gpos_lookups)
- [parse_graphite](#parse_graphite)
- [parse_graphite_tables](#parse_graphite_tables)
- [parse_ligature](#parse_ligature)
- [parse_ligature_subst](#parse_ligature_subst)
- [parse_lookups](#parse_lookups)
- [parse_mark_glyph_sets](#parse_mark_glyph_sets)
- [parse_mark_to_base](#parse_mark_to_base)
- [parse_mark_to_ligature](#parse_mark_to_ligature)
- [parse_math_table](#parse_math_table)
- [parse_multiple_subst](#parse_multiple_subst)
- [parse_pair_pos](#parse_pair_pos)
- [parse_pair_set](#parse_pair_set)
- [parse_sbix](#parse_sbix)
- [parse_script_langs](#parse_script_langs)
- [parse_scripts](#parse_scripts)
- [parse_sfnt](#parse_sfnt)
- [parse_sfnt_at](#parse_sfnt_at)
- [parse_single_position](#parse_single_position)
- [parse_single_subst](#parse_single_subst)
- [placement_of](#placement_of)
- [png_box](#png_box)
- [quad_to_cubic](#quad_to_cubic)
- [raw_cmap_formats](#raw_cmap_formats)
- [read_coverages](#read_coverages)
- [read_device](#read_device)
- [read_ift_header](#read_ift_header)
- [read_iftp](#read_iftp)
- [read_pair_value](#read_pair_value)
- [resolve_clip_box](#resolve_clip_box)
- [resolve_gpos_subtable](#resolve_gpos_subtable)
- [resolve_subtable](#resolve_subtable)
- [single_lookup](#single_lookup)
- [spans_pair](#spans_pair)
- [spans_run](#spans_run)
- [spans_span](#spans_span)
- [splice](#splice)
- [textfont_dump](#textfont_dump)
- [textfont_load](#textfont_load)
- [var_apply_avar](#var_apply_avar)
- [var_apply_deltas](#var_apply_deltas)
- [var_blend_coords](#var_blend_coords)
- [var_divfix](#var_divfix)
- [var_fixed_to_int](#var_fixed_to_int)
- [var_gvar_deltas](#var_gvar_deltas)
- [var_instance_glyph](#var_instance_glyph)
- [var_instance_glyph_blended](#var_instance_glyph_blended)
- [var_loca_range](#var_loca_range)
- [var_mulfix](#var_mulfix)
- [var_normalize_coords](#var_normalize_coords)
- [var_ot_round](#var_ot_round)
- [var_read_avar](#var_read_avar)
- [var_read_glyph_points](#var_read_glyph_points)
- [var_scalar_fixed](#var_scalar_fixed)
- [woff2_rebuild_glyf_loca](#woff2_rebuild_glyf_loca)
- [woff2_rebuild_hmtx](#woff2_rebuild_hmtx)
- [woff2_to_sfnt](#woff2_to_sfnt)
- [woff2_write](#woff2_write)
- [woff_to_sfnt](#woff_to_sfnt)
- [write_ift_header](#write_ift_header)
- [write_iftp](#write_iftp)
- [write_simple_glyph](#write_simple_glyph)
- [AutoHintKind.from](#AutoHintKind.from)
- [CffOpKind.from](#CffOpKind.from)
- [ColrV1PaintKind.from](#ColrV1PaintKind.from)
- [CpKind.from](#CpKind.from)
- [HintMode.from](#HintMode.from)
- [JoiningForm.from](#JoiningForm.from)
- [MathConstant.from](#MathConstant.from)
- [AutoHintKind](#AutoHintKind)
- [CffOpKind](#CffOpKind)
- [ColrV1PaintKind](#ColrV1PaintKind)
- [CpKind](#CpKind)
- [HintMode](#HintMode)
- [JoiningForm](#JoiningForm)
- [MathConstant](#MathConstant)
- [AlternateSubst](#AlternateSubst)
- [Anchor](#Anchor)
- [AutoHintLevel](#AutoHintLevel)
- [AutoHintOptions](#AutoHintOptions)
- [AutoHintStem](#AutoHintStem)
- [AutoHintedOutline](#AutoHintedOutline)
  - [is_empty](#is_empty)
  - [n_points](#n_points)
  - [n_contours](#n_contours)
  - [bounds](#bounds)
- [AvarSegment](#AvarSegment)
- [AxisLimit](#AxisLimit)
- [Builder](#Builder)
  - [set](#set)
  - [build](#build)
- [BytecodeOptions](#BytecodeOptions)
- [BytecodeOutline](#BytecodeOutline)
  - [bounds](#bounds)
- [Cff](#Cff)
  - [charstring_range](#charstring_range)
  - [charstring_raw](#charstring_raw)
  - [outline](#outline)
- [Cff2](#Cff2)
  - [outline](#outline)
  - [outline_instanced](#outline_instanced)
- [CffOp](#CffOp)
- [CffOutline](#CffOutline)
  - [count_kind](#count_kind)
- [ChainApplication](#ChainApplication)
- [ChainClass2](#ChainClass2)
- [ChainClassRule](#ChainClassRule)
- [ChainClassSub2](#ChainClassSub2)
- [ChainContext3](#ChainContext3)
- [ChainGlyph1](#ChainGlyph1)
- [ChainGlyphRule](#ChainGlyphRule)
- [ChainGlyphSub1](#ChainGlyphSub1)
- [ChainMatch](#ChainMatch)
- [ChainMatchPositions](#ChainMatchPositions)
- [ChainPosition](#ChainPosition)
- [ChainRecord](#ChainRecord)
- [ChainRecords](#ChainRecords)
- [ClassChainRule](#ClassChainRule)
- [ClassDef](#ClassDef)
  - [class_of](#class_of)
- [ClassRangeEntry](#ClassRangeEntry)
- [ClipBox](#ClipBox)
- [ClipList](#ClipList)
  - [num_boxes](#num_boxes)
  - [box_for](#box_for)
- [ClipSpec](#ClipSpec)
- [Cmap](#Cmap)
  - [lookup_glyph](#lookup_glyph)
  - [mapped_count](#mapped_count)
- [CmapGroup](#CmapGroup)
- [CmapMapping](#CmapMapping)
- [Colr](#Colr)
  - [layers_for](#layers_for)
  - [is_color_glyph](#is_color_glyph)
- [ColrBase](#ColrBase)
- [ColrLayer](#ColrLayer)
- [ColrV1Base](#ColrV1Base)
- [ColrV1Node](#ColrV1Node)
- [ColrV1Paint](#ColrV1Paint)
- [ContextClass2](#ContextClass2)
- [ContextClassRule](#ContextClassRule)
- [ContextRecord](#ContextRecord)
- [ContextRule](#ContextRule)
- [CoverageList](#CoverageList)
- [CoverageRange](#CoverageRange)
- [CpAffine](#CpAffine)
- [CpBase](#CpBase)
- [CpColr](#CpColr)
- [CpLine](#CpLine)
- [CpNode](#CpNode)
- [CpPaint](#CpPaint)
- [CpRenderContext](#CpRenderContext)
- [CpStop](#CpStop)
- [CpVariation](#CpVariation)
- [Cpal](#Cpal)
  - [num_palettes](#num_palettes)
  - [num_entries](#num_entries)
  - [color](#color)
- [CpalColor](#CpalColor)
- [CqVec](#CqVec)
- [Cursive](#Cursive)
  - [offset_for](#offset_for)
- [CursiveAnchors](#CursiveAnchors)
- [CursiveGlyph](#CursiveGlyph)
- [CursiveStep](#CursiveStep)
- [CvarTable](#CvarTable)
- [CvarTuple](#CvarTuple)
- [Device](#Device)
  - [delta_at](#delta_at)
- [Eblc](#Eblc)
  - [num_strikes](#num_strikes)
  - [strike_for](#strike_for)
- [Edit](#Edit)
- [EditSpan](#EditSpan)
- [EmbeddedBitmap](#EmbeddedBitmap)
  - [is_empty](#is_empty)
  - [to_box](#to_box)
  - [to_bitmap](#to_bitmap)
- [EntryExit](#EntryExit)
- [Face](#Face)
  - [autohint_fit](#autohint_fit)
  - [autohint_box](#autohint_box)
  - [autohint_rasterize](#autohint_rasterize)
  - [bytecode_outline](#bytecode_outline)
  - [bytecode_hinted_box](#bytecode_hinted_box)
  - [bytecode_hinted_rasterize](#bytecode_hinted_rasterize)
  - [cff2_box](#cff2_box)
  - [cff2_bitmap](#cff2_bitmap)
  - [cff2_render_into](#cff2_render_into)
  - [has_colr](#has_colr)
  - [has_cpal](#has_cpal)
  - [has_cblc](#has_cblc)
  - [has_cbdt](#has_cbdt)
  - [has_eblc](#has_eblc)
  - [has_ebdt](#has_ebdt)
  - [has_sbix](#has_sbix)
  - [has_svg](#has_svg)
  - [has_color](#has_color)
  - [colr_layers](#colr_layers)
  - [layer_color](#layer_color)
  - [render_colr_v1](#render_colr_v1)
  - [color_box](#color_box)
  - [render_color](#render_color)
  - [embedded_bitmap](#embedded_bitmap)
  - [embedded_box](#embedded_box)
  - [render_embedded](#render_embedded)
  - [sbix_glyph](#sbix_glyph)
  - [sbix_box](#sbix_box)
  - [sbix_pixels](#sbix_pixels)
  - [check_svg](#check_svg)
  - [render_colr_v1_clipped](#render_colr_v1_clipped)
  - [render_colr_v1_paint](#render_colr_v1_paint)
  - [read_head](#read_head)
  - [read_hhea_maxp](#read_hhea_maxp)
  - [read_hmtx](#read_hmtx)
  - [read_vhea](#read_vhea)
  - [read_vmtx](#read_vmtx)
  - [read_vorg](#read_vorg)
  - [read_os2](#read_os2)
  - [read_post](#read_post)
  - [read_variable_axes](#read_variable_axes)
  - [is_cff2](#is_cff2)
  - [glyph_index](#glyph_index)
  - [has_glyph](#has_glyph)
  - [codepoint_for](#codepoint_for)
  - [glyph_index_variation](#glyph_index_variation)
  - [has_variation_sequence](#has_variation_sequence)
  - [glyph_advance_units](#glyph_advance_units)
  - [glyph_lsb](#glyph_lsb)
  - [has_vertical_metrics](#has_vertical_metrics)
  - [vertical_advance_units](#vertical_advance_units)
  - [vertical_tsb](#vertical_tsb)
  - [vertical_origin_units](#vertical_origin_units)
  - [scale](#scale)
  - [glyph_advance](#glyph_advance)
  - [vmetrics](#vmetrics)
  - [line_height](#line_height)
  - [ascent](#ascent)
  - [descent](#descent)
  - [set_var_coords](#set_var_coords)
  - [var_coords](#var_coords)
  - [instanced_glyph_points](#instanced_glyph_points)
  - [glyph_outline](#glyph_outline)
  - [glyf_box](#glyf_box)
  - [cff1_box](#cff1_box)
  - [glyf_bitmap](#glyf_bitmap)
  - [cff1_bitmap](#cff1_bitmap)
  - [glyf_render_into](#glyf_render_into)
  - [cff1_render_into](#cff1_render_into)
  - [render_into](#render_into)
  - [rasterize_glyph](#rasterize_glyph)
  - [box_only](#box_only)
  - [affine_box](#affine_box)
  - [rasterize_affine](#rasterize_affine)
  - [affine_render_into](#affine_render_into)
  - [autohint_outline](#autohint_outline)
  - [hinted_box](#hinted_box)
  - [hinted_rasterize](#hinted_rasterize)
  - [var_instanced_box](#var_instanced_box)
  - [var_instanced_bitmap](#var_instanced_bitmap)
  - [var_render_into](#var_render_into)
- [FeaResult](#FeaResult)
- [Feature](#Feature)
- [Gdef](#Gdef)
  - [glyph_class](#glyph_class)
  - [is_mark](#is_mark)
  - [mark_class](#mark_class)
  - [is_base](#is_base)
  - [is_ligature](#is_ligature)
  - [is_base_or_component](#is_base_or_component)
  - [in_mark_set](#in_mark_set)
- [GlyfOutline](#GlyfOutline)
  - [n_points](#n_points)
  - [n_contours](#n_contours)
- [GlyphChainRule](#GlyphChainRule)
- [GlyphMetrics](#GlyphMetrics)
- [Gpos](#Gpos)
  - [cursive_step](#cursive_step)
  - [cursive_steps](#cursive_steps)
  - [mark_feature_lookups_for](#mark_feature_lookups_for)
  - [has_mark_attachment](#has_mark_attachment)
  - [feature_tags](#feature_tags)
  - [script_tags](#script_tags)
  - [lookups_for](#lookups_for)
  - [lookups_for_lang](#lookups_for_lang)
  - [contextual_for](#contextual_for)
  - [has_contextual_positioning](#has_contextual_positioning)
  - [apply_pos_records](#apply_pos_records)
  - [context_offset](#context_offset)
  - [kern_chain_offsets](#kern_chain_offsets)
  - [apply_contextual](#apply_contextual)
  - [match_chain_class_at](#match_chain_class_at)
  - [match_chain_glyph_at](#match_chain_glyph_at)
  - [cursive_anchors](#cursive_anchors)
  - [covers_mark](#covers_mark)
  - [mark_offset](#mark_offset)
  - [mark_offset_in](#mark_offset_in)
  - [mark_offset_on](#mark_offset_on)
  - [has_mark_to_ligature](#has_mark_to_ligature)
  - [has_mark_to_mark](#has_mark_to_mark)
  - [kerning_for](#kerning_for)
  - [kern_offset](#kern_offset)
  - [kern_offset_in](#kern_offset_in)
  - [vkerning_for](#vkerning_for)
  - [vkern_offset](#vkern_offset)
  - [vkern_offset_in](#vkern_offset_in)
  - [has_kerning](#has_kerning)
  - [single_offset_on](#single_offset_on)
  - [single_lookups](#single_lookups)
- [GposLookup](#GposLookup)
- [GraphiteClassMap](#GraphiteClassMap)
  - [glyph](#glyph)
  - [index](#index)
- [GraphiteFeat](#GraphiteFeat)
- [GraphiteFeature](#GraphiteFeature)
- [GraphiteFeatureSetting](#GraphiteFeatureSetting)
- [GraphiteFont](#GraphiteFont)
  - [has_graphite](#has_graphite)
  - [glyph_attributes](#glyph_attributes)
  - [feature_default](#feature_default)
  - [attribute_ids](#attribute_ids)
- [GraphiteGlat](#GraphiteGlat)
- [GraphiteGlatAttr](#GraphiteGlatAttr)
- [GraphiteGloc](#GraphiteGloc)
- [GraphiteLanguage](#GraphiteLanguage)
- [GraphiteLanguageSetting](#GraphiteLanguageSetting)
- [GraphitePass](#GraphitePass)
- [GraphitePseudo](#GraphitePseudo)
- [GraphiteRule](#GraphiteRule)
- [GraphiteShaper](#GraphiteShaper)
  - [set_feature](#set_feature)
  - [apply_language](#apply_language)
  - [shape_pass](#shape_pass)
- [GraphiteSilf](#GraphiteSilf)
- [GraphiteSill](#GraphiteSill)
- [GraphiteSlot](#GraphiteSlot)
  - [attr](#attr)
  - [user_attr](#user_attr)
- [Gsub](#Gsub)
  - [feature_tags](#feature_tags)
  - [script_tags](#script_tags)
  - [substitute](#substitute)
  - [substitute_forms](#substitute_forms)
  - [substitute_one](#substitute_one)
  - [effective](#effective)
  - [skipped](#skipped)
  - [apply_at](#apply_at)
  - [ligatables](#ligatables)
  - [script](#script)
  - [shaped_glyph](#shaped_glyph)
  - [lookups_for](#lookups_for)
  - [lookups_for_lang](#lookups_for_lang)
  - [apply_records](#apply_records)
  - [apply_chain](#apply_chain)
  - [apply_context](#apply_context)
  - [match_context_at](#match_context_at)
  - [match_chain_at](#match_chain_at)
  - [match_context_class_at](#match_context_class_at)
  - [match_chain_glyph_at](#match_chain_glyph_at)
  - [match_chain_class_at](#match_chain_class_at)
  - [apply_ligature](#apply_ligature)
  - [apply](#apply)
- [GvarGlyphDelta](#GvarGlyphDelta)
- [HintedOutline](#HintedOutline)
  - [is_empty](#is_empty)
  - [n_points](#n_points)
  - [bounds](#bounds)
- [HvarDeltaMap](#HvarDeltaMap)
- [HvarTable](#HvarTable)
- [HvarTriple](#HvarTriple)
- [HvarVarData](#HvarVarData)
- [HvarVarStore](#HvarVarStore)
- [IftHeader](#IftHeader)
- [IftPatchEntry](#IftPatchEntry)
- [IftpTable](#IftpTable)
- [InstanceSpec](#InstanceSpec)
- [InstancedOutline](#InstancedOutline)
- [KernChainPair](#KernChainPair)
- [KernPair](#KernPair)
- [KernTable](#KernTable)
  - [offset_for](#offset_for)
- [Ligatable](#Ligatable)
- [LigatureAnchorPair](#LigatureAnchorPair)
- [LigatureComponent](#LigatureComponent)
- [LigatureMatch](#LigatureMatch)
- [LigatureRule](#LigatureRule)
- [LigatureSet](#LigatureSet)
- [Lookup](#Lookup)
  - [match_ligature](#match_ligature)
- [MarkToBase](#MarkToBase)
  - [offset_for](#offset_for)
- [MarkToLigature](#MarkToLigature)
  - [offset_for](#offset_for)
- [MathAssembly](#MathAssembly)
- [MathConstruction](#MathConstruction)
- [MathPart](#MathPart)
- [MathTable](#MathTable)
  - [constant](#constant)
  - [italics_correction](#italics_correction)
  - [top_accent_attachment](#top_accent_attachment)
  - [is_extended_shape](#is_extended_shape)
  - [covers_top_accent](#covers_top_accent)
  - [stretch_glyphs_for](#stretch_glyphs_for)
  - [variants](#variants)
  - [assembly](#assembly)
  - [min_connector_overlap](#min_connector_overlap)
- [MathVariant](#MathVariant)
- [MultipleSubst](#MultipleSubst)
- [MvarRecord](#MvarRecord)
- [MvarTable](#MvarTable)
- [NameEntry](#NameEntry)
- [Offset2](#Offset2)
- [PairPos](#PairPos)
  - [offset_for](#offset_for)
  - [offset_for_vertical](#offset_for_vertical)
- [PairSet](#PairSet)
- [PairValue](#PairValue)
  - [has_x_advance](#has_x_advance)
  - [has_y_advance](#has_y_advance)
- [PosOverride](#PosOverride)
- [Reader](#Reader)
  - [len](#len)
  - [has](#has)
  - [u8_at](#u8_at)
  - [u16_at](#u16_at)
  - [i16_at](#i16_at)
  - [u32_at](#u32_at)
  - [u24_at](#u24_at)
  - [i32_at](#i32_at)
  - [u64_at](#u64_at)
  - [tag_at](#tag_at)
- [ResolvedSubtable](#ResolvedSubtable)
- [Sbix](#Sbix)
  - [num_strikes](#num_strikes)
  - [strike_for](#strike_for)
  - [sbix_glyph](#sbix_glyph)
- [SbixGlyph](#SbixGlyph)
- [SbixStrike](#SbixStrike)
- [Script](#Script)
- [ScriptFeature](#ScriptFeature)
- [ScriptLang](#ScriptLang)
- [Sfnt](#Sfnt)
  - [has](#has)
  - [record](#record)
  - [table_data](#table_data)
  - [table_reader](#table_reader)
  - [has_magic_at](#has_magic_at)
  - [has_glyf_outlines](#has_glyf_outlines)
  - [is_cff](#is_cff)
- [SinglePos](#SinglePos)
  - [offset_for](#offset_for)
  - [value_for](#value_for)
- [SingleSubst](#SingleSubst)
- [Substitution](#Substitution)
  - [span](#span)
- [TableRecord](#TableRecord)
- [VMetrics](#VMetrics)
- [VariableAxis](#VariableAxis)
- [VariableAxisSpec](#VariableAxisSpec)
- [VsMapping](#VsMapping)
- [VsRange](#VsRange)
- [VsRecord](#VsRecord)

## Constants
```v
const platform_unicode = u16(0)
```

Platform and encoding identifiers, kept as raw ids to stay independent of any particular registry revision.

[[Return to contents]](#Contents)

```v
const platform_macintosh = u16(1)
```

[[Return to contents]](#Contents)

```v
const platform_iso = u16(2)
```

[[Return to contents]](#Contents)

```v
const platform_windows = u16(3)
```

[[Return to contents]](#Contents)

```v
const clip_list_format = u8(1)
```

[[Return to contents]](#Contents)

```v
const clip_box_static_format = u8(1)
```

[[Return to contents]](#Contents)

```v
const clip_box_var_format = u8(2)
```

[[Return to contents]](#Contents)

```v
const clip_no_var = u32(0xffffffff)
```

clip_no_var marks a box with no variation: the same 0xFFFFFFFF sentinel the DeltaSetIndexMap uses for an unset index in color_paint.v.

[[Return to contents]](#Contents)

```v
const cp_layers_format = u8(1)
```

[[Return to contents]](#Contents)

```v
const cp_solid_format = u8(2)
```

[[Return to contents]](#Contents)

```v
const cp_var_solid_format = u8(3)
```

[[Return to contents]](#Contents)

```v
const cp_linear_format = u8(4)
```

[[Return to contents]](#Contents)

```v
const cp_var_linear_format = u8(5)
```

[[Return to contents]](#Contents)

```v
const cp_radial_format = u8(6)
```

[[Return to contents]](#Contents)

```v
const cp_var_radial_format = u8(7)
```

[[Return to contents]](#Contents)

```v
const cp_sweep_format = u8(8)
```

[[Return to contents]](#Contents)

```v
const cp_var_sweep_format = u8(9)
```

[[Return to contents]](#Contents)

```v
const cp_glyph_format = u8(10)
```

[[Return to contents]](#Contents)

```v
const cp_colr_glyph_format = u8(11)
```

[[Return to contents]](#Contents)

```v
const cp_transform_format = u8(12)
```

[[Return to contents]](#Contents)

```v
const cp_no_var = u32(0xffffffff)
```

cp_no_var marks a field with no variation index. Zero is a valid index.

[[Return to contents]](#Contents)

```v
const gpos_lookup_single_position = 1
```

GPOS lookup types, from the OpenType specification.

[[Return to contents]](#Contents)

```v
const gpos_lookup_pair = 2
```

[[Return to contents]](#Contents)

```v
const gpos_lookup_cursive = 3
```

Cursive attachment. The reader parses the entry and exit anchors; the application lives in font/cursive.v and is folded into the layout GPOS pass by layout/kern.v. A corpus font with only vestigial one-sided anchors moves nothing, so this is not a claim of corpus cursive shaping.

[[Return to contents]](#Contents)

```v
const gpos_lookup_mark_to_base = 4
```

[[Return to contents]](#Contents)

```v
const gpos_lookup_mark_to_ligature = 5
```

[[Return to contents]](#Contents)

```v
const gpos_lookup_mark_to_mark = 6
```

[[Return to contents]](#Contents)

```v
const gpos_lookup_chain_context = 8
```

[[Return to contents]](#Contents)

```v
const gpos_lookup_extension = 9
```

[[Return to contents]](#Contents)

```v
const glyph_class_base = 1
```

The GDEF glyph classes. Attachment cares about the first three: a mark attaches to a base or to a ligature, and those are the only things it attaches to. The fourth is a component, which attachment never sees but the substitution flags do, because a lookup told to ignore base glyphs has to step over components too.

[[Return to contents]](#Contents)

```v
const glyph_class_ligature = 2
```

[[Return to contents]](#Contents)

```v
const glyph_class_mark = 3
```

[[Return to contents]](#Contents)

```v
const glyph_class_component = 4
```

[[Return to contents]](#Contents)

```v
const tag_silf = 'Silf'
```

Table tags, spelled as the sfnt directory spells them.

[[Return to contents]](#Contents)

```v
const tag_glat = 'Glat'
```

[[Return to contents]](#Contents)

```v
const tag_gloc = 'Gloc'
```

[[Return to contents]](#Contents)

```v
const tag_feat = 'Feat'
```

[[Return to contents]](#Contents)

```v
const tag_sill = 'Sill'
```

[[Return to contents]](#Contents)

```v
const slat_adv_x = 0
```

Slot attribute codes from the Graphite API. Only the ones the narrow pass interprets are named; the rest are still stored as raw integer keys.

[[Return to contents]](#Contents)

```v
const slat_att_to = 2
```

[[Return to contents]](#Contents)

```v
const slat_att_x = 3
```

[[Return to contents]](#Contents)

```v
const slat_att_y = 4
```

[[Return to contents]](#Contents)

```v
const slat_pos_x = 19
```

[[Return to contents]](#Contents)

```v
const slat_pos_y = 20
```

[[Return to contents]](#Contents)

```v
const slat_user_defn = 55
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_single = 1
```

Lookup types, from the OpenType specification.

[[Return to contents]](#Contents)

```v
const gsub_lookup_multiple = 2
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_alternate = 3
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_ligature = 4
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_context = 5
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_chain_context = 6
```

[[Return to contents]](#Contents)

```v
const gsub_lookup_extension = 7
```

[[Return to contents]](#Contents)

```v
const gsub_flag_right_to_left = 0x0001
```

The bits of a lookup's flag field, which say which glyphs the lookup's rules take part in.

A context rule is written against a whole run, and these are how the font says "ignore the marks" or "this is for right to left text" or "only marks of this attachment class". Without them a rule about three letters would be broken by a mark sitting between two of them, which is the common case in Arabic rather than an edge of it.

[[Return to contents]](#Contents)

```v
const gsub_flag_ignore_base_glyphs = 0x0002
```

[[Return to contents]](#Contents)

```v
const gsub_flag_ignore_ligatures = 0x0004
```

[[Return to contents]](#Contents)

```v
const gsub_flag_ignore_marks = 0x0008
```

[[Return to contents]](#Contents)

```v
const gsub_flag_use_mark_filtering_set = 0x0010
```

[[Return to contents]](#Contents)

```v
const gsub_flag_mark_attachment_type = 0xff00
```

The top byte of the flag field is not a bit but a value: a mark attachment class that marks have to belong to for this lookup to see them. It shares the field with the bits below, which is why it is written as a mask rather than as a flag.

Four of these are set by the fonts this engine is pointed at: right to left, ignoring marks, and mark attachment classes of 1 and 2. Two are not set by any of them: ignoring base glyphs and using a mark filtering set. Both are implemented, and both are noted as unexercised rather than left out, because a font outside the set on this machine may well need them and a missing flag is a wrong glyph while a present one is at worst the font's own behaviour.

[[Return to contents]](#Contents)

```v
const hvar_no_variation_idx = -1
```

hvar_no_variation_idx is the varIdx that means "no adjustment": 0xFFFFFFFF in u32 terms, which is -1 as a signed int. HarfBuzz and fontTools both read it as zero delta.

[[Return to contents]](#Contents)

```v
const tag_ift = 'IFT '
```

[[Return to contents]](#Contents)

```v
const tag_iftp = 'IFTP'
```

[[Return to contents]](#Contents)

```v
const ift_major_version = u16(1)
```

[[Return to contents]](#Contents)

```v
const ift_minor_version = u16(0)
```

[[Return to contents]](#Contents)

```v
const ift_format_1 = u16(1)
```

[[Return to contents]](#Contents)

```v
const ift_flag_replace = u32(0x00000001)
```

[[Return to contents]](#Contents)

```v
const ift_flag_add = u32(0x00000002)
```

[[Return to contents]](#Contents)

```v
const ift_supported_flags = ift_flag_replace | ift_flag_add
```

[[Return to contents]](#Contents)

```v
const tag_math = 'MATH'
```

tag_math names the MATH table in the sfnt directory.

[[Return to contents]](#Contents)

```v
const sfnt_version_truetype = u32(0x00010000)
```

[[Return to contents]](#Contents)

```v
const tag_glyf = 'glyf'
```

tag_* are the sfnt table tags the reader knows, spelled as the directory spells them.

[[Return to contents]](#Contents)

```v
const tag_loca = 'loca'
```

[[Return to contents]](#Contents)

```v
const tag_cmap = 'cmap'
```

[[Return to contents]](#Contents)

```v
const tag_head = 'head'
```

[[Return to contents]](#Contents)

```v
const tag_hhea = 'hhea'
```

[[Return to contents]](#Contents)

```v
const tag_hmtx = 'hmtx'
```

[[Return to contents]](#Contents)

```v
const tag_vhea = 'vhea'
```

[[Return to contents]](#Contents)

```v
const tag_vmtx = 'vmtx'
```

[[Return to contents]](#Contents)

```v
const tag_vorg = 'VORG'
```

[[Return to contents]](#Contents)

```v
const tag_maxp = 'maxp'
```

[[Return to contents]](#Contents)

```v
const tag_name = 'name'
```

[[Return to contents]](#Contents)

```v
const tag_post = 'post'
```

[[Return to contents]](#Contents)

```v
const tag_os2 = 'OS/2'
```

[[Return to contents]](#Contents)

```v
const tag_gdef = 'GDEF'
```

[[Return to contents]](#Contents)

```v
const tag_gsub = 'GSUB'
```

[[Return to contents]](#Contents)

```v
const tag_gpos = 'GPOS'
```

[[Return to contents]](#Contents)

```v
const tag_base = 'BASE'
```

[[Return to contents]](#Contents)

```v
const tag_kern = 'kern'
```

[[Return to contents]](#Contents)

```v
const tag_cvar = 'cvar'
```

[[Return to contents]](#Contents)

```v
const tag_fvar = 'fvar'
```

[[Return to contents]](#Contents)

```v
const tag_gvar = 'gvar'
```

[[Return to contents]](#Contents)

```v
const tag_hvar = 'HVAR'
```

[[Return to contents]](#Contents)

```v
const tag_mvar = 'MVAR'
```

[[Return to contents]](#Contents)

```v
const tag_avar = 'avar'
```

[[Return to contents]](#Contents)

```v
const tag_stat = 'STAT'
```

[[Return to contents]](#Contents)

```v
const tag_colr = 'COLR'
```

[[Return to contents]](#Contents)

```v
const tag_cpal = 'CPAL'
```

[[Return to contents]](#Contents)

```v
const tag_sbix = 'sbix'
```

[[Return to contents]](#Contents)

```v
const tag_cbdt = 'CBDT'
```

[[Return to contents]](#Contents)

```v
const tag_svg = 'SVG '
```

[[Return to contents]](#Contents)

```v
const tag_cff = 'CFF '
```

[[Return to contents]](#Contents)

```v
const tag_cff2 = 'CFF2'
```

[[Return to contents]](#Contents)

```v
const textfont_magic = 'harfara-roundtrip 1'
```

[[Return to contents]](#Contents)

```v
const woff_signature = u32(0x774F4646)
```

WOFF1 containers.

A WOFF1 file ('wOFF', 0x774F4646) is one sfnt font with each table stored raw or zlib-compressed. Unwrapping it rebuilds a plain sfnt — same version, same tables, same table bytes — which the existing sfnt reader then parses, so a WOFF1 font and the TTF it was converted from load identically.

WOFF metadata and private blocks are skipped: they carry author and licence descriptions, not shaping data, and nothing in the engine reads them.

WOFF2 ('wOF2', 0x774F4632) is unwrapped by font/woff2.v: one brotli stream holding every table, with glyf/loca/hmtx transforms undone on the way out. The brotli decoder and quality-5 encoder are pure V (`harfara.brotli`); WOFF2 read and write both go through them.

[[Return to contents]](#Contents)

```v
const woff2_signature = u32(0x774F4632)
```

[[Return to contents]](#Contents)

```v
const woff2_max_table_bytes = 64 << 20
```

WOFF2 containers.

A WOFF2 file ('wOF2', 0x774F4632) holds one sfnt font as a 48-byte header, a table directory with UIntBase128 lengths, and a single brotli stream holding every table back to back (glyf and loca possibly transformed). Unwrapping brotli-decodes the stream, undoes the transforms, and rebuilds a plain sfnt — same version, same tables, same table bytes — which the existing sfnt reader then parses, so a WOFF2 font and the TTF it was converted from load identically.

WOFF2 metadata and private blocks are skipped: they carry author and licence descriptions, not shaping data, and nothing in the engine reads them.

The brotli decoder is pure V (`harfara.brotli`, vendored from V's `x/compress/brotli` with the streaming callback and the prefix-table leak fix): no C code, no C library. WOFF2 writing lives in font/woff2write.v and uses the pure-V encoder in the same module.

[[Return to contents]](#Contents)

## alternate_lookup
```v
fn alternate_lookup(subs []AlternateSubst, gid u16) ?u16
```

alternate_lookup returns the alternate a covered glyph becomes, which for shaping is always the first one the font offers.

A covered glyph with no usable alternates is passed over, for the same reason as everywhere else here: a rule that cannot be read is a rule that does not fire, and the next rule in the lookup still gets its turn.

[[Return to contents]](#Contents)

## apply_cursive
```v
fn apply_cursive(g &Gpos, mut glyphs []CursiveGlyph, script string, lang string, scale f64) int
```

apply_cursive places each joined glyph so its entry anchor lands on the previous glyph's exit anchor. It is the same shape as mark attachment: find the two anchors, take their difference, scale it into line units and set the glyph's position from the glyph before it rather than from the pen. y is positive upwards in the font and downwards on a line, so the displacement is subtracted there. The count returned is the number of glyphs moved, which lets a caller tell a font that attached nothing from a zero anchor.

[[Return to contents]](#Contents)

## apply_ift_patches
```v
fn apply_ift_patches(data []u8) ![]u8
```

apply_ift_patches is the client entry point: read both tables from the font, check that the header's patch count agrees with the dictionary, apply every patch and return a rebuilt, checksum-correct sfnt.

[[Return to contents]](#Contents)

## apply_patches
```v
fn apply_patches(base []u8, patches IftpTable) ![]u8
```

apply_patches rebuilds a font with every patch applied. Unpatched tables are copied through the Builder unchanged; patched tags are replaced or added in full. Builder.build recomputes the directory, per-table checksums and head.checkSumAdjustment, so the result parses and sums to 0xB1B0AFBA.

[[Return to contents]](#Contents)

## ascii_lower
```v
fn ascii_lower(s string) string
```

ascii_lower lowercases the ASCII letters in a tag, leaving anything else alone. The tags involved are always ASCII, so this does not need to be Unicode-aware.

[[Return to contents]](#Contents)

## attach_colr_clip
```v
fn attach_colr_clip(colr []u8, boxes []ClipSpec) ![]u8
```

attach_colr_clip appends a ClipList to an already-built COLR v1 table and fills in its header's clipListOffset. A table that already has a clip list is refused rather than leaking the old one, and a variable box is checked against the store the table actually carries.

[[Return to contents]](#Contents)

## build_cff_table
```v
fn build_cff_table(outlines []GlyfOutline, num_glyphs int, ps_name string) ![]u8
```

build_cff_table assembles one complete non-CID 'CFF ' table from one outline per gid. The Top DICT offsets settle over a few passes: its own byte length changes when an offset crosses a DICT-number encoding boundary, and the INDEX that holds it must be rebuilt each time. Six passes is well past the two boundaries any table can cross; a non-converging table is refused rather than emitted with stale offsets.

[[Return to contents]](#Contents)

## build_cmap4
```v
fn build_cmap4(mappings []CmapMapping) ![]u8
```

build_cmap4 writes one 'cmap' table with a format 4 subtable for the given BMP mappings. Input must be strictly increasing by codepoint; an unsorted list, a duplicate codepoint, 0xFFFF or a codepoint past the BMP is refused. Refusing rather than sorting keeps the caller's order meaningful and makes a doubled mapping an error instead of a silently overwritten one.

Segments are minimal: consecutive codepoints are merged into one segment, using the idDelta form when gid - cp is constant over the whole run and the glyphIdArray form otherwise (with idDelta 0 and the gids stored verbatim). A run that is not delta-mappable still takes one segment, which is never worse than splitting it. A trailing 0xFFFF..0xFFFF segment with idDelta 1 terminates the arrays the way the format requires.

Two encoding records, (3,1) Windows BMP and (0,3) Unicode BMP, point at the same subtable. The duplicate follows the specification's recommended pairing and the corpus convention (textfont_parsed sees the same sharing), and costs eight bytes. The engine ranks (3,1) above (0,3), so the choice does not change which subtable answers a lookup.

[[Return to contents]](#Contents)

## build_colr_v1
```v
fn build_colr_v1(bases []ColrV1Base) ![]u8
```

build_colr_v1 writes one COLR version-1 table from base glyph paint specs. The layout is the one the reader takes and fontTools decompiles: a 34-byte header with zeroed v0 arrays, BaseGlyphList format 1 with base records sorted strictly by glyph id, the base paints, LayerList format 1 with one offset per shared layer paint, then the layer paints and their deduplicated PaintSolid children. A single-layer base paints its glyph directly, the same collapse fontTools' LayerListBuilder makes.

[[Return to contents]](#Contents)

## build_colr_v1_clip
```v
fn build_colr_v1_clip(bases []CpBase, boxes []ClipSpec, variation ?CpVariation) ![]u8
```

build_colr_v1_clip writes a COLR v1 table whose v1 graph comes from the 14.7b writer and whose ClipList is appended after it. All offsets are measured from the start of their own table, as the specification requires.

[[Return to contents]](#Contents)

## build_colr_v1_paint
```v
fn build_colr_v1_paint(bases []CpBase, variation ?CpVariation) ![]u8
```

build_colr_v1_paint writes one COLR version-1 table with the extended graph. The 34-byte header keeps the v0 arrays empty, as the landed writer does; BaseGlyphList and LayerList keep their v1 layout. Paints are contiguous after the LayerList, followed by color lines, affine matrices, the optional ItemVariationStore and DeltaSetIndexMap. Offsets are checked against Offset24 before any byte is written.

[[Return to contents]](#Contents)

## build_cpal_v0
```v
fn build_cpal_v0(palettes [][]CpalColor, num_entries int) ![]u8
```

build_cpal_v0 writes one CPAL version-0 table from caller-owned palettes. Every palette must carry num_entries colors, in red-first CpalColor form: the writer stores them blue-first, the order the table specifies. The palette indices follow palette order (palette p starts at record p * num_entries), which is also what the engine's parse_cpal reads back.

[[Return to contents]](#Contents)

## build_empty_glyf_loca
```v
fn build_empty_glyf_loca(num_glyphs int, long bool) !([]u8, []u8)
```

build_empty_glyf_loca writes an empty glyf table and its loca: every glyph's range is zero-length, so every outline reads back empty. That is the same convention `subset.v:rebuild_outlines` uses for dropped glyphs (a zero-length loca span is what an empty glyph in the original font is too), which keeps every gid the font declares addressable. A short loca stores each offset halved, so only even offsets are representable; all zeros are evenly at 0, and the empty glyf has no offsets to pad.

[[Return to contents]](#Contents)

## build_fvar
```v
fn build_fvar(axes []VariableAxisSpec, instances []InstanceSpec) ![]u8
```

build_fvar writes one 'fvar' table: a 16-byte header, one 20-byte axis record per axis at offset 16, then one instance record per instance. The header stays at the two values the engine checks — axesArrayOffset 16 and axisSize 20 — and reserved is 2, the corpus value. Design values are rounded to exact 16.16 Fixed, so 300 becomes 0x012c0000 and reads back as exactly 300.0, not 299.99999.

Validation is strict where a silent repair would change the design space: at least one axis, counts that fit u16, four printable tag bytes, finite values inside the Fixed range, minimum <= default <= maximum, and one coordinate per axis inside that axis's range. The instance records all have one width, set by whether any PostScript name ID is present. Zero instances is valid (a variable font with axes but no named points); instanceSize is still written as the correct width for the axes.

[[Return to contents]](#Contents)

## build_glyf_loca
```v
fn build_glyf_loca(glyphs [][]u8) !([]u8, []u8, bool)
```

build_glyf_loca concatenates the glyph bodies and answers their loca table and format. Short loca stores half the byte offset in a u16, so its largest representable byte offset is 0x1fffe; one larger offset promotes the whole table to 32-bit offsets. Odd glyph bodies get one zero byte of padding so every glyph starts on an even byte, as short loca requires.

[[Return to contents]](#Contents)

## build_gvar
```v
fn build_gvar(peak []i16, glyphs []GvarGlyphDelta) ![]u8
```

build_gvar writes the smallest gvar the engine's reader accepts: short offsets, no shared tuples, one embedded tuple per nonempty glyph at `peak`, sharing the point-number run across that glyph's tuples with a count of zero (every point, phantoms included). Each glyph's aux data is the 0x00 all-points byte followed by one x delta run and one y delta run; the two runs are packed independently into 64-value chunks, each chunk using zero fill when every value is zero, signed bytes when every value fits i8, and signed words otherwise. There is no padding between tuples, so the reader advances by the decoded byte counts rather than by variationDataSize.

peak holds one raw F2DOT14 per axis in fvar order (gvar_f2dot14 converts a normalized coordinate); glyphs holds one delta pair per glyph, in gid order. The writer never guesses an outline's point count: caller-supplied dx/dy lengths are exactly the count the reader will ask for, outline points plus four phantoms. A caller that emits fewer values than the outline has points produces a table the reader refuses, which is the safe direction.

Validation refuses zero or too many axes, a glyph count past u16, a dy that disagrees with dx, and a payload too large for short offsets (offsets are u16 in two-byte units, so the data array is capped at 0x1fffe bytes).

[[Return to contents]](#Contents)

## build_head
```v
fn build_head(units_per_em int, bbox [4]int, loca_is_long bool) ![]u8
```

build_head writes one 54-byte head table: version 1.0, fontRevision 0, a zeroed checkSumAdjustment for Builder.build to patch, the magic, flags 0, the units-per-em, zero created/modified, the bbox, macStyle 0, lowestRecPPEM 3, fontDirectionHint 2, the loca format flag and glyphDataFormat 0. units_per_em must fit a u16 and be at least 16 (the OpenType floor); each bbox coordinate must fit an i16.

[[Return to contents]](#Contents)

## build_hhea
```v
fn build_hhea(ascender int, descender int, line_gap int, num_h_metrics int) ![]u8
```

build_hhea writes a 36-byte version-1.0 hhea table: the version, the ascender/descender/line gap, and the long-metric count. Everything else is 0: advanceWidthMax, the bearings, xMaxExtent and the caret slope need per-glyph measurement (a later slice), and metricDataFormat is 0. The metric count must fit a u16; whether it may exceed the glyph count is the hmtx writer's business, not this table's.

[[Return to contents]](#Contents)

## build_hmtx
```v
fn build_hmtx(advances []u16, lsbs []i16, num_h_metrics int) ![]u8
```

build_hmtx writes the horizontal metrics for num_glyphs glyphs: num_h_metrics long records (advance plus side bearing) followed by one short tail bearing per remaining glyph. advances and lsbs each hold one entry per glyph, so their lengths are the glyph count; num_h_metrics is the hhea count and must name a split inside the glyphs. The tail shares the last long advance the way `Face.read_hmtx` replays it: the format has no room for tail advances, so advances past the split are accepted and not stored, and the reader answers them with the last long advance.

The reader's truncation rules are why the writer always emits the full table: read_hmtx stops at the first long record that is not fully present (leaving that glyph and every later one zero) and answers a missing tail bearing as 0, so a short hmtx is a corrupt file, not a short form. A zero metric count is refused for the same read-back reason: the reader treats 0 as "every glyph is long", which would misread the tail this writer emits.

[[Return to contents]](#Contents)

## build_maxp
```v
fn build_maxp(num_glyphs int) ![]u8
```

build_maxp writes a 32-byte version-1.0 maxp table: the version, the glyph count, and thirteen zero maxima. The zeros are honest about being unknown: maxp maxima describe outline complexity, which only the glyf writer (a later slice) can measure, and the engine never reads them at load.

[[Return to contents]](#Contents)

## build_maxp_05
```v
fn build_maxp_05(num_glyphs int) ![]u8
```

build_maxp_05 writes the 6-byte version-0.5 maxp: the version and the glyph count, nothing else. It is the CFF form (a CFF font has no TrueType maxima); the TrueType form is build_maxp.

[[Return to contents]](#Contents)

## build_name_minimal
```v
fn build_name_minimal(family string, style string) ![]u8
```

build_name_minimal writes a format 0 'name' table with four Windows Unicode (platform 3, encoding 1, language 0x0409) records: family (1), style (2), full name (4) and PostScript name (6). It delegates to build_name_with_extras with no extras, so it stays byte-for-byte what 14.2d emitted.

[[Return to contents]](#Contents)

## build_name_with_extras
```v
fn build_name_with_extras(family string, style string, extras []NameEntry) ![]u8
```

build_name_with_extras adds named-instance records to the minimal table. A variable font's fvar instance records carry name IDs (subfamilyNameID and an optional PostScriptNameID); those strings live here, not in fvar. The caller passes one entry per ID it wants resolvable, so a build can name exactly the instances it emitted. Every record is Windows Unicode (3, 1, 0x0409), the entry `shape` prefers when resolving an instance name.

The full name is family plus style, and the PostScript name is family and style with spaces removed, joined by a hyphen; an empty style leaves the family alone. Records are already sorted by (platform, encoding, language, name ID) because the ID rises while the other keys stay fixed. Strings are packed contiguously from stringOffset in record order, so there are no gaps for a textfont dump/load to disagree on.

[[Return to contents]](#Contents)

## bytecode_hint_reason
```v
fn bytecode_hint_reason() string
```

bytecode_hint_reason describes the opt-in interpreter in hint_bytecode mode; the default grid-fit autohinter covers the corpus inside the tolerance above. The interpreter lands where a program exists and runs it.

[[Return to contents]](#Contents)

## bytecode_refusal_reason
```v
fn bytecode_refusal_reason() string
```

bytecode_refusal_reason names why this leg cannot answer a request. It is exported so a caller can describe the boundary without reading the source.

[[Return to contents]](#Contents)

## cff2_to_gvar
```v
fn cff2_to_gvar(font_bytes []u8) ![]u8
```

cff2_to_gvar converts a variable CFF2 face into a TrueType-outline sfnt with a real gvar table. Glyph ids, the fvar design space and every non-outline table are preserved; maxp becomes 1.0 and head's loca format follows the rebuilt glyf. The result still reports variable through fvar/gvar.

[[Return to contents]](#Contents)

## cff_dict_int
```v
fn cff_dict_int(mut out []u8, v int) !
```

cff_dict_int appends one DICT integer: 32..246, or 28+int16, or 29+int32. Here the 29 form is a number, not callsubr — the two number spaces differ.

[[Return to contents]](#Contents)

## cff_subr_bias
```v
fn cff_subr_bias(count int) int
```

cff_subr_bias answers the subroutine bias for a count of subrs, the function the specification fixes: 107 below 1240, 1131 below 33900, 32768 above. Both the global and the local bias come from here, each from its own count.

[[Return to contents]](#Contents)

## cff_to_glyf
```v
fn cff_to_glyf(font_bytes []u8) ![]u8
```

cff_to_glyf converts an 'OTTO' font with non-CID CFF outlines, or a CFF2 font at its default instance, into a TrueType-outline sfnt. Glyph ids are kept: each CharStrings entry becomes the same gid, hmtx/cmap/name survive, and maxp becomes version 1.0. The two cases share the walk and differ only in which reader answers a glyph's cubic ops.

[[Return to contents]](#Contents)

## cff_write_index
```v
fn cff_write_index(entries [][]u8) ![]u8
```

cff_write_index serialises one CFF INDEX. The count is a u16; a nonempty INDEX has an offSize chosen from its total byte length, offsets start at 1, and every offset is written in that same width. An empty INDEX is just the two count bytes, the form the reader accepts for the String and Global Subr INDEXes this writer emits.

[[Return to contents]](#Contents)

## class_def_at
```v
fn class_def_at(r &Reader, at int, off int) ClassDef
```

parse_chain_position reads one ChainContextPos subtable in format 3.

The header interleaves: a count, then that many coverage offsets, then the next count. Reading the three counts off the front instead gives an input count of eighteen on a rule that matches a single glyph, and every coverage offset after that points at a glyph range rather than at a table.

The records are the second thing this has to get right, and the mistake is an obvious one to make because the substitution side of the specification has a field that looks like it belongs here. There is no posLookupCount: a record is a pair of indices and nothing else, and the second one names a lookup to run. Reading a count that is not there takes a word that belongs to the first record, which shifts every record by one and turns the lookup index into whatever the sequence index should have been. Tahoma's first rule names lookup 62, which with a one glyph pattern is a perfectly ordinary lookup number, and reading it as a format gives 62 as a mask instead. class_def_at reads the class definition at a subtable-relative offset, or an empty one when the offset is zero or points outside the table.

[[Return to contents]](#Contents)

## clip_color_bitmap
```v
fn clip_color_bitmap(src raster.ColorBitmap, box ClipBox, scale f64) raster.ColorBitmap
```

clip_color_bitmap crops src to the pixels whose centers lie inside box, measured in design units at the caller's scale. It keeps src's row-major RGBA bytes and left/top convention, shifting the origin to the cropped box. A box with no overlap answers an empty bitmap.

[[Return to contents]](#Contents)

## clip_static
```v
fn clip_static(start_gid u16, end_gid u16, x_min i16, y_min i16, x_max i16,
	y_max i16) ClipSpec
```

clip_static returns a format-1 ClipSpec over an inclusive glyph range.

[[Return to contents]](#Contents)

## clip_var
```v
fn clip_var(start_gid u16, end_gid u16, x_min i16, y_min i16, x_max i16,
	y_max i16, var_index u32) ClipSpec
```

clip_var returns a format-2 ClipSpec whose four edges vary from var_index.

[[Return to contents]](#Contents)

## cmap_format_readable
```v
fn cmap_format_readable(format int) bool
```

cmap_format_readable reports whether the engine parses a cmap subtable format. Formats 2, 8 and 10 are dropped by parse_cmap, so a character mapped only in one of them has no glyph.

[[Return to contents]](#Contents)

## codepoint_for
```v
fn codepoint_for(cmaps []Cmap, gid u16) ?u32
```

codepoint_for maps a glyph back to the lowest codepoint any subtable gives it, or none when no subtable does.

shape.Glyph 0 is .notdef, and every font maps something to it, so it is deliberately not found: a caller asking what character this glyph stands for has a glyph that draws nothing, and the useful answer is that there isn't one rather than the lowest control character the font happens to reference.

Subtables are asked in the same order the forward direction uses, so a glyph named here is named by the subtable that would have produced it.

[[Return to contents]](#Contents)

## colr_v1_colr_glyph
```v
fn colr_v1_colr_glyph(base_gid u16) ColrV1Paint
```

colr_v1_colr_glyph returns a PaintColrGlyph node naming another base glyph.

[[Return to contents]](#Contents)

## colr_v1_glyph
```v
fn colr_v1_glyph(glyph_id u16, child ColrV1Paint) ColrV1Paint
```

colr_v1_glyph returns a PaintGlyph node wrapping one PaintSolid child.

[[Return to contents]](#Contents)

## colr_v1_layers
```v
fn colr_v1_layers(layers []ColrV1Paint) ColrV1Paint
```

colr_v1_layers returns a PaintColrLayers node over its layer paints, which paint bottom to top. The writer emits one layer list shared by all bases.

[[Return to contents]](#Contents)

## colr_v1_solid
```v
fn colr_v1_solid(palette_index u16, alpha i16) ColrV1Paint
```

colr_v1_solid returns a PaintSolid node. Index 0xFFFF is the foreground marker, the same convention COLR v0 uses.

[[Return to contents]](#Contents)

## compile_fea
```v
fn compile_fea(text string, glyph_order []string) !FeaResult
```

compile_fea parses a FEA subset and compiles it to a GSUB table and a GPOS table. glyph_order is the same kind of parameter a cmap writer takes: names are matched verbatim and their array index is the gid, so `A` at index 4 means glyph 4 everywhere in the emitted tables.

Named lookups keep their declaration indices. A feature's own `sub` rules get one extra lookup appended after the named ones, in feature declaration order; a contextual rule gets its own lookup too, so a feature can name both a referenced lookup and the chain that calls it. The feature names just the lookups it references (or its own rules' lookups). A feature with no rules keeps the 14.3a behavior of naming every lookup, which keeps an empty block useful as a scaffold. A `pos` rule takes that same path on the GPOS half; the source is rejected if it also carries `sub` rules.

[[Return to contents]](#Contents)

## compile_fea_contextpos
```v
fn compile_fea_contextpos(text string, glyph_order []string) !FeaResult
```

compile_fea_contextpos compiles the positioning subset that includes a contextual `pos`. It follows compile_fea's lookup ordering: named lookups keep their declaration indices and a feature's own rules are appended after them, so the chain's record names the nested lookup by its declared index.

[[Return to contents]](#Contents)

## coverage_glyph_at
```v
fn coverage_glyph_at(ranges []CoverageRange, index int) u16
```

coverage_glyph_at returns the glyph at a coverage index, which is the glyph a ligature set belongs to.

Coverage format 2 stores a range's start index rather than every glyph in it, so this walks the ranges counting their lengths. That is the only way to get from a coverage index back to a glyph, and a font using format 2 for its ligature coverage needs it.

[[Return to contents]](#Contents)

## coverage_index
```v
fn coverage_index(ranges []CoverageRange, gid u16) ?int
```

coverage_index returns the position of a glyph in the coverage table, or none when the table does not cover it.

[[Return to contents]](#Contents)

## covered_count
```v
fn covered_count(ranges []CoverageRange) int
```

covered_count is how many glyphs a coverage table covers, which is the total length of its ranges.

[[Return to contents]](#Contents)

## cp_colr_glyph
```v
fn cp_colr_glyph(base_gid u16) CpPaint
```

[[Return to contents]](#Contents)

## cp_delta
```v
fn cp_delta(c &CpColr, coord f64, index u32) !i16
```

cp_delta applies one variation index at coord. A var paint with no store, an index outside the map or a missing delta is an error: painting the default value would silently ignore the font's variation.

[[Return to contents]](#Contents)

## cp_glyph
```v
fn cp_glyph(glyph_id u16, fill CpPaint) CpPaint
```

[[Return to contents]](#Contents)

## cp_layers
```v
fn cp_layers(layers []CpPaint) CpPaint
```

[[Return to contents]](#Contents)

## cp_linear
```v
fn cp_linear(line CpLine, x0 i16, y0 i16, x1 i16, y1 i16, x2 i16, y2 i16) CpPaint
```

[[Return to contents]](#Contents)

## cp_radial
```v
fn cp_radial(line CpLine, x0 i16, y0 i16, r0 u16, x1 i16, y1 i16, r1 u16) CpPaint
```

[[Return to contents]](#Contents)

## cp_render_node
```v
fn cp_render_node(f &Face, c &CpColr, idx int, ctx CpRenderContext,
	depth int) !raster.ColorBitmap
```

cp_render_node paints one parsed node. PaintGlyph rasterizes its outline through the same stb path 14.7a uses and lets its fill paint every covered pixel; gradients sample the color line at that pixel's design coordinate. A transform resamples its child's bitmap with the inverse matrix, so it can wrap any sub-graph, not just a solid fill.

[[Return to contents]](#Contents)

## cp_scalar
```v
fn cp_scalar(coord f64, peak i16) f64
```

[[Return to contents]](#Contents)

## cp_solid
```v
fn cp_solid(palette_index u16, alpha i16) CpPaint
```

[[Return to contents]](#Contents)

## cp_sweep
```v
fn cp_sweep(line CpLine, center_x i16, center_y i16, start_angle i16,
	end_angle i16) CpPaint
```

[[Return to contents]](#Contents)

## cp_transform
```v
fn cp_transform(child CpPaint, affine CpAffine) CpPaint
```

[[Return to contents]](#Contents)

## cp_var_linear
```v
fn cp_var_linear(line CpLine, x0 i16, y0 i16, x1 i16, y1 i16, x2 i16,
	y2 i16, var_index u32) CpPaint
```

[[Return to contents]](#Contents)

## cp_var_radial
```v
fn cp_var_radial(line CpLine, x0 i16, y0 i16, r0 u16, x1 i16, y1 i16,
	r1 u16, var_index u32) CpPaint
```

[[Return to contents]](#Contents)

## cp_var_solid
```v
fn cp_var_solid(palette_index u16, alpha i16, var_index u32) CpPaint
```

[[Return to contents]](#Contents)

## cp_var_sweep
```v
fn cp_var_sweep(line CpLine, center_x i16, center_y i16, start_angle i16,
	end_angle i16, var_index u32) CpPaint
```

[[Return to contents]](#Contents)

## cq_curve_to_quad
```v
fn cq_curve_to_quad(c []CqVec, max_err f64) ![]CqVec
```

cq_curve_to_quad is fontTools' curve_to_quadratic with all_quadratic = true: try one quadratic, then two, and so on up to the same 100-piece ceiling.

[[Return to contents]](#Contents)

## cubic_to_quad
```v
fn cubic_to_quad(out &CffOutline, max_err f64) !GlyfOutline
```

cubic_to_quad walks one reader outline and answers the glyf points a Cu2QuPen would hand TTGlyphPen at max_err design units. A move starts a contour, a line appends an on-curve point, a curve appends its spline's controls as off-curve points plus its end as on-curve, and a close drops a repeated last point the way TTGlyphPen.closePath does before recording the contour end.

[[Return to contents]](#Contents)

## cursive_record_plausible
```v
fn cursive_record_plausible(r &Reader, base int, records_end int, p int) bool
```

cursive_record_plausible says whether the two offsets at p could be a cursive record.

A zero offset is always allowed, since it means the anchor is absent rather than misplaced. Every offset that is there has to point past the records and land on something that declares itself an anchor, which is a format between 1 and 3.

[[Return to contents]](#Contents)

## cvar_delta
```v
fn cvar_delta(table CvarTable, cvt_index int, blended []f64) !int
```

cvar_delta answers the cvar adjustment for one CVT index at the blend coordinates, in font units, rounded once half up. Tuples whose scalar is zero contribute nothing; points the tuples do not name contribute nothing, the way the decompiler leaves out-of-range deltas out.

[[Return to contents]](#Contents)

## cvar_parse
```v
fn cvar_parse(table []u8, axis_count int, cvt_count int) !CvarTable
```

cvar_parse parses a whole cvar table for axis_count axes over cvt_count CVT values. Peaks need the axis count to know how many F2DOT14s to read; deltas need the CVT count to know how many values an all-points run covers. Shared tuple peaks are refused: the corpus writes every peak embedded, and a shared index would have nothing to index.

[[Return to contents]](#Contents)

## default_auto_hint_options
```v
fn default_auto_hint_options() AutoHintOptions
```

default_auto_hint_options answers the measured fit: baseline, blue zones, stems and every remaining level on the grid.

[[Return to contents]](#Contents)

## default_bytecode_options
```v
fn default_bytecode_options() BytecodeOptions
```

default_bytecode_options answers the live interpreter with no size window.

[[Return to contents]](#Contents)

## disabled_bytecode_options
```v
fn disabled_bytecode_options() BytecodeOptions
```

disabled_bytecode_options answers the neutered interpreter: scaled points, no program. It is the positive control, not a second hinting algorithm.

[[Return to contents]](#Contents)

## edit_at
```v
fn edit_at(edits []Edit, at int) ?Edit
```

edit_at finds the edit that starts at a run index.

[[Return to contents]](#Contents)

## edits_preserve_matching
```v
fn edits_preserve_matching(g &Gsub, items []Ligatable, sub Substitution, flag u16, mark_set u16) bool
```

edits_preserve_matching reports whether applying a substitution leaves the effective sequence valid, so the walk can continue without rebuilding the run and re-deriving who takes part. Two things would invalidate it: a change in length, which moves every index after the edit, and a change in participation, which is what the lookup's own flags decide per glyph.

Length alone is not enough, and participation alone is not enough either. Two edits can trade lengths with each other while moving everything between them, so every edit is asked on its own. A base letter becoming a mark changes what an ignore-marks flag steps over, and a mark becoming a base does the reverse, so the check is the flag's own answer on both glyphs rather than a kind comparison written a second time. Form and mark-ness ride along on the items the rules produce, so the mask sees the same run either way.

[[Return to contents]](#Contents)

## eff_at_or_after
```v
fn eff_at_or_after(eff []int, from int) int
```

eff_at_or_after returns the effective position at or past a run index, which is where a forward walk resumes once a substitution has changed the run up to that point. A run index and an effective position are not the same number once glyphs are being skipped, so this has to be looked up rather than computed by adding.

[[Return to contents]](#Contents)

## embedded_bitmap
```v
fn embedded_bitmap(locator_data []u8, ebdt_data []u8, gid u16, ppem u16) !EmbeddedBitmap
```

embedded_bitmap reads one embedded glyph out of a CBDT/EBDT data table through a CBLC/EBLC locator: the strike drawn for ppem, the subtable covering gid, the slice its offsets name. Image formats 1 (small metrics, byte-aligned) and 6 (big metrics, byte-aligned) expand whole; formats 2 and 7 (bit-aligned) expand at depth 1. Formats 5, 8 and 9 keep their metrics in the locator and are refused with their number, and PNG formats 17, 18 and 19 are refused with the no-decoder reason. An empty slice (equal offsets, or zero metrics) answers an empty bitmap the way the outline path answers a space: no ink, not an error.

[[Return to contents]](#Contents)

## encode_charstring
```v
fn encode_charstring(ops []CffOp) ![]u8
```

encode_charstring turns absolute cubic ops into an unoptimized Type 2 charstring: one rmoveto (21) per contour with exactly two operands, one rlineto (5) or rrcurveto (8) per segment, and a final endchar (14). close ops carry no bytes — Type 2 closes by position. No width operand is emitted, because nominalWidthX and defaultWidthX are both zero.

[[Return to contents]](#Contents)

## feature_tag_for
```v
fn feature_tag_for(form JoiningForm) string
```

feature_tag_for is the GSUB feature tag that carries a joining shape.

[[Return to contents]](#Contents)

## font_has_hint_bytecode
```v
fn font_has_hint_bytecode(f &Face) bool
```

font_has_hint_bytecode reports whether the face carries a hint program: any of the fpgm/prep/cvt tables. Amiri answers true and is still refused, which is the point: presence is surveyed, need is triggered.

[[Return to contents]](#Contents)

## glyf_to_cff
```v
fn glyf_to_cff(font_bytes []u8) ![]u8
```

glyf_to_cff converts one sfnt with TrueType outlines into an 'OTTO' font: head/hhea/maxp(0.5)/hmtx/cmap/name/CFF via Builder, with no glyf or loca. Metrics and cmap are carried from the source; outlines are read through Face.glyph_outline so composites arrive flattened and transformed.

[[Return to contents]](#Contents)

## glyph_index_for
```v
fn glyph_index_for(cmaps []Cmap, cp u32) u16
```

glyph_index_for maps cp through the first subtable that has an opinion. A second scan used to run when no subtable gave a non-zero glyph, but every opinion was then either none or an explicit zero (.notdef), so that scan could only return the zero the fallthrough already gives. lookup_glyph is a pure read of immutable cmap tables, so the two passes cannot disagree.

[[Return to contents]](#Contents)

## glyph_index_variation_for
```v
fn glyph_index_variation_for(cmaps []Cmap, base u32, selector u32) u16
```

glyph_index_variation_for maps a base codepoint with a variation selector after it.

The two halves answer different questions and the order is the specification's. A subtable with a non-default mapping for the pair names the glyph outright and wins outright. Failing that, a subtable whose default table covers the base means the pair draws the base's own glyph — which is this function's whole answer for that case, and the reason it is a separate function rather than a flag on glyph_index_for.

Nothing here is consulted for the base on its own, so a font whose format 14 table covers a base still draws that base as text when no selector follows it. That is the difference between a variation sequence and a character, and getting it wrong draws every emoji as text.

[[Return to contents]](#Contents)

## gvar_f2dot14
```v
fn gvar_f2dot14(v f64) !i16
```

gvar_f2dot14 converts a normalized peak to the F2DOT14 value stored in a gvar tuple header. 1.0 is 0x4000 and -1.0 is 0xC000, the values the engine's var_f2dot14 reads back exactly. Values past the F2DOT14 range are refused rather than wrapped into a different peak; callers pass design-normalized coordinates, not raw design units.

[[Return to contents]](#Contents)

## has_chain_classes
```v
fn has_chain_classes(l &GposLookup) bool
```

has_chain_classes reports whether a lookup holds any class-based chaining rule. An empty rule list positions nothing, and without this a lookup whose subtables all failed to parse would still claim the chaining type.

[[Return to contents]](#Contents)

## has_chain_glyphs
```v
fn has_chain_glyphs(l &GposLookup) bool
```

has_chain_glyphs reports whether a lookup holds any glyph-based chaining rule. An empty rule list positions nothing, and without this a lookup whose subtables all failed to parse would still claim the chaining type.

[[Return to contents]](#Contents)

## has_chain_rules
```v
fn has_chain_rules(l &Lookup) bool
```

has_chain_rules reports whether a lookup holds any chaining rule at all, in any of the three forms. Like the plain side, an unparsable subtable claims nothing.

[[Return to contents]](#Contents)

## has_context_rules
```v
fn has_context_rules(l &Lookup) bool
```

has_context_rules reports whether a lookup holds any plain-context rule at all. An empty rule list substitutes nothing, and without this a lookup whose subtables all failed to parse would still claim the context type and skip the other kinds.

[[Return to contents]](#Contents)

## has_variation_sequence
```v
fn has_variation_sequence(cmaps []Cmap, base u32, selector u32) bool
```

has_variation_sequence reports whether any subtable has an opinion about this pair at all.

The fallback chain needs this as a separate question from "what glyph is it", because a chain that asks only the second one cannot tell "this font cannot draw that sequence" from "this font draws it as the text presentation", and those two need different answers: the first moves on to the next font, the second is a result.

[[Return to contents]](#Contents)

## hvar_adv_var_idx
```v
fn hvar_adv_var_idx(table HvarTable, gid int) int
```

hvar_adv_var_idx answers the HVAR advance varIdx for gid.

[[Return to contents]](#Contents)

## hvar_advance_delta
```v
fn hvar_advance_delta(table HvarTable, gid int, blended []f64) !int
```

hvar_advance_delta answers the HVAR advance adjustment for gid at the blend coordinates, in font units, rounded half up.

[[Return to contents]](#Contents)

## hvar_lsb_delta
```v
fn hvar_lsb_delta(table HvarTable, gid int, blended []f64) !int
```

hvar_lsb_delta answers the HVAR left side bearing adjustment.

[[Return to contents]](#Contents)

## hvar_lsb_var_idx
```v
fn hvar_lsb_var_idx(table HvarTable, gid int) int
```

hvar_lsb_var_idx answers the HVAR LSB varIdx for gid.

[[Return to contents]](#Contents)

## hvar_ot_round
```v
fn hvar_ot_round(x f64) int
```

hvar_ot_round rounds half up, towards positive infinity. This is otRound from fontTools: 7.5 becomes 8, -22.5 becomes -22, which is what makes the mid-weight HVAR pins land where the decompiler puts them.

[[Return to contents]](#Contents)

## hvar_parse
```v
fn hvar_parse(table []u8) !HvarTable
```

hvar_parse parses a whole HVAR table: version, store and the three maps. A NULL map offset parses to an absent map, which reads as the identity.

[[Return to contents]](#Contents)

## hvar_rsb_delta
```v
fn hvar_rsb_delta(table HvarTable, gid int, blended []f64) !int
```

hvar_rsb_delta answers the HVAR right side bearing adjustment.

[[Return to contents]](#Contents)

## hvar_rsb_var_idx
```v
fn hvar_rsb_var_idx(table HvarTable, gid int) int
```

hvar_rsb_var_idx answers the HVAR RSB varIdx for gid.

[[Return to contents]](#Contents)

## hvar_store_delta
```v
fn hvar_store_delta(store HvarVarStore, has_store bool, var_idx int, blended []f64) !int
```

hvar_store_delta evaluates the store at var_idx for the blend coordinates and answers the rounded adjustment in font units.

An out-of-range varIdx (outer past the data list, inner past the items, region index past the region list) contributes zero, the way HarfBuzz reads it, rather than erroring. A blend length that does not match the store axis count is a caller error. With no store the answer is zero.

[[Return to contents]](#Contents)

## hvar_var_store_end
```v
fn hvar_var_store_end(data []u8, at int) !int
```

hvar_var_store_end answers the first byte past an ItemVariationStore at offset at inside data: the furthest byte the store's regions and data subtables reach. The subsetter copies the CFF2 VarStore verbatim, so an extent short of the true end would truncate it; this walks the same structure the parser walks and reports the high-water mark instead of decoding. Keep beside hvar_parse_var_store: any format the parser learns must be taught here too, or the copy silently shortens.

[[Return to contents]](#Contents)

## ift_header_from_font
```v
fn ift_header_from_font(data []u8) !IftHeader
```

ift_header_from_font reads the `IFT ` header out of a font's table directory.

[[Return to contents]](#Contents)

## ift_patches_from_font
```v
fn ift_patches_from_font(data []u8) !IftpTable
```

ift_patches_from_font reads the `IFTP` dictionary out of a font.

[[Return to contents]](#Contents)

## imax
```v
fn imax(a int, b int) int
```

imax returns the larger of two ints.

[[Return to contents]](#Contents)

## imin
```v
fn imin(a int, b int) int
```

Reader is a bounds-checked big-endian view over a byte slice.

Reads are positional rather than cursor-based: font tables are addressed by offsets from a table directory, so a cursor buys nothing and would force a mutable receiver on every accessor.

shape.Font data comes from untrusted files, so every read is clamped: going past the end yields zero rather than panicking. Use has() when a zero and an absent byte must be told apart. imin returns the smaller of two ints. V has no int.min in this version.

[[Return to contents]](#Contents)

## instantiate_partial
```v
fn instantiate_partial(font_bytes []u8, axis_limits []AxisLimit) ![]u8
```

instantiate_partial pins the named axes to their design coordinates and leaves every other axis variable. The result is a smaller variable font: fvar/gvar/avar list only the surviving axes, and asking it for a coordinate on those axes reproduces the source font with the pinned axes held fixed.

The base glyf/loca/hmtx are left alone. gvar is rebuilt so that a tuple which varied only along pinned axes becomes an always-on gain tuple (all surviving peaks zero), while a tuple that also spans surviving axes keeps those axes and has its deltas multiplied by the pinned tent scalar. This is the same transform varLib.instancer applies (`rebaseTent` collapses to a scalar times a gain when the axis pin is a single value), expressed in the engine's own gvar reader/writer so no Python runs at test time.

When every axis is pinned there is no variable space left: the call folds to instantiate_static, which bakes the same coordinates into a static font. An avar 2.0 table whose cross-axis offsets are nonzero is refused: folding that warp into the remaining axes is the documented avar2 follow-up.

[[Return to contents]](#Contents)

## instantiate_static
```v
fn instantiate_static(font_bytes []u8, coords []f64) ![]u8
```

instantiate_static bakes one design coordinate per fvar axis into a static font. coords are design units in fvar axis order; they are clamped and normalized exactly as the live instancing path does. The returned bytes are a canonical builder font: tag-sorted directory, recomputed checksums and head adjustment, with the four variation tables removed.

[[Return to contents]](#Contents)

## interpret_bytecode
```v
fn interpret_bytecode(gid u16, em_px f64) !HintedOutline
```

interpret_bytecode refuses to run a font's hint program. It always errors, with the reason, no matter what the font carries: carrying fpgm/prep is common (Amiri carries both) and needing them is the trigger, which no committed face has tripped.

[[Return to contents]](#Contents)

## is_percent_constant
```v
fn is_percent_constant(c MathConstant) bool
```

is_percent_constant reports whether a constant is one of the two script percentages rather than a design-unit measurement, which is what decides whether scaling it by the em size is meaningful.

[[Return to contents]](#Contents)

## is_woff
```v
fn is_woff(data []u8) bool
```

is_woff reports whether data starts with the WOFF1 magic.

[[Return to contents]](#Contents)

## is_woff2
```v
fn is_woff2(data []u8) bool
```

is_woff2 reports whether data starts with the WOFF2 magic.

[[Return to contents]](#Contents)

## langsys_features
```v
fn langsys_features(r &Reader, script_at int) []u16
```

langsys_features returns the feature indices a script's language system enables.

The default language system is preferred, because a font that only tags one language is describing the behaviour for text with no language tag, which is most of it. A font that lists several is asked about the default rather than about the first, because the first is whichever the compiler put there.

[[Return to contents]](#Contents)

## langsys_features_at
```v
fn langsys_features_at(r &Reader, at int) []u16
```

langsys_features_at returns the feature indices one language system enables, read at its own offset: the required feature first, then the listed ones. A required feature is not counted in featureIndexCount, so it is read from its own field and put first, since a required feature applies whether or not it is listed.

[[Return to contents]](#Contents)

## longest_ligature_of
```v
fn longest_ligature_of(l &Lookup) int
```

longest_ligature_of counts the components of the longest ligature rule a lookup holds.

It is a separate function because it runs once per lookup rather than once per position, which is the whole reason it is not written inline where it would be needed.

[[Return to contents]](#Contents)

## lookup_kind_of
```v
fn lookup_kind_of(l &Lookup, header_kind u16) u16
```

lookup_kind_of reports what a lookup turned out to hold, so that a caller filtering on the type does not have to know that the type may have come from an extension header.

A lookup whose rules were of a type this milestone does not read reports the type from its header. That is what makes an unread lookup distinguishable from an empty one: an empty one has nothing to apply and is skipped, and an unread one is left alone so the rest of the font's rules still work.

[[Return to contents]](#Contents)

## lookup_substitutes
```v
fn lookup_substitutes(l &Lookup) bool
```

lookup_substitutes reports whether a lookup holds anything this engine can apply. A lookup of any other type is left alone rather than treated as empty, because a font mixing in a rule this engine cannot read should have its other rules still work.

[[Return to contents]](#Contents)

## match_chain_position
```v
fn match_chain_position(c &ChainPosition, gids []u16, eff []int, at int) ChainMatchPositions
```

match_chain_position tests a context's pattern at one effective position in a glyph run.

The backtrack and lookahead lists are written nearest glyph first and the input list runs forwards, and none of that changes with the writing direction. at is an index into eff, the run's participating glyphs, so a lookup that skips gated marks reads what HarfBuzz reads. The returned start and positions are indices into the run, in pattern order, so a record's position indexes straight into them.

[[Return to contents]](#Contents)

## match_class_chain_rule
```v
fn match_class_chain_rule(cc &ChainClassSub2, rule &ClassChainRule, eff []int,
	items []Ligatable, at int) ?ChainMatch
```

match_class_chain_rule tests one class rule's three sequences at one effective position: backtrack classes nearest first, then the input classes after the covered first, then the lookahead classes. Positions are run indices like the coverage matcher's, so a record's position indexes straight into them.

[[Return to contents]](#Contents)

## match_class_rule
```v
fn match_class_rule(cc &ChainClass2, rule &ChainClassRule, gids []u16, eff []int, at int) ?ChainMatchPositions
```

match_class_rule tests one class rule's three sequences at an effective position. Positions are run indices like the coverage matcher's, so a record's position indexes straight into them.

[[Return to contents]](#Contents)

## match_glyph_chain_rule
```v
fn match_glyph_chain_rule(rule &GlyphChainRule, eff []int, items []Ligatable, at int) ?ChainMatch
```

match_glyph_chain_rule tests one glyph rule's three sequences at one effective position: backtrack nearest glyph first, then the input glyphs after the covered first, then the lookahead. Positions are run indices like the coverage matcher's, so a record's position indexes straight into them.

[[Return to contents]](#Contents)

## match_glyph_rule
```v
fn match_glyph_rule(rule &ChainGlyphRule, gids []u16, eff []int, at int) ?ChainMatchPositions
```

match_glyph_rule tests one glyph rule's three sequences at an effective position. Positions are run indices like the coverage matcher's, so a record's position indexes straight into them.

[[Return to contents]](#Contents)

## maybe_woff_to_sfnt
```v
fn maybe_woff_to_sfnt(data []u8) ![]u8
```

maybe_woff_to_sfnt unwraps data when it is a WOFF container and returns it unchanged otherwise, so the load path calls one function and plain sfnt bytes never pay for a copy.

[[Return to contents]](#Contents)

## multiple_lookup
```v
fn multiple_lookup(subs []MultipleSubst, gid u16) ?[]u16
```

multiple_lookup finds the sequence a covered glyph becomes, or none when no rule covers it.

A covered glyph whose sequence failed to parse is passed over rather than treated as covering nothing, which is the same choice the parser made when it left that entry empty: a rule that cannot be read is a rule that does not fire, and the next rule in the lookup still gets its turn.

[[Return to contents]](#Contents)

## mvar_delta
```v
fn mvar_delta(table MvarTable, tag string, blended []f64) !int
```

mvar_delta answers the MVAR adjustment for tag at the blend coordinates, in font units, rounded half up. An unknown tag is an error; a table with no store answers zero.

[[Return to contents]](#Contents)

## mvar_parse
```v
fn mvar_parse(table []u8) !MvarTable
```

mvar_parse parses a whole MVAR table: version, value records and store. The store offset is a uint16 from the start of the table; zero means no store, whose lookups all answer zero.

[[Return to contents]](#Contents)

## new_builder
```v
fn new_builder(version u32) Builder
```

new_builder returns an empty builder for an sfnt version such as sfnt_version_truetype (0x00010000, glyf outlines) or 'OTTO' (CFF outlines). The version travels into the header untouched; the builder never inspects it.

[[Return to contents]](#Contents)

## new_face
```v
fn new_face(data []u8) !&Face
```

new_face parses data as a font face.

[[Return to contents]](#Contents)

## new_gdef
```v
fn new_gdef(raw []u8) ?&Gdef
```

new_gdef parses the GDEF table, or returns none when the font has none.

[[Return to contents]](#Contents)

## new_gpos
```v
fn new_gpos(raw []u8) ?&Gpos
```

new_gpos parses the GPOS table, or returns none when the font has none or it does not parse.

[[Return to contents]](#Contents)

## new_gsub
```v
fn new_gsub(raw []u8, gdef ?&Gdef) ?&Gsub
```

new_gsub parses the GSUB table, or returns none when the font has none or it does not parse. A font without usable substitution is a font whose letters stay in their base shape, which is a degraded rendering rather than a broken one, so this never fails.

gdef is the same font's glyph definition table, and is needed at match time rather than at parse time, which is why it is held rather than resolved into the rules here.

The parameter is named raw rather than data because data is a field name in this module, and a local shadowing a type name makes V resolve methods on the type instead of the value, which compiles into a table read that returns nothing.

[[Return to contents]](#Contents)

## new_kern
```v
fn new_kern(raw []u8) ?&KernTable
```

new_kern parses the `kern` table, or returns none when there is nothing usable in it: no table at all, a version this reader does not speak, a truncation anywhere in what it does read, or no accepted subtable left after skipping. A table that only kerns vertically is the same as no table, not an error: there is no vertical legacy path to feed it to.

Only format 0 is read. Format 2 (class-based) stays open: no measured font needs it here, and a reader verified only against tables built to match it is the fixture-matches-reader failure.

[[Return to contents]](#Contents)

## new_reader
```v
fn new_reader(data []u8) Reader
```

new_reader wraps data without copying it. The reader borrows throughout, so the slice must outlive every read.

[[Return to contents]](#Contents)

## new_shaper
```v
fn new_shaper(graphite_font GraphiteFont) GraphiteShaper
```

new_shaper seeds feature values from Feat's defaults. A font with no Feat table gets an empty vector; passes that read a feature then refuse.

[[Return to contents]](#Contents)

## no_snap_auto_hint_options
```v
fn no_snap_auto_hint_options() AutoHintOptions
```

no_snap_auto_hint_options answers the neutered fitter: every remap is the identity, so the fitted outline is exactly the scaled outline. It is the break-fix control — a pin that still passes with these options proves nothing about the hinter.

[[Return to contents]](#Contents)

## no_stem_snap_auto_hint_options
```v
fn no_stem_snap_auto_hint_options() AutoHintOptions
```

no_stem_snap_auto_hint_options keeps the zones and the grid but not the stem pairing, the narrowest control for showing that a stem edge moved.

[[Return to contents]](#Contents)

## one_at
```v
fn one_at(pos int) []int
```

one_at is an effective sequence of a single glyph, which is what a chaining record's position is: one glyph, with nothing skipped either side of it because the pattern has already decided what takes part.

It is a function rather than a one element literal because this compiler's formatter rewrites []int{pos} into a struct literal, which does not parse.

[[Return to contents]](#Contents)

## opcode_name
```v
fn opcode_name(op int) string
```

opcode_name maps an on-disk Graphite VM opcode to its published name. Names appear verbatim in refusal messages so a caller can see exactly what was not implemented.

[[Return to contents]](#Contents)

## ot_lang_tag
```v
fn ot_lang_tag(lang string) string
```

ot_lang_tag is the OpenType language tag for a caller's language: uppercased with the surrounding space tolerated, so 'urd', 'URD' and 'URD ' name one language. It is deliberately not a BCP 47 map: a two-letter code is not an OpenType tag ('ur' is not 'URD'), and a table mapping every code the way HarfBuzz does would be data no font here needs. The caller names the tag the font spells.

[[Return to contents]](#Contents)

## ot_script_tag
```v
fn ot_script_tag(tag string) string
```

ot_script_tag is the OpenType script tag for a Unicode script tag: lowercased, with the scripts OpenType files under a shared tag folded together. Hiragana has no tag of its own — a font files hiragana and katakana rules alike under kana, which is where MS Gothic keeps its vert variants and its dakuten anchors, so asking under hira finds nothing on a file that reads correctly everywhere else. Katakana, Han and Latin already arrive spelled the way the files spell them and pass through unchanged.

[[Return to contents]](#Contents)

## pair_value_size
```v
fn pair_value_size(format u16) int
```

pair_value_size is how many bytes a ValueRecord of this format occupies. The size comes from the format rather than from what was read, because a value can be present and zero, and the reader has to be stepped over to reach the next record.

All eight fields are counted, including the four VariationIndex offsets a variable font's value record may carry. Those four were missing until 2026-10-04, which meant every record after one of them was read from the wrong place: a font with a variable-font kern had its second pair read out of the middle of the first, and the words it landed on are small numbers, so nothing looked wrong. SegUIVar sets 9,430 of them and SitkaVF two — measured across all 379 faces on this machine — so the bits are exercised by real fonts even though no Device table is: the count below is zero across 2,450,058 value records. See `gpos_valuesize_test.v`, which is written as bytes for that reason.

[[Return to contents]](#Contents)

## parse_alternate_subst
```v
fn parse_alternate_subst(r &Reader, at int) ?AlternateSubst
```

parse_alternate_subst reads one AlternateSubst subtable, which is the only format it has.

The set list is indexed by coverage index, so a set that fails to parse is left empty rather than dropped: dropping it would shift every later set against the wrong covered glyph, which is a wrong glyph drawn rather than a missing rule noticed.

[[Return to contents]](#Contents)

## parse_anchor
```v
fn parse_anchor(r &Reader, at int) Anchor
```

parse_anchor reads one Anchor table: the x/y point of formats 1 through 3, ignoring the contour point and device tables that ride along. Anything else is no anchor rather than a point, which is how a missing anchor is told apart from an anchor at the origin.

[[Return to contents]](#Contents)

## parse_anchor_at
```v
fn parse_anchor_at(r &Reader, base int, offset int) Anchor
```

parse_anchor reads an Anchor table.

Format 1 is a point. Formats 2 and 3 add a contour point and device tables, both of which are about hinting and variations rather than about where the mark goes, so the coordinates are read from all three and the rest is ignored. The tables a font uses here are small, and the offsets are all bounds checked, so a malformed one costs nothing but the placement. parse_anchor_at resolves an anchor offset against the array the offset is measured from.

A zero offset means there is no anchor, and that has to be tested before the addition rather than after: adding it lands on the array itself, where the bytes read as an anchor format are the first record's own offset. Those are usually small numbers, so a missing anchor silently becomes a real anchor at a plausible-looking place instead of being reported missing. That is how a mark ends up somewhere the font never asked for.

[[Return to contents]](#Contents)

## parse_cff
```v
fn parse_cff(table []u8) !Cff
```

parse_cff parses one 'CFF ' table: the header, the Name, Top DICT, String and Global Subrs INDEXes, the Top DICT fields that locate the CharStrings, the charset and the Private dict, and the Local Subrs INDEX. Every offset is bounds-checked here so the interpreter can treat them as proven.

[[Return to contents]](#Contents)

## parse_cff2
```v
fn parse_cff2(table []u8) !Cff2
```

parse_cff2 parses one 'CFF2' table: the 5-byte header, the raw Top DICT, the Global Subrs INDEX, the FDArray and FDSelect, the CharStrings INDEX and the ItemVariationStore's region counts. Every offset is checked here.

[[Return to contents]](#Contents)

## parse_cff2_from_sfnt
```v
fn parse_cff2_from_sfnt(sfnt &Sfnt) !Cff2
```

parse_cff2_from_sfnt reads the CFF2 table of an sfnt, or refuses with CFF2 in the message when there is no such table.

[[Return to contents]](#Contents)

## parse_cff_from_sfnt
```v
fn parse_cff_from_sfnt(sfnt &Sfnt) !Cff
```

parse_cff_from_sfnt reads the CFF table of an sfnt, or refuses with the reason when there is nothing to read: CFF2 names itself, because a CFF2 font is a real font this reader cannot read rather than a font with no outlines at all.

[[Return to contents]](#Contents)

## parse_chain1
```v
fn parse_chain1(r &Reader, at int) ?ChainGlyphSub1
```

parse_chain1 reads one glyph-based ChainingContextSubst subtable in format 1.

The sets are aligned with the coverage index the way plain format 1 is: the covered first glyph selects its set, and a NULL set offset is an empty rule list kept positionally. Each rule names its three sequences as glyph ids, including every input glyph but the covered first.

[[Return to contents]](#Contents)

## parse_chain2
```v
fn parse_chain2(r &Reader, at int) ?ChainClassSub2
```

parse_chain2 reads one class-based ChainingContextSubst subtable in format 2.

Three class definitions and, per input class value, the rules for a first glyph of that class. A NULL set offset parses to an empty rule list, kept positionally so later sets stay aligned with their class value.

[[Return to contents]](#Contents)

## parse_chain3
```v
fn parse_chain3(r &Reader, at int) ?ChainContext3
```

parse_chain3 reads one ChainingContextSubst subtable in format 3.

Formats 1 and 2 are the two that need a class definition and a nested rule set, and no font this engine reads writes either, so the format is checked rather than guessed at.

[[Return to contents]](#Contents)

## parse_chain_class
```v
fn parse_chain_class(r &Reader, at int) ?ChainClass2
```

parse_chain_class reads one class-based chaining subtable in format 2.

Format 2 matches through classes plus the coverage above, and format 3 is the coverage reader below; format 1 matches through a coverage plus following glyph ids and is the glyph reader beside them. Class definitions are required; a zero offset parses to an empty table, whose every glyph is class zero — which is exactly what an absent definition means, since zero is the class of everything unnamed.

[[Return to contents]](#Contents)

## parse_chain_class_rule
```v
fn parse_chain_class_rule(r &Reader, at int) ?ChainClassRule
```

parse_chain_class_rule reads one rule of a class set: class counts and lists for the three sequences, then the positioning records.

The input count includes the first glyph, whose class selected this set, so the stored list holds every class after it. A rule that fails to parse is skipped rather than placed half-read: the next rule starts at its own offset, so one bad rule cannot shift the rest.

[[Return to contents]](#Contents)

## parse_chain_glyph
```v
fn parse_chain_glyph(r &Reader, at int) ?ChainGlyph1
```

parse_chain_glyph reads one glyph-based chaining subtable in format 1.

The sets are aligned with the coverage index the way GSUB's plain-context format 1 is: the covered first glyph selects its set, and a NULL set offset is an empty rule list kept positionally. Each rule names its three sequences as glyph ids, including every input glyph but the covered first.

[[Return to contents]](#Contents)

## parse_chain_glyph_rule
```v
fn parse_chain_glyph_rule(r &Reader, at int) ?ChainGlyphRule
```

parse_chain_glyph_rule reads one rule of a glyph set: glyph-id lists for the three sequences, then the positioning records.

The input count includes the covered first glyph, so the stored list holds every glyph after it. A rule that fails to parse is skipped rather than placed half-read: the next rule starts at its own offset, so one bad rule cannot shift the rest.

[[Return to contents]](#Contents)

## parse_chain_position
```v
fn parse_chain_position(r &Reader, at int) ?ChainPosition
```

parse_chain_position reads one chaining-context positioning subtable in format 3 (coverage only): the kind whose pattern is a list of coverages rather than classes or glyph ids. Any other format is a different reader.

[[Return to contents]](#Contents)

## parse_chain_records
```v
fn parse_chain_records(r &Reader, p int) ?ChainRecords
```

parse_chain_records reads one SubstLookupRecord array: a count followed by that many (sequence index, lookup index) pairs. All four contextual formats end their rules with one, so the bound check lives here rather than in each reader.

[[Return to contents]](#Contents)

## parse_class_chain_rule
```v
fn parse_class_chain_rule(r &Reader, at int) ?ClassChainRule
```

parse_class_chain_rule reads one rule of a class set: class counts and lists for the three sequences, then the substitution records.

The input count includes the first glyph, whose class selected this set, so the stored list holds every class after it. A rule that fails to parse is skipped rather than placed half-read: the next rule starts at its own offset, so one bad rule cannot shift the rest.

[[Return to contents]](#Contents)

## parse_class_def
```v
fn parse_class_def(r &Reader, at int) ClassDef
```

parse_class_def reads a ClassDef table in either of its two formats.

[[Return to contents]](#Contents)

## parse_cmap
```v
fn parse_cmap(data []u8) []Cmap
```

parse_cmap reads every subtable of a font's 'cmap' table, best-scored first.

[[Return to contents]](#Contents)

## parse_colr
```v
fn parse_colr(data []u8) !Colr
```

parse_colr reads a COLR table's v0 layer records: version, base records, layer records. Version 0 parses whole; version 1 parses the same v0 arrays and sets has_v1, because v1 fonts keep them for compatibility. Anything above 1, an offset outside the table, or a layer window running past the layer list is corrupt.

[[Return to contents]](#Contents)

## parse_colr_clip
```v
fn parse_colr_clip(data []u8) !ClipList
```

parse_colr_clip reads the ClipList named by a COLR v1 header. A zero clipListOffset answers an empty list: clip boxes are optional. An offset outside the table, an unknown format, a bad range, a degenerate box or a variable box with no usable store answers its reason instead of a box.

[[Return to contents]](#Contents)

## parse_colr_paints
```v
fn parse_colr_paints(data []u8) !CpColr
```

parse_colr_paints reads the v1 paint graph and its variation data. It does not touch the v0 layer records: a table carrying only them answers an empty graph. Version 0, a truncated list or an unsupported paint is an error.

[[Return to contents]](#Contents)

## parse_context1
```v
fn parse_context1(r &Reader, at int) ?Lookup
```

parse_context1 reads one plain ContextSubst subtable in format 1.

Only format 1 is read: formats 2 and 3 match through glyph classes, and no font here reaches for them. A NULL rule set offset is an empty rule list, kept positionally so later sets stay aligned with their coverage index.

[[Return to contents]](#Contents)

## parse_context2
```v
fn parse_context2(r &Reader, at int) ?ContextClass2
```

parse_context2 reads one class-based plain ContextSubst subtable in format 2.

The sets are aligned with the input class: the covered first glyph's class selects its set, and a NULL set offset is an empty rule list kept positionally. Each rule names the classes after the covered first, then its records.

[[Return to contents]](#Contents)

## parse_context3
```v
fn parse_context3(r &Reader, at int) ?ChainContext3
```

parse_context3 reads one coverage-based plain ContextSubst subtable in format 3.

Like the chaining format 3 it is a list of coverages followed by records, but with no backtrack or lookahead: the pattern is the input alone. Unlike the chaining format 3, the substitution count comes before the coverage offsets rather than after them: format, input count, substitution count, offsets, records. Reading the count from after the offsets walks into the next subtable — measured on Amiri lookup 27, whose count of 3 sits at the fourth word while the offset array's own third word happens to hold a 60, which then reads sixty records out of whatever follows.

[[Return to contents]](#Contents)

## parse_context_class_rule
```v
fn parse_context_class_rule(r &Reader, at int) ?ContextClassRule
```

parse_context_class_rule reads one rule of a class set: the classes after the covered first, then the records.

The input count includes the covered first, so the stored list holds every class after it. A rule that fails to parse is skipped rather than placed half-read: the next rule starts at its own offset, so one bad rule cannot shift the rest.

[[Return to contents]](#Contents)

## parse_context_rule
```v
fn parse_context_rule(r &Reader, at int) ?ContextRule
```

parse_context_rule reads one SubRule: the glyphs after the covered first one and the lookups to run at each matched position.

[[Return to contents]](#Contents)

## parse_coverage
```v
fn parse_coverage(r &Reader, at int) []CoverageRange
```

parse_coverage reads a Coverage table as ranges.

Format 1 lists glyphs one at a time, which becomes a range per glyph. Format 2 gives the ranges directly, which is the compact form and the one a large font uses.

[[Return to contents]](#Contents)

## parse_cpal
```v
fn parse_cpal(data []u8) !Cpal
```

parse_cpal reads a CPAL table: version 0 or 1, numPaletteEntries colors per palette, numPalettes palettes, then the color records in BGRA order.

Version 1's trailing arrays (palette type and label offsets) are not followed: they describe the palettes rather than recoloring any glyph, so ignoring them changes no layer's color. A version above 1, a first-record offset outside the table, or a palette window running past the records is corrupt, and parses as an error rather than as clamped colors.

[[Return to contents]](#Contents)

## parse_cursive
```v
fn parse_cursive(r &Reader, at int) ?Cursive
```

parse_cursive reads one CursivePos subtable, and refuses anything that is not one.

The lookup type already answers this — a cursive rule is type 3 and a single positioning is type 1 — so nothing here has to guess from the bytes. It does not guess anyway, because a font can wrap either in an extension that names its real type wrongly, and a reader that trusts that without looking is a reader that reads mark attachment as a joining rule.

The check is structural rather than lucky. In a cursive rule the anchors are a separate table written after the records, so every offset in the records points past the end of the records themselves, and what it points at declares itself an anchor. In a single positioning the word in that place is the value format, which is a small bitmask and cannot point past a value array that is already there. That is what Andalus's lookup 21 fails: its valueFormat of 3 is a valid anchor format, so the format alone does not separate the two tables and an offset read as a point lands in the middle of the value array.

[[Return to contents]](#Contents)

## parse_eblc
```v
fn parse_eblc(data []u8) !Eblc
```

parse_eblc reads an EBLC/CBLC locator: version 2.0, numSizes strikes of 48 bytes, then each strike's index-subtable array. Index format 1 (32-bit offset arrays) is read whole; formats 2-5 record their image size and are refused at glyph lookup, because their data packing is a different reader. A version that is not 2.x, an offset outside the table, or a subtable running past the end is corrupt.

[[Return to contents]](#Contents)

## parse_features
```v
fn parse_features(r &Reader, off int) []Feature
```

parse_features reads the FeatureList: every tag the font declares, with the lookups each one names. An empty or unreadable list is no features rather than an error, which is what a font with no GSUB answers.

[[Return to contents]](#Contents)

## parse_glyph_chain_rule
```v
fn parse_glyph_chain_rule(r &Reader, at int) ?GlyphChainRule
```

parse_glyph_chain_rule reads one rule of a glyph chaining set: glyph-id lists for the three sequences, then the positioning records.

The input count includes the covered first glyph, so the stored list holds every glyph after it. A rule that fails to parse is skipped rather than placed half-read: the next rule starts at its own offset, so one bad rule cannot shift the rest.

[[Return to contents]](#Contents)

## parse_gpos_lookups
```v
fn parse_gpos_lookups(r &Reader, off int) []GposLookup
```

parse_gpos_lookups reads the LookupList and the mark-to-base rules.

[[Return to contents]](#Contents)

## parse_graphite
```v
fn parse_graphite(data []u8) ?GraphiteFont
```

parse_graphite parses the five Graphite tables of the sfnt container in `data`. A font with none of them returns none. Individual malformed tables are left as none; a malformed Silf is refused outright because the shaper cannot run without it.

[[Return to contents]](#Contents)

## parse_graphite_tables
```v
fn parse_graphite_tables(sfnt &Sfnt) ?GraphiteFont
```

parse_graphite_tables is the directory half of parse_graphite, for callers that have already parsed the sfnt container.

[[Return to contents]](#Contents)

## parse_ligature
```v
fn parse_ligature(r &Reader, at int) ?LigatureRule
```

parse_ligature reads one ligature rule: the glyph it becomes and the components after the first.

[[Return to contents]](#Contents)

## parse_ligature_subst
```v
fn parse_ligature_subst(r &Reader, at int) []LigatureSet
```

parse_ligature_subst reads one LigatureSubst subtable into the sets it holds.

The offsets nest three deep and each level is relative to its own table rather than to the subtable, which is the sort of thing that reads as plausible nonsense when a level is missed: a ligature set that starts at the wrong place has a glyph count taken from a coordinate pair.

[[Return to contents]](#Contents)

## parse_lookups
```v
fn parse_lookups(r &Reader, off int) []Lookup
```

parse_lookups reads the LookupList and every rule this milestone understands.

[[Return to contents]](#Contents)

## parse_mark_glyph_sets
```v
fn parse_mark_glyph_sets(r &Reader, at int) [][]CoverageRange
```

parse_mark_glyph_sets reads a MarkGlyphSetsDef, which is a list of coverage tables.

The offsets in it are 32 bits and relative to the start of the MarkGlyphSetsDef rather than to their own entry. That is the one thing about this table a 16-bit offset could not have done: a font is allowed more coverage tables in here than fit in 64KB of 16-bit offsets.

[[Return to contents]](#Contents)

## parse_mark_to_base
```v
fn parse_mark_to_base(r &Reader, at int) ?MarkToBase
```

parse_mark_to_base reads one MarkToBasePos subtable. Only format 1 exists in the specification, so there is no second reading to try.

[[Return to contents]](#Contents)

## parse_mark_to_ligature
```v
fn parse_mark_to_ligature(r &Reader, at int) ?MarkToLigature
```

parse_mark_to_ligature reads one MarkToLigaturePos subtable. Only format 1 exists, so there is no second reading to try.

The ligature array is where this differs from a mark-to-base rule: each ligature carries one record per component, and each component carries an anchor per mark class. A ligature that does not say how many components it has is a ligature this cannot attach to. parse_mark_to_ligature reads one MarkToLigaturePos subtable. Only format 1 exists, so there is no second reading to try.

The ligature array is the part worth spelling out, because reading it wrongly is silent and every wrong reading produces a plausible looking number. From the specification it is:

LigatureArray uint16        ligatureCount Offset16      ligatureAttachOffsets[ligatureCount]

and each offset names a LigatureAttach elsewhere in the table:

LigatureAttach uint16        componentCount ComponentRecord[componentCount], each one classCount ligature and mark anchor offsets

So there is no ComponentCount in the LigatureArray at all: what sits after the count is a list of offsets, and the count each ligature has is inside the table its offset names. The offsets are from the beginning of the LigatureArray, not from the offset list and not from the LigatureAttach.

A version of this read the offsets as component counts, which gave sixty four components for a two character ligature, and then built anchors for all sixty four of them out of whatever bytes followed, every one of which was read from the wrong place. The numbers looked like counts, so nothing complained. Another version read one shared count for the whole array, which is not in the specification either. The count is per record and the record is reached through an offset.

[[Return to contents]](#Contents)

## parse_math_table
```v
fn parse_math_table(data []u8) ?MathTable
```

parse_math_table reads a MATH table. None means the bytes are not a MATH table this reader can use: too short, the wrong major version, or an offset pointing outside the bytes.

[[Return to contents]](#Contents)

## parse_multiple_subst
```v
fn parse_multiple_subst(r &Reader, at int) ?MultipleSubst
```

parse_multiple_subst reads one MultipleSubst subtable, which is the only format it has.

The sequence list is indexed by coverage index, so a sequence that fails to parse is left empty rather than dropped. Dropping it would shift every later sequence against the wrong covered glyph, which is a wrong glyph drawn rather than a missing rule noticed.

[[Return to contents]](#Contents)

## parse_pair_pos
```v
fn parse_pair_pos(r &Reader, at int) ?PairPos
```

parse_pair_pos reads one PairPos subtable, in whichever of the two formats it declares.

The format is read first because the two cannot be told apart any other way: both begin with a coverage of the first glyph, both declare the same two value formats, and both go on to write structures whose width depends on those formats, so a record cannot even be stepped over before the format is known.

They diverge at the sixth field. Format 1 has a count of PairSet tables there, and format 2 has two class definitions. Reading a format 2 subtable as format 1 takes the first class definition's offset as a count of sets, which is a small number that looks fine, and then walks offsets out of a class definition that is not an array of them. The result is thousands of pair records with numbers in them that are not kerning.

[[Return to contents]](#Contents)

## parse_pair_set
```v
fn parse_pair_set(r &Reader, at int, vf1 u16, vf2 u16) ?PairSet
```

parse_pair_set reads one PairSet: a count, then that many records.

A record is three things in a row and no more: the second glyph, the value for the first glyph, and the value for the second. The second glyph is a glyph id rather than an index into anything, and the records are ordered by it.

This is the shape the bytes have, which is not the shape the specification's prose suggests. The specification describes the second glyphs as an array of offsets to the records followed by an array of the records, which would put every glyph id first and every value after it. Segoe UI's Latin kerning does not do that: its first PairSet is the count 65 and then C, -40, G, -40, J, 94, O, -40, T, -147, U, -40, V, -140, each glyph immediately followed by its value, which is what fontTools reads and what its own table description says the fields are.

Reading it the other way produces a font that kerns A followed by V by +60 rather than -140, which is a gap that opens rather than one that closes and looks like a different typeface at a glance.

A PairValue here is two records, one for each glyph of the pair, and both are read even when one of them is empty. A font that gives the second glyph a value format of zero leaves its record with no fields, and the record still occupies the space the format says it does, so the reader has to step over it to reach the next pair.

[[Return to contents]](#Contents)

## parse_sbix
```v
fn parse_sbix(data []u8, num_glyphs int) !Sbix
```

parse_sbix reads an sbix table: version 1, numStrikes strike offsets, then each strike's ppem, resolution and num_glyphs+1 glyph offsets. Offsets are measured from the start of their strike; a blob shorter than the 8-byte glyph header, or an offset outside its strike, is corrupt. num_glyphs is the face's glyph count, which the table itself does not carry.

[[Return to contents]](#Contents)

## parse_script_langs
```v
fn parse_script_langs(r &Reader, script_at int, features []Feature) []ScriptLang
```

parse_script_langs reads the tagged language systems of one script: every LangSysRecord beside the default, with its tag and the features it enables. A language the font does not tag is not listed, and the caller falls back to the default language system for it.

[[Return to contents]](#Contents)

## parse_scripts
```v
fn parse_scripts(r &Reader, off int, features []Feature) []Script
```

parse_scripts reads the ScriptList and resolves each script's language system into the features it enables.

[[Return to contents]](#Contents)

## parse_sfnt
```v
fn parse_sfnt(data []u8) !Sfnt
```

parse_sfnt parses the table directory of the first font in data.

[[Return to contents]](#Contents)

## parse_sfnt_at
```v
fn parse_sfnt_at(data []u8, base int) !Sfnt
```

parse_sfnt_at parses the table directory of the font starting at base.

[[Return to contents]](#Contents)

## parse_single_position
```v
fn parse_single_position(r &Reader, resolved ResolvedSubtable) ?SinglePos
```

parse_single_position reads one SinglePos subtable, in either format.

Format 1 has one value for every covered glyph, and the value comes straight after the format that says how wide it is. There is no count of the values: the coverage already says how many glyphs there are, so a count would be redundant, and reading the first value as a count turns a value of -120 into a count of 65416 and then walks 65416 records off the end of the table. That is why the numbers this produced were the wrong ones rather than merely noisy ones, and it is a mistake worth naming because the pair tables beside it do have a count and the two sit next to each other in the same table.

Format 2 has one value for the whole coverage, a count of it, and then a run of exceptions to the end of the subtable — unless the count equals the coverage size, which is per-glyph values in coverage order with no exceptions (Noto's dist singles, Segoe UI's extension-wrapped one). The count is read and must be 1 or the coverage size; reading any other format 2 as format 1 takes that count as the number of per-glyph values, walks `glyphs` values out of a table that has one, and then reads the exception list's coverage indices as though they were records.

The exceptions run "to the end of the subtable", which is the awkward part: a lookup's subtables carry no length of their own unless they came through an extension, and one that did does. So the scan is bounded twice — by the extension's length when there is one, and always by the coverage.

The second bound is the one that matters and it is structural rather than a guess: an exception names *coverage indices*, so it cannot name more glyphs than the coverage covers. A count larger than that is not a badly-aligned record, it is the end of this table and the beginning of whatever follows, and stopping there is what keeps a format 2 subtable from reading the next lookup's bytes as exceptions.

[[Return to contents]](#Contents)

## parse_single_subst
```v
fn parse_single_subst(r &Reader, at int) ?SingleSubst
```

parse_single_subst reads one SingleSubst subtable in either of its two formats.

The coverage is reached by an offset from the start of the subtable rather than stored inline, and where that offset sits is worth a note. The specification puts the coverage offset in the second field and the delta or glyph count in the third, so the header reads

substFormat, coverage, deltaGlyphID | glyphCount, substituteGlyphIDs[]

and that reading is tried first. A reading with the two middle fields transposed is tried second, because a font that gets this wrong still renders in whatever consumes it and a text engine has no business being the one that draws the wrong glyph. In each case the coverage has to fit inside the table: the transposed reading of a spec-order table points into the coverage itself and parses a giant count out of it (Noto Bengali lookup 109 reads a count of 11748 and a delta of 11754 that way, turning raphalabeng into glyph 12033), so a coverage that runs past the buffer rejects the reading instead of drawing a wrong glyph.

[[Return to contents]](#Contents)

## placement_of
```v
fn placement_of(v PairValue) ?Offset2
```

placement_of turns a value record into an offset, or reports that the record says nothing about where the glyph goes.

A rule that says nothing about either placement is no rule, and answering it with a zero would look like a font that had decided the glyph was already in the right place.

[[Return to contents]](#Contents)

## png_box
```v
fn png_box(png []u8) !(int, int)
```

png_box reads a PNG's IHDR width and height: the 8-byte signature, then a 13-byte IHDR chunk with the dimensions at bytes 16..24. Anything else is corrupt or not a PNG, and parses as an error rather than as a zero box.

[[Return to contents]](#Contents)

## quad_to_cubic
```v
fn quad_to_cubic(o &GlyfOutline) ![]CffOp
```

quad_to_cubic converts one flattened glyf outline into absolute cubic path ops in the same shape the CFF reader returns: a move per contour, lines and curves between, and a close per contour. Empty glyphs (spaces) return no ops. end_pts must be nondecreasing and the last must name the final point; a contour with no on-curve point after implied midpoints is refused rather than guessed at.

[[Return to contents]](#Contents)

## raw_cmap_formats
```v
fn raw_cmap_formats(data []u8) []int
```

raw_cmap_formats lists the format of every subtable in a cmap table's bytes, in directory order, including the ones parse_cmap drops for being unreadable.

parse_cmap answers what the engine shapes with; this answers what the font carries. A format that appears here and not there is coverage the engine silently drops, which is what fontcheck reports.

[[Return to contents]](#Contents)

## read_coverages
```v
fn read_coverages(r &Reader, at int, p int) CoverageList
```

read_coverages reads one of a chaining context's three coverage lists.

Every offset in the list is two bytes and relative to the start of the subtable. A coverage that does not parse is kept as an empty entry rather than dropped, because these lists are positional: the third input coverage belongs to the third input glyph whatever happens to the first two, and dropping a bad one would match every glyph after it against the wrong rule.

[[Return to contents]](#Contents)

## read_device
```v
fn read_device(r &Reader, at int, limit int) ?Device
```

read_device parses one Device table at `at`, bounded by `limit`, which is the exclusive end of whatever encloses the table — the buffer's own length, or the extension wrapper's bound the way the SinglePos format 2 scan bounds itself. A table that overruns its bound is read as far as it goes rather than refused, because a truncated table still corrects the sizes its bytes cover.

A 0x8000 format is a VariationIndex, which names a delta-set index in the item variation store rather than carrying deltas, and resolves to zero at the default instance — the only instance this engine shapes. It is not a Device table and reads as none here.

[[Return to contents]](#Contents)

## read_ift_header
```v
fn read_ift_header(data []u8) !IftHeader
```

read_ift_header decodes the `IFT ` header, refusing any version or format this implementation does not understand.

[[Return to contents]](#Contents)

## read_iftp
```v
fn read_iftp(data []u8) !IftpTable
```

read_iftp decodes an `IFTP` format 1 dictionary. The count is bounds-checked against the table before any entry is read, and each entry's data range is checked against the table with i64 arithmetic so no offset+length wrap can slip through.

[[Return to contents]](#Contents)

## read_pair_value
```v
fn read_pair_value(r &Reader, at int, format u16) PairValue
```

read_pair_value reads one ValueRecord, which is a variable-length structure: each bit of the value format says one field is there, and the fields come in a fixed order when they are.

The order is the order the format's bits are numbered in, which is placement before advance and x before y: xPlacement, yPlacement, xAdvance, yAdvance. The device or variation table offsets follow, and are skipped rather than kept, because a hint that a pair is tighter at one size than another is a refinement this engine does not apply.

Reading the fields without consulting the format produces a record of the right length and the wrong numbers: a font that only writes xAdvance yields a record whose xPlacement is the kerning value, which is the same number in the wrong place and produces a letter that has moved rather than a gap that has closed.

[[Return to contents]](#Contents)

## resolve_clip_box
```v
fn resolve_clip_box(c &CpColr, b ClipBox, coord f64) !ClipBox
```

resolve_clip_box answers the box at coord: a static box passes through, a variable box gets its four outward-rounded edges. A box that degenerates at this instance is refused rather than painting nothing with a misleading box.

[[Return to contents]](#Contents)

## resolve_gpos_subtable
```v
fn resolve_gpos_subtable(r &Reader, kind u16, at int) ResolvedSubtable
```

resolve_gpos_subtable follows an extension lookup to the table it wraps.

Fonts wrap their positioning rules in extensions for the same reason they wrap substitution rules, so ignoring the wrapper would leave every mark at the pen position.

[[Return to contents]](#Contents)

## resolve_subtable
```v
fn resolve_subtable(r &Reader, kind u16, at int) ResolvedSubtable
```

resolve_subtable follows an extension lookup to the table it wraps.

Following it is not optional. Dubai, Majalla and several other Arabic fonts on Windows put their positional rules inside extension lookups, so ignoring the wrapper would leave every letter in its base shape while the font looked perfectly reasonable to a parser that only understood the older lookup types.

[[Return to contents]](#Contents)

## single_lookup
```v
fn single_lookup(subs []SingleSubst, gid u16) ?u16
```

single_lookup finds the first rule that covers gid and returns the glyph it becomes.

[[Return to contents]](#Contents)

## spans_pair
```v
fn spans_pair(c &ChainPosition, m ChainMatchPositions, left int, right int) bool
```

spans_pair reports whether a matched pattern is about the pair the caller named.

A pattern reaches further than the pair it is about: a backtrack glyph sits before it and a lookahead glyph after it. So the rule is this pair's rule when the span the pattern covers, from its first input glyph back by the number of backtrack glyphs to its last forward by the lookahead ones, includes either of the two named glyphs. A pattern of one glyph with one backtrack covers two positions, and the pair the caller asked about is inside them.

The check is one or the other rather than both, and that is the distinction worth writing down: a pattern naming both glyphs is about the pair, and a pattern naming one and reaching the other as its context is about one of them with a condition. Requiring both would throw away every rule with a backtrack, and requiring neither would let any rule in the run apply to any pair.

[[Return to contents]](#Contents)

## spans_run
```v
fn spans_run(lo int, hi int, left int, right int) bool
```

spans_run reports whether a matched pattern is about the pair the caller named, from the run indices of its first and last covered glyph. It is the effective-sequence form of spans_span below: where a gated lookup skips marks, backtrack and lookahead lengths count participating glyphs rather than run positions, so the span is read off the match instead of computed from the lengths.

The check is one or the other rather than both, and that is the distinction worth writing down: a pattern naming both glyphs is about the pair, and a pattern naming one and reaching the other as its context is about one of them with a condition. Requiring both would throw away every rule with a backtrack, and requiring neither would let any rule in the run apply to any pair.

[[Return to contents]](#Contents)

## spans_span
```v
fn spans_span(backtrack_len int, lookahead_len int, m ChainMatchPositions, left int, right int) bool
```

spans_span reports whether a matched pattern is about the pair the caller named, from the lengths of its backtrack and lookahead rather than from a coverage rule. Coverage and class patterns share it, because a span is a span whichever table named it.

[[Return to contents]](#Contents)

## splice
```v
fn splice(items []Ligatable, sub Substitution) []Ligatable
```

splice applies a substitution's edits to a run.

[[Return to contents]](#Contents)

## textfont_dump
```v
fn textfont_dump(data []u8) !string
```

textfont_dump renders the sfnt container in data as textfont text. Every table travels as raw bytes, and the parsed tables additionally travel as `begin`/`end` blocks grouped after all table lines, in directory order.

[[Return to contents]](#Contents)

## textfont_load
```v
fn textfont_load(text string) ![]u8
```

textfont_load rebuilds the sfnt file a textfont dump describes. The layout is the stored layout: directory in dump order, tables at stored offsets, everything else zero. Checksums and head.checkSumAdjustment are recomputed, the way subset/build_font and the WOFF writers do it. Parsed `begin` blocks after the table lines rebuild to bytes that must equal their raw line, or the load is refused; a table with no block loads from its raw line alone.

[[Return to contents]](#Contents)

## var_apply_avar
```v
fn var_apply_avar(segments [][]AvarSegment, normalized []f64) []f64
```

var_apply_avar warps normalized coordinates through `avar` segments.

Each axis is handled on its own: an exact mapping hit answers directly, otherwise the two mappings bracketing the value interpolate linearly between their outputs (`piecewiseLinearMap` in fontTools). Values outside the mapped range hold the nearest end; after normalization the input is already clamped to -1..1, and every `avar` spans that range, so the hold is unreachable on real fonts and exists only so a short table cannot send a coordinate somewhere unmapped. An empty segment list is the identity: a font with no `avar` warps nothing.

[[Return to contents]](#Contents)

## var_apply_deltas
```v
fn var_apply_deltas(xs []int, ys []int, dx []i64, dy []i64) ([]int, []int, int)
```

var_apply_deltas adds rounded total deltas onto a base outline: each point moves by its total rounded half up, and the advance shift is the rounded difference of the two horizontal phantom totals, the way `_setCoordinates` derives the advance from right minus left (the bases already differ by the base advance, so only the delta difference remains).

[[Return to contents]](#Contents)

## var_blend_coords
```v
fn var_blend_coords(axes []VariableAxis, avar []u8, coords []f64) ![]f64
```

var_blend_coords runs the whole design-to-blend mapping: normalize, then warp. The result is what each `gvar` tuple tent is evaluated at, the blend coordinates to FreeType design ones.

[[Return to contents]](#Contents)

## var_divfix
```v
fn var_divfix(a i64, b i64) i64
```

var_divfix divides two 16.16 fixed-point numbers the way FT_DivFix does: the quotient rounds half away from zero on the magnitude. It is the slope of the IUP ramp, and the rounding is load-bearing: truncating instead lands interpolated points a unit below FreeType, which the sweep pins.

[[Return to contents]](#Contents)

## var_fixed_to_int
```v
fn var_fixed_to_int(x i64) int
```

var_fixed_to_int rounds a 16.16 delta to integer units the way FT_fixedToInt does: half up, towards positive infinity. This is the last step of instancing, applied once to the summed total, and it is what the rasterizer integer points need.

[[Return to contents]](#Contents)

## var_gvar_deltas
```v
fn var_gvar_deltas(gvar []u8, axis_tags []string, gid int, blended []f64, base_xs []int, base_ys []int, end_pts []int) !([]i64, []i64)
```

var_gvar_deltas answers one glyph's x and y tuple deltas at blended coordinates: one entry per outline point, in 26.6 units. Mismatched inputs are an error, not a partial answer, because a delta list of the wrong length would move the wrong points.

[[Return to contents]](#Contents)

## var_instance_glyph
```v
fn var_instance_glyph(glyf []u8, loca []u8, gvar []u8, avar []u8, axes []VariableAxis, gid int, coords []f64, long_loca bool) !InstancedOutline
```

var_instance_glyph instances one glyph at design coordinates: read its uninterpolated points, blend the coordinates, apply `gvar`, round once.

The coordinates run in `fvar` axis order and are design units, the numbers a caller passes to `FT_Set_Var_Design_Coordinates`. `long_loca` says the `loca` format (head indexToLocFormat of 1), and an empty `gvar` answers the uninterpolated outline, which is what a caller that only wants points gets for a static font. Composites instance through `var_instance_recursive`: each component at the same blend, offsets adjusted by the composite's own `gvar` deltas, phantom points honored.

[[Return to contents]](#Contents)

## var_instance_glyph_blended
```v
fn var_instance_glyph_blended(glyf []u8, loca []u8, gvar []u8, axes []VariableAxis, gid int, blended []f64, long_loca bool) !InstancedOutline
```

var_instance_glyph_blended is the same instancing with the avar-warped blend already computed. The caller that holds prepared per-face state can pass it directly instead of re-parsing avar and re-normalizing per glyph.

[[Return to contents]](#Contents)

## var_loca_range
```v
fn var_loca_range(loca []u8, glyf_len int, gid int, long_loca bool) !(int, int)
```

var_loca_range answers the `glyf` byte range of one glyph from `loca`. Short `loca` stores half offsets; long stores full ones. A glyph id the table does not cover, or a range reaching past the outlines, is an error rather than a slice the caller cannot trust.

[[Return to contents]](#Contents)

## var_mulfix
```v
fn var_mulfix(a i64, b i64) i64
```

var_mulfix multiplies two 16.16 fixed-point numbers the way FT_MulFix does: sign-symmetric, rounding half away from zero on the magnitude. Every scaled gvar delta goes through it, so each tuple product is exact to the rasterizer bit rather than exact in floating point and rounded later, which differ once the IUP divides them again.

[[Return to contents]](#Contents)

## var_normalize_coords
```v
fn var_normalize_coords(axes []VariableAxis, coords []f64) ![]f64
```

var_normalize_coords clamps design coordinates to the `fvar` range and normalizes them to -1..1 around the default.

A coordinate below the minimum or above the maximum is clamped, the way `normalizeValue` clamps without extrapolation: asking past the end of an axis holds the end rather than inventing deltas beyond it. A coordinate at the default normalizes to exactly 0.0, which is what makes the default instance come out uninterpolated.

[[Return to contents]](#Contents)

## var_ot_round
```v
fn var_ot_round(x f64) int
```

var_ot_round rounds half up, towards positive infinity.

This is `otRound` from fontTools and the rounding the OpenType specification requires when converting variation scalars to fixed point: fractional values of 0.5 and higher take the next higher integer, everything else truncates. In particular -43.5 rounds to -43, not -44, which is what makes the mid-weight pins land where FreeType puts them.

[[Return to contents]](#Contents)

## var_read_avar
```v
fn var_read_avar(avar []u8, axis_count int) ![][]AvarSegment
```

var_read_avar reads the `avar` segment mappings, one list per axis in `fvar` order. An empty table answers empty, which `var_apply_avar` reads as the identity warp. A table whose axis count disagrees with `fvar` is refused rather than zipped: pairing one axis warp with another axis coordinates reads the wrong warp for every coordinate.

Both 1.0 and 2.0 tables are read. The v2 header carries the same uint16 axisCount at byte 6 and the same per-axis segment maps as v1; it adds two uint32 offsets to a delta-set index map and an item variation store, which let one axis warp depend on another. A v2 table whose two offsets are both zero is a plain per-axis warp and is read exactly like v1. A v2 table with either offset set is refused rather than read as if the cross-axis warp did not exist (instancing that shape is the avar2 follow-up, see instancer.v).

[[Return to contents]](#Contents)

## var_read_glyph_points
```v
fn var_read_glyph_points(glyf []u8, start int, stop int) !([]int, []int, []int)
```

var_read_glyph_points reads one simple glyph outline points and contour ends.

The flags unpack the way TrueType packs them: short-vector bits give one byte per coordinate (adding when the same-bit is set, subtracting when it is not), otherwise the coordinate repeats the last one or arrives as a full int16, and the repeat bit fans one flag byte out over several points. Only the coordinates come back; the on-curve bits do not matter here because instancing moves every point the same way regardless of kind.

A composite is refused: it names other glyphs rather than points, and instancing it means instancing each component and re-hanging the offsets, which is a follow-up. An empty glyph (zero-length range, or zero contours) answers empty, which instances to empty.

[[Return to contents]](#Contents)

## var_scalar_fixed
```v
fn var_scalar_fixed(scalar f64) i64
```

var_scalar_fixed converts a tent scalar to the 16.16 factor FreeType multiplies with: rounded half away from zero, the way the chained FT_MulDiv scaling factors come out on single-axis fonts. A zero scalar stays zero, which is what skips inactive tuples. Multi-axis products chain their rounding per axis inside FreeType and round once here, which can differ by one last-place unit; the corpus faces are single-axis, so no committed pin can tell them apart.

[[Return to contents]](#Contents)

## woff2_rebuild_glyf_loca
```v
fn woff2_rebuild_glyf_loca(data []u8, loca_orig int) !([]u8, []u8, int)
```

woff2_rebuild_glyf_loca decodes the transformed glyf table and returns the plain glyf bytes, the loca bytes and the transform's index format. loca length must equal the reconstructed length the directory claims; the glyf length is intentionally unchecked (see above). Public because the WOFF2 tests pin it directly: no single committed font covers every transform.

[[Return to contents]](#Contents)

## woff2_rebuild_hmtx
```v
fn woff2_rebuild_hmtx(data []u8, glyf []u8, loca []u8, hhea []u8, num_glyphs int, index_format int, hmtx_orig int) ![]u8
```

woff2_rebuild_hmtx undoes the hmtx transform: advances, then side bearings, with missing arrays taken from the glyph xMins the glyf rebuild produced. The rebuilt table must equal the reconstructed length the directory claims. Public for the same direct-pinning reason as the glyf rebuild: no committed font exercises the transformed hmtx path.

[[Return to contents]](#Contents)

## woff2_to_sfnt
```v
fn woff2_to_sfnt(data []u8) ![]u8
```

woff2_to_sfnt rebuilds the plain sfnt a WOFF2 file wraps. Every length in the header and directory is checked against the file before it is trusted; the brotli stream is capped at the total the directory claims, so a decompression bomb errors instead of allocating; and every inflated table is checked against the length the directory claims, so corrupt input errors rather than building a font out of the wrong bytes.

[[Return to contents]](#Contents)

## woff2_write
```v
fn woff2_write(data []u8) ![]u8
```

woff2_write turns a plain sfnt into a WOFF2 container. Unsupported input is refused with a reason instead of producing a file that only looks valid.

[[Return to contents]](#Contents)

## woff_to_sfnt
```v
fn woff_to_sfnt(data []u8) ![]u8
```

woff_to_sfnt rebuilds the plain sfnt a WOFF1 file wraps: a 12-byte header, a 16-byte directory entry per table, and the inflated tables 4-byte aligned. Every length in the WOFF header is checked against the file before it is trusted, and every inflated table is checked against the origLength the header claims, so corrupt input errors rather than building a font out of the wrong bytes.

[[Return to contents]](#Contents)

## write_ift_header
```v
fn write_ift_header(h IftHeader) ![]u8
```

write_ift_header emits the 12-byte `IFT ` header. It applies the same checks as read_ift_header: a caller cannot write a header that this reader, or the application path, would refuse.

[[Return to contents]](#Contents)

## write_iftp
```v
fn write_iftp(t IftpTable) ![]u8
```

write_iftp emits a canonical `IFTP` format 1 table: entries sorted by tag, blobs packed after the entry array with 4-byte padding. The writer refuses the same malformed inputs the reader does, so a written table always reads back to an equivalent dictionary.

[[Return to contents]](#Contents)

## write_simple_glyph
```v
fn write_simple_glyph(o &GlyfOutline) ![]u8
```

write_simple_glyph encodes a converted outline with the instancer's glyf writer: 10-byte header, contour ends, instructionLength 0, RLE flags, then x and y deltas with even-offset padding applied by the loca builder.

[[Return to contents]](#Contents)

## AutoHintKind.from
```v
fn AutoHintKind.from[W](input W) !AutoHintKind
```

from returns the `AutoHintKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## CffOpKind.from
```v
fn CffOpKind.from[W](input W) !CffOpKind
```

from returns the `CffOpKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## ColrV1PaintKind.from
```v
fn ColrV1PaintKind.from[W](input W) !ColrV1PaintKind
```

from returns the `ColrV1PaintKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## CpKind.from
```v
fn CpKind.from[W](input W) !CpKind
```

from returns the `CpKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## HintMode.from
```v
fn HintMode.from[W](input W) !HintMode
```

from returns the `HintMode` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## JoiningForm.from
```v
fn JoiningForm.from[W](input W) !JoiningForm
```

from returns the `JoiningForm` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## MathConstant.from
```v
fn MathConstant.from[W](input W) !MathConstant
```

from returns the `MathConstant` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## AutoHintKind
```v
enum AutoHintKind {
	kind_none
	kind_baseline
	kind_x_height
	kind_cap_height
	kind_stem
	kind_grid
}
```

AutoHintKind records why a level landed where it did. It is part of the returned report, so a caller can pin a baseline snap without guessing from coordinates alone.

[[Return to contents]](#Contents)

## CffOpKind
```v
enum CffOpKind {
	move_to
	line_to
	curve_to
	close_path
}
```

CffOpKind is one path command a charstring can draw.

[[Return to contents]](#Contents)

## ColrV1PaintKind
```v
enum ColrV1PaintKind {
	solid
	glyph
	colr_glyph
	layers
}
```

ColrV1PaintKind selects the paint node a ColrV1Paint describes. Only the four kinds this slice reads are writable: PaintSolid, PaintGlyph, PaintColrGlyph and PaintColrLayers.

[[Return to contents]](#Contents)

## CpKind
```v
enum CpKind {
	solid
	var_solid
	linear
	var_linear
	radial
	var_radial
	sweep
	var_sweep
	glyph
	colr_glyph
	layers
	transform
}
```

CpKind is the caller-facing kind of one paint node.

[[Return to contents]](#Contents)

## HintMode
```v
enum HintMode {
	hint_none
	hint_grid
	// hint_bytecode runs the TrueType interpreter when the face carries a
	// program. It is opt-in: x and advances are reference-exact, y is not
	// (a twilight-zone CVT/MIAP gap remains, recorded in font/bytecode.v).
	hint_bytecode
}
```

HintMode selects whether a hint request grid-fits. There are two arms and no bytecode arm: hint_none answers the unhinted stb box and ink, hint_grid answers the autohinter's. A bytecode request is interpret_bytecode, which errors by design.

[[Return to contents]](#Contents)

## JoiningForm
```v
enum JoiningForm {
	isolated = 0
	final    = 1
	initial  = 2
	medial   = 3
}
```

JoiningForm is one of the four shapes a letter can take. The ordinals have to match the generated arabic_form_names table.

[[Return to contents]](#Contents)

## MathConstant
```v
enum MathConstant {
	script_percent_scale_down                     = 0
	script_script_percent_scale_down              = 1
	delimited_sub_formula_min_height              = 2
	display_operator_min_height                   = 3
	math_leading                                  = 4
	axis_height                                   = 5
	accent_base_height                            = 6
	flattened_accent_base_height                  = 7
	subscript_shift_down                          = 8
	subscript_top_max                             = 9
	subscript_baseline_drop_min                   = 10
	superscript_shift_up                          = 11
	superscript_shift_up_cramped                  = 12
	superscript_bottom_min                        = 13
	superscript_baseline_drop_max                 = 14
	sub_superscript_gap_min                       = 15
	superscript_bottom_max_with_subscript         = 16
	space_after_script                            = 17
	upper_limit_gap_min                           = 18
	upper_limit_baseline_rise_min                 = 19
	lower_limit_gap_min                           = 20
	lower_limit_baseline_drop_min                 = 21
	stack_top_shift_up                            = 22
	stack_top_display_style_shift_up              = 23
	stack_bottom_shift_down                       = 24
	stack_bottom_display_style_shift_down         = 25
	stack_gap_min                                 = 26
	stack_display_style_gap_min                   = 27
	stretch_stack_top_shift_up                    = 28
	stretch_stack_bottom_shift_down               = 29
	stretch_stack_gap_above_min                   = 30
	stretch_stack_gap_below_min                   = 31
	fraction_numerator_shift_up                   = 32
	fraction_numerator_display_style_shift_up     = 33
	fraction_denominator_shift_down               = 34
	fraction_denominator_display_style_shift_down = 35
	fraction_numerator_gap_min                    = 36
	fraction_num_display_style_gap_min            = 37
	fraction_rule_thickness                       = 38
	fraction_denominator_gap_min                  = 39
	fraction_denom_display_style_gap_min          = 40
	skewed_fraction_horizontal_gap                = 41
	skewed_fraction_vertical_gap                  = 42
	overbar_vertical_gap                          = 43
	overbar_rule_thickness                        = 44
	overbar_extra_ascender                        = 45
	underbar_vertical_gap                         = 46
	underbar_rule_thickness                       = 47
	underbar_extra_descender                      = 48
	radical_vertical_gap                          = 49
	radical_display_style_vertical_gap            = 50
	radical_rule_thickness                        = 51
	radical_extra_ascender                        = 52
	radical_kern_before_degree                    = 53
	radical_kern_after_degree                     = 54
	radical_degree_bottom_raise_percent           = 55
}
```

MathConstant is one of the 56 MATH constants, in table order. The first two are percentages (a value of 70 is seventy percent); the next two are plain heights; the rest are design units in MathValueRecords whose device offsets are not followed.

[[Return to contents]](#Contents)

## AlternateSubst
```v
struct AlternateSubst {
pub mut:
	// ranges is the coverage, which indexes the sets below.
	ranges []CoverageRange
	// sets is one list of alternates per covered glyph, in coverage order.
	sets [][]u16
}
```

AlternateSubst is one rule that offers a covered glyph several replacements and lets the caller choose.

In shaping the choice is not really a choice: the first alternate is the one the font wants, and the rest are the variants a character palette or a user picks between. So this is read as a single substitution whose replacement is the first of the list, and the other alternates are kept because a caller that does want to choose should not have to reparse the font to do it.

It matters more than it sounds. Arabic Typesetting puts its final forms under this type rather than under a single substitution, so a shaper that does not read it draws every final form in Arabic Typesetting as its isolated letter, and there is no error to notice that by.

[[Return to contents]](#Contents)

## Anchor
```v
struct Anchor {
pub mut:
	x      i32
	y      i32
	exists bool
}
```

Anchor is one attachment point on a glyph, in design units.

An anchor that is not there is different from an anchor at the origin, which is why this carries a flag: the first is "this font says nothing", and drawing a mark at the origin because the font was silent would be a lie about the font.

[[Return to contents]](#Contents)

## AutoHintLevel
```v
struct AutoHintLevel {
pub mut:
	old_px   f64
	new_px   f64
	lo_px    f64
	hi_px    f64
	segments int
	kind     AutoHintKind
}
```

AutoHintLevel is one horizontal or vertical feature of the outline, before and after the fit. lo_px/hi_px are its extent along the other axis, which is how overlapping levels are recognised as the two sides of a stem.

[[Return to contents]](#Contents)

## AutoHintOptions
```v
struct AutoHintOptions {
pub mut:
	baseline_snap         bool = true
	blue_snap             bool = true
	stem_snap             bool = true
	grid_levels           bool = true
	stem_min_px           f64  = 0.6
	stem_max_px           f64  = 5.0
	zone_tolerance_px     f64  = 1.0
	baseline_tolerance_px f64  = 0.5
	level_tolerance_px    f64  = 0.25
	min_gap_px            f64  = 0.35
	subrows               int  = 16
}
```

AutoHintOptions is the whole configuration of the fitter. Every field is a value, not a global: two callers can fit with different options in either order and neither changes the other's outline. The defaults are measured against the corpus pins; the tolerances are deliberately in pixels, since a blue zone is a distance on the raster, not in design units.

[[Return to contents]](#Contents)

## AutoHintStem
```v
struct AutoHintStem {
pub mut:
	bottom    int
	top       int
	old_width f64
	new_width f64
}
```

AutoHintStem is a pair of levels with overlapping extents whose distance was rounded to a whole pixel width. The indices refer to the report's level array, so a caller can see exactly which edges were paired.

[[Return to contents]](#Contents)

## AutoHintedOutline
```v
@[heap]
struct AutoHintedOutline {
pub mut:
	xs       []f64
	ys       []f64
	on_curve []bool
	end_pts  []int
	scale    f64
	upm      int
	x_levels []AutoHintLevel
	y_levels []AutoHintLevel
	stems    []AutoHintStem
}
```

AutoHintedOutline is one glyph's fitted outline in pixel space, y positive up, with the original on-curve flags and contour ends. The coordinates are fractional where a curve needs them and exact integers at snapped levels.

[[Return to contents]](#Contents)

## is_empty
```v
fn (o &AutoHintedOutline) is_empty() bool
```

is_empty reports whether the face had an outline to fit.

[[Return to contents]](#Contents)

## n_points
```v
fn (o &AutoHintedOutline) n_points() int
```

n_points answers how many fitted points the outline carries.

[[Return to contents]](#Contents)

## n_contours
```v
fn (o &AutoHintedOutline) n_contours() int
```

n_contours answers how many contours the outline carries.

[[Return to contents]](#Contents)

## bounds
```v
fn (o &AutoHintedOutline) bounds() (f64, f64, f64, f64)
```

bounds answers the inclusive fitted-point bounds in pixels, before curve flattening. The rasterizer widens to whole pixels for the ink box.

[[Return to contents]](#Contents)

## AvarSegment
```v
struct AvarSegment {
pub:
	from f64
	to   f64
}
```

AvarSegment is one `avar` mapping: normalized `from` becomes `to`.

[[Return to contents]](#Contents)

## AxisLimit
```v
struct AxisLimit {
pub:
	tag   string
	coord f64
}
```

AxisLimit pins one named axis of a variable font to a design coordinate. The tag is the four-byte fvar tag ('wght', 'wdth', ...); coord is in design units and must sit inside that axis's fvar min..max range. Axes not named stay variable.

[[Return to contents]](#Contents)

## Builder
```v
struct Builder {
mut:
	version u32
	tables  map[string][]u8
}
```

Builder holds one body per table tag plus the sfnt version for the header. The zero value is not usable: new_builder names the version.

[[Return to contents]](#Contents)

## set
```v
fn (mut b Builder) set(tag string, bytes []u8) !
```

set stores the body for a tag, replacing any body already set. The bytes are cloned, so the caller may reuse its slice. An empty body is allowed: it checksums to zero and occupies no file bytes, the way an empty table in a subset rebuild does.

[[Return to contents]](#Contents)

## build
```v
fn (b &Builder) build() ![]u8
```

build lays the tables out as an sfnt file: sorted directory, recomputed search fields, 4-aligned bodies, recomputed checksums, and the head adjustment patch. The result parses with parse_sfnt and sums to 0xB1B0AFBA; without a usable head table there is no such file, which is the error.

[[Return to contents]](#Contents)

## BytecodeOptions
```v
struct BytecodeOptions {
pub mut:
	run_program bool = true
	min_ppem    int
	// zero means no upper bound
	max_ppem int
}
```

BytecodeOptions is the whole configuration of the interpreter. run_program is the break-fix control: with it off the VM still scales the outline and rounds the phantom points the way FreeType does for an unhinted load, but executes no instruction, so any pinned difference is attributable to the program and not to the point reader. min_ppem/max_ppem are the MINPS/MAXPS bounds: those are not assigned opcodes in the TrueType instruction set (neither FreeType nor fontTools has one), so they are expressed here as an execution window instead of an invented bytecode.

[[Return to contents]](#Contents)

## BytecodeOutline
```v
struct BytecodeOutline {
pub mut:
	xs          []i64
	ys          []i64
	on_curve    []bool
	end_pts     []int
	advance     i64
	lsb         i64
	ppem        int
	program_ran bool
}
```

BytecodeOutline is one glyph's fitted points in 26.6 pixel space, y up, with the four phantom points kept separately (they are metrics, not ink).

[[Return to contents]](#Contents)

## bounds
```v
fn (o &BytecodeOutline) bounds() (i64, i64, i64, i64)
```

bounds returns the inclusive 26.6 bounds of the fitted outline points.

[[Return to contents]](#Contents)

## Cff
```v
struct Cff {
pub:
	table []u8
	// num_charstrings is the CharStrings INDEX count. For a non-CID font the
	// INDEX is GID-ordered, so this is also the number of glyphs with bytes.
	num_charstrings  int
	num_global_subrs int
	num_local_subrs  int
	// global_bias and local_bias are added to a callsubr/callgsubr operand
	// to get the real subr INDEX: 107 below 1240 subrs, 1131 below 33900,
	// 32768 above. The bias is a function of the count, not of the caller.
	global_bias int
	local_bias  int
	// The three INDEX offsets below, the charset offset and the Private
	// range are all measured from the start of the table, the way the CFF
	// specification writes them — not from the start of the file, which is
	// where the sfnt offsets point and the easy confusion to make.
	charstrings_at  int
	global_subrs_at int
	local_subrs_at  int
	charset_at      int
	private_off     int
	private_len     int
	// nominal_width and default_width are the Private DICT's nominalWidthX
	// and defaultWidthX. A charstring width is nominal plus its first value;
	// a charstring with no width takes the default. hmtx stays authoritative
	// for advances — this is what the outline consumed, kept so a reader can
	// see it rather than what the pen is moved by.
	nominal_width f64
	default_width f64
}
```

Cff is a parsed 'CFF ' table: the offsets the interpreter needs, already bounds-checked, plus the widths the Private DICT declares. The table bytes stay borrowed — the face that owns them outlives every outline drawn from one — so a Cff never copies the table, only slices it.

[[Return to contents]](#Contents)

## charstring_range
```v
fn (c &Cff) charstring_range(gid int) !(int, int)
```

charstring_range answers where a glyph's bytes sit in the table: the CharStrings INDEX is GID-ordered in a non-CID font, so glyph id is the entry number. A CID font never reaches here — parsing refused it — which is what makes the identity true wherever this is called.

[[Return to contents]](#Contents)

## charstring_raw
```v
fn (c &Cff) charstring_raw(gid int) ![]u8
```

charstring_raw answers a glyph's raw Type 2 bytes, for the tests that pin lengths and corrupt one byte to prove the refusal.

[[Return to contents]](#Contents)

## outline
```v
fn (c &Cff) outline(gid int) !CffOutline
```

outline interprets a glyph's charstring into design-space path ops. The numbers are absolute — the interpreter accumulates the relative deltas — in the font's own y-up coordinates, the way the decompiler reports them.

[[Return to contents]](#Contents)

## Cff2
```v
struct Cff2 {
pub:
	table            []u8
	num_charstrings  int
	num_global_subrs int
	global_bias      int
	charstrings_at   int
	global_subrs_at  int
	vstore_at        int
	fdarray_at       int
	fdselect_at      int
	fds              []Cff2Fd
	fd_for_gid       []int
	region_counts    []int
	// var_store is the parsed ItemVariationStore the blend operator reads
	// region scalars from; has_var_store is false when the table carries
	// none. It shares the HVAR store shape, parsed by the same reader.
	var_store     HvarVarStore
	has_var_store bool
}
```

Cff2 is a parsed 'CFF2' table. All offsets are bounds-checked here so the interpreter treats them as proven. The table bytes stay borrowed.

[[Return to contents]](#Contents)

## outline
```v
fn (c &Cff2) outline(gid int) !CffOutline
```

outline reads one glyph's CharString through its FD and returns the drawn path at the default instance: every region scalar is zero, so blend keeps the default operands.

[[Return to contents]](#Contents)

## outline_instanced
```v
fn (c &Cff2) outline_instanced(gid int, blended []f64) !CffOutline
```

outline_instanced reads one glyph's CharString through its FD and returns the drawn path at blended, the normalized coordinates the outline instances at. A length that does not match the store's axis count is a caller error; a face that never stored coordinates blends zeros, which is the default instance above.

[[Return to contents]](#Contents)

## CffOp
```v
struct CffOp {
pub:
	kind CffOpKind
	pts  []f64
}
```

CffOp is one path command with its absolute design-space coordinates: move and line carry one point, curve carries three, close carries none.

[[Return to contents]](#Contents)

## CffOutline
```v
struct CffOutline {
pub mut:
	ops       []CffOp
	width     f64
	has_width bool
}
```

CffOutline is a glyph's drawn path: the ops in order, and the width the charstring declared — nominalWidthX plus its first value when it names one, defaultWidthX when it does not.

[[Return to contents]](#Contents)

## count_kind
```v
fn (o &CffOutline) count_kind(k CffOpKind) int
```

count_kind counts the ops of one kind, which is what the pins compare: a move per contour, lines and curves between, a close per contour.

[[Return to contents]](#Contents)

## ChainApplication
```v
struct ChainApplication {
pub mut:
	// at is the index in the glyph run of the glyph to move.
	at int
	// lookup is the lookup to run at that glyph.
	lookup u16
}
```

ChainApplication is one positioning a chaining context asks for, once its pattern has matched.

It is resolved rather than raw: the record named a lookup and a glyph of the pattern, and this is that glyph's index in the run with the lookup that will move it. A caller applies it without knowing anything about contexts.

[[Return to contents]](#Contents)

## ChainClass2
```v
struct ChainClass2 {
pub mut:
	// coverage names the glyphs the first input glyph may be; unlike the GSUB
	// cousin this format gates the match on it as well as on the class.
	coverage  []CoverageRange
	backtrack ClassDef
	input     ClassDef
	lookahead ClassDef
	sets      [][]ChainClassRule
}
```

ChainClass2 is one class-based chaining subtable: three class definitions and, per input class value, the rules for a first glyph of that class. A NULL set offset parses to an empty rule list, kept positionally so later sets stay aligned with their class value.

[[Return to contents]](#Contents)

## ChainClassRule
```v
struct ChainClassRule {
pub mut:
	// backtrack are the classes to match before the first input glyph, nearest first.
	backtrack []u16
	// input are the classes to match at and after the position, past the first glyph.
	input []u16
	// lookahead are the classes to match after the last input glyph, nearest first.
	lookahead []u16
	// records is the list of positioning actions to apply once the pattern has matched.
	records []ContextRecord
}
```

ChainClassRule is one class-based chaining rule (format 2): the same three sequences as a coverage rule, named as glyph classes rather than coverage tables. The input list holds the classes after the first glyph, whose own class selected the rule set.

[[Return to contents]](#Contents)

## ChainClassSub2
```v
struct ChainClassSub2 {
pub mut:
	// coverage names the glyphs the first input glyph may be; like the class-based
	// positioning reader, this format gates the match on it as well as on the class.
	coverage  []CoverageRange
	backtrack ClassDef
	input     ClassDef
	lookahead ClassDef
	sets      [][]ClassChainRule
}
```

ChainClassSub2 is one class-based chaining subtable (type 6, format 2): three class definitions and, per input class value, the rules for a first glyph of that class. A NULL set offset parses to an empty rule list, kept positionally so later sets stay aligned with their class value.

[[Return to contents]](#Contents)

## ChainContext3
```v
struct ChainContext3 {
pub mut:
	// backtrack are the coverages to match before the first input glyph, nearest first.
	backtrack [][]CoverageRange
	// input are the coverages to match at and after the position, the first being the one a
	// record with position zero substitutes.
	input [][]CoverageRange
	// lookahead are the coverages to match after the last input glyph, nearest first.
	lookahead [][]CoverageRange
	records   []ChainRecord
}
```

ChainContext3 is a chaining context in format 3: the pattern of glyphs before, at and after the position being substituted, given as coverage tables.

Format 3 is the form every Arabic font this engine reads uses, and the reason is that it is the only context form needing neither a class definition nor an indirection. It names coverage tables directly, so matching it is a run of binary searches with no second lookup step. Formats 1 and 2 match the same three sequences through glyph ids and glyph classes; they are read too, each in its own tables beside this one.

[[Return to contents]](#Contents)

## ChainGlyph1
```v
struct ChainGlyph1 {
pub mut:
	// coverage names the glyphs the first input glyph may be.
	coverage []CoverageRange
	// sets holds the rules for a first glyph by its coverage index.
	sets [][]ChainGlyphRule
}
```

ChainGlyph1 is one glyph-based chaining subtable: a coverage for the first input glyph and one rule list per covered glyph, in coverage order. A NULL set offset is an empty rule list, kept positionally so later sets stay aligned with their coverage index.

[[Return to contents]](#Contents)

## ChainGlyphRule
```v
struct ChainGlyphRule {
pub mut:
	// backtrack are the glyphs before the first input glyph, nearest first.
	backtrack []u16
	// input are the glyphs after the first input glyph, in order.
	input []u16
	// lookahead are the glyphs after the last input glyph, nearest first.
	lookahead []u16
	// records is the list of positioning actions to apply once the pattern has matched.
	records []ContextRecord
}
```

ChainGlyphRule is one glyph-based chaining rule (format 1): the same three sequences as a coverage or class rule, named as glyph ids rather than coverages or classes. The input list holds the glyphs after the first, whose own match is the coverage that selected the rule's set.

[[Return to contents]](#Contents)

## ChainGlyphSub1
```v
struct ChainGlyphSub1 {
pub mut:
	// coverage names the glyphs the first input glyph may be.
	coverage []CoverageRange
	// sets holds the rules for a first glyph by its coverage index.
	sets [][]GlyphChainRule
}
```

ChainGlyphSub1 is one glyph-based chaining subtable (type 6, format 1): a coverage for the first input glyph and one rule list per covered glyph, in coverage order. A NULL set offset is an empty rule list, kept positionally so later sets stay aligned with their coverage index.

[[Return to contents]](#Contents)

## ChainMatch
```v
struct ChainMatch {
pub mut:
	// start is the index in the glyph list of the first input glyph.
	start int
	// positions are the indices in the glyph list of every input glyph, in pattern order, so a
	// record's position indexes straight into this.
	positions []int
	// consumed is how many glyphs the pattern spanned in total, which is the furthest input
	// glyph reached to rather than the furthest of any lookahead.
	consumed int
}
```

ChainMatch is a chaining context that has found its pattern, and where in the run it is.

[[Return to contents]](#Contents)

## ChainMatchPositions
```v
struct ChainMatchPositions {
pub mut:
	// start is the index of the first input glyph, or negative when nothing matched.
	start int
	// positions are the indices of every input glyph, in pattern order.
	positions []int
}
```

ChainMatchPositions is a context pattern that has matched and where in the run it matched.

[[Return to contents]](#Contents)

## ChainPosition
```v
struct ChainPosition {
pub mut:
	// backtrack are the coverages to match before the first input glyph, nearest first.
	backtrack [][]CoverageRange
	// input are the coverages to match at and after the position, the first being the one a record
	// with position zero positions.
	input [][]CoverageRange
	// lookahead are the coverages to match after the last input glyph, nearest first.
	lookahead [][]CoverageRange
	// records is the list of positioning actions to apply once the pattern has matched.
	records []ContextRecord
}
```

ChainPosition is a chaining context in format 3: the pattern of glyphs before, at and after the position being positioned, given as coverage tables.

Format 3 is the form most Arabic positioning rules use: coverage tables matched directly. Format 2 matches the same three sequences through glyph classes, which is what Amiri's kern chains are written in, and format 1 matches them through glyph ids, so all three are read.

[[Return to contents]](#Contents)

## ChainRecord
```v
struct ChainRecord {
pub mut:
	// position is an index into the context's input sequence. It is deliberately not an offset
	// into the glyph run, so a rule matching three input glyphs can substitute the second of
	// them and leave the other two alone.
	position int
	// lookup is the index of the lookup to run at that position, resolved against the same
	// lookup list this context came from.
	lookup u16
}
```

ChainRecord is one substitution a chaining context performs once its pattern has matched: which of the input positions it applies to, and which lookup does the work.

[[Return to contents]](#Contents)

## ChainRecords
```v
struct ChainRecords {
pub mut:
	records []ChainRecord
	next    int
}
```

ChainRecords is a SubstLookupRecord array together with where the field after it begins, which is what lets one reader hand the next its start.

[[Return to contents]](#Contents)

## ClassChainRule
```v
struct ClassChainRule {
pub mut:
	// backtrack are the classes before the first input glyph, nearest first.
	backtrack []u16
	// input are the classes after the first input glyph, in order.
	input []u16
	// lookahead are the classes after the last input glyph, nearest first.
	lookahead []u16
	// records is the list of substitutions to apply once the pattern has matched.
	records []ChainRecord
}
```

ClassChainRule is one class-based chaining rule (format 2 of lookup type 6): the same three sequences, named as glyph classes. The input list holds the classes after the first glyph, whose own class selected the rule set it came from.

[[Return to contents]](#Contents)

## ClassDef
```v
struct ClassDef {
pub mut:
	entries []ClassRangeEntry
}
```

ClassDef is a sorted set of glyph ranges carrying a class value, which is how both the glyph class table and the mark attachment class table are built.

[[Return to contents]](#Contents)

## class_of
```v
fn (c &ClassDef) class_of(gid u16) u16
```

class_of returns the class of a glyph, or 0 when the table does not cover it.

[[Return to contents]](#Contents)

## ClassRangeEntry
```v
struct ClassRangeEntry {
pub mut:
	first u16
	last  u16
	value u16
}
```

ClassRangeEntry is one span of glyphs sharing a class.

[[Return to contents]](#Contents)

## ClipBox
```v
struct ClipBox {
pub:
	start_gid u16
	end_gid   u16
	format    u8
	x_min     i16
	y_min     i16
	x_max     i16
	y_max     i16
	var_index u32
}
```

ClipBox is one parsed ClipBox with the glyph range of its ClipRecord. var_index is clip_no_var for a static box.

[[Return to contents]](#Contents)

## ClipList
```v
struct ClipList {
pub:
	boxes []ClipBox
}
```

ClipList is a parsed ClipList table in record order.

[[Return to contents]](#Contents)

## num_boxes
```v
fn (c &ClipList) num_boxes() int
```

num_boxes answers how many ClipRecords the list carries.

[[Return to contents]](#Contents)

## box_for
```v
fn (c &ClipList) box_for(gid u16) ?ClipBox
```

box_for answers the box whose inclusive glyph range contains gid, or none when the font names no clip box for it.

[[Return to contents]](#Contents)

## ClipSpec
```v
struct ClipSpec {
pub:
	start_gid u16
	end_gid   u16
	x_min     i16
	y_min     i16
	x_max     i16
	y_max     i16
	var_index u32
}
```

ClipSpec is one caller-owned ClipRecord with its ClipBox. A range of base glyph ids shares the box; ranges must be sorted and must not overlap. var_index is clip_no_var for a static (format 1) box; otherwise it is the DeltaSetIndexMap base for the four edge deltas (index + 0 .. + 3).

[[Return to contents]](#Contents)

## Cmap
```v
struct Cmap {
pub mut:
	format   int
	platform u16
	encoding u16
	// data is the whole 'cmap' table. Format 4's glyphIdArray is addressed by a
	// byte offset from each idRangeOffset slot, so the subtable cannot be read
	// without the surrounding table.
	data []u8
	// id_range_base is the absolute offset of a format 4 idRangeOffset array, which is the
	// base every idRangeOffset value is measured from.
	//
	// It is not the start of glyphIdArray, and the difference is the whole bug this field was
	// renamed for: the specification measures each offset from the address of its own slot, so
	// a segment's first entry lives segCount*2 bytes before glyphIdArray and every entry after
	// that lives correspondingly earlier than a base of glyphIdArray would put it. Reading a
	// font with this wrong does not fail, and does not obviously misbehave either: glyphIdArray
	// is a dense run of glyph indices, so reading segCount*2 bytes too far lands on a real but
	// wrong glyph, one that looks like a plausible neighbour. Dubai is a font that has this
	// wrong: its Arabic letters came out as the glyph three places along, which is why none of
	// its positional features matched anything.
	id_range_base int
	// format 0 / 6: a flat glyph array.
	glyph_ids  []u16
	first_code u16
	// format 4: segment arrays, parallel with each other.
	start_code []u16
	end_code   []u16
	id_delta   []i16
	id_range   []u16
	// format 12: sorted coverage groups.
	groups []CmapGroup
	// format 14: one record per variation selector, and the two tables those records point at.
	//
	// A format 14 subtable is not a codepoint-to-glyph map. It answers "which glyph is this codepoint
	// given the selectors that follow it", and the selector is consumed by that question rather than
	// looked up on its own, so none of this is reachable from lookup_glyph.
	selectors []VsRecord
	vs_ranges []VsRange
	vs_maps   []VsMapping
	// score orders competing subtables. Higher wins; see cmap_preference.
	score int
}
```

Cmap is a character-to-glyph mapping subtable, normalised across the formats that matter in practice (0, 4, 6 and 12).

[[Return to contents]](#Contents)

## lookup_glyph
```v
fn (c &Cmap) lookup_glyph(cp u32) ?u16
```

lookup_glyph maps a codepoint to a glyph index, or 0 when unmapped. A returned glyph is 0 for ".notdef"; a returned none means "this subtable has no opinion", so the caller can try the next one.

[[Return to contents]](#Contents)

## mapped_count
```v
fn (c &Cmap) mapped_count() int
```

mapped_count is how many codepoints this subtable gives a glyph that is not .notdef.

The walk skips .notdef because a subtable is allowed to name a character it has no glyph for, and counting those as mappings would say a font covers a character it cannot draw. That is the same distinction `glyph_grid` draws, and it is why a font's coverage number and its mapped number are two different numbers.

[[Return to contents]](#Contents)

## CmapGroup
```v
struct CmapGroup {
pub:
	start_cp  u32
	end_cp    u32
	start_gid u32
}
```

CmapGroup is one startCharCode..endCharCode span of a format 12 subtable.

[[Return to contents]](#Contents)

## CmapMapping
```v
struct CmapMapping {
pub:
	cp  u32
	gid u16
}
```

CmapMapping is one codepoint-to-glyph mapping for build_cmap4. cp must be a BMP codepoint below 0xFFFF (0xFFFF is reserved for the terminating segment), and gid is the glyph index the codepoint answers.

[[Return to contents]](#Contents)

## Colr
```v
struct Colr {
pub:
	version       u16
	bases         []ColrBase
	has_v1        bool
	v1_nodes      []ColrV1Node
	v1_paints     map[u16]int
	v1_layers     []int
	v1_layer_list int
}
```

Colr is a parsed COLR table: the version plus every v0 base record. has_v1 is set for version 1, which carries the same v0 arrays ahead of its paint graph. v1_nodes holds the parsed graph, v1_paints maps base gid to a node index, and v1_layers lists the LayerList's paints in index order.

[[Return to contents]](#Contents)

## layers_for
```v
fn (c &Colr) layers_for(gid u16) ![]ColrLayer
```

layers_for answers base gid's layer list, or an empty list when the font names none for it. A v1-only glyph (in the paint graph but not in the v0 arrays) is refused with its reason rather than drawn as monochrome: silence would paint the wrong glyph.

[[Return to contents]](#Contents)

## is_color_glyph
```v
fn (c &Colr) is_color_glyph(gid u16) bool
```

is_color_glyph reports whether gid names a COLR base glyph.

[[Return to contents]](#Contents)

## ColrBase
```v
struct ColrBase {
pub:
	base_gid u16
	layers   []ColrLayer
}
```

ColrBase is one base glyph's layer list, in bottom-to-top paint order.

[[Return to contents]](#Contents)

## ColrLayer
```v
struct ColrLayer {
pub:
	layer_gid     u16
	palette_index u16
	is_foreground bool
}
```

ColrLayer is one COLR v0 layer: the outline glyph to draw plus which color to draw it in. is_foreground means the palette index was 0xFFFF, so the caller draws with its own foreground rather than with any palette entry.

[[Return to contents]](#Contents)

## ColrV1Base
```v
struct ColrV1Base {
pub:
	base_gid u16
	paint    ColrV1Paint
}
```

ColrV1Base is one base glyph and the root of its paint graph.

[[Return to contents]](#Contents)

## ColrV1Node
```v
struct ColrV1Node {
pub:
	format            u8
	glyph_id          u16
	palette_index     u16
	alpha             i16
	num_layers        u8
	first_layer_index u32
	children          []int
}
```

ColrV1Node is one parsed paint node. children holds node indices: a PaintGlyph's single PaintSolid, or a PaintColrLayers' layer paints in paint order. A format that needs no child has an empty list.

[[Return to contents]](#Contents)

## ColrV1Paint
```v
struct ColrV1Paint {
pub:
	kind          ColrV1PaintKind
	glyph_id      u16
	palette_index u16
	alpha         i16
	children      []ColrV1Paint
}
```

ColrV1Paint is one caller-owned paint node. glyph_id names the outline glyph for PaintGlyph and the base glyph for PaintColrGlyph; palette_index and alpha describe the PaintSolid under a PaintGlyph (alpha is a raw F2Dot14, 0x4000 = 1.0); children names the paints under PaintColrLayers.

[[Return to contents]](#Contents)

## ContextClass2
```v
struct ContextClass2 {
pub mut:
	// coverage names the glyphs the first input glyph may be.
	coverage []CoverageRange
	// input is the class definition the first glyph and every following one are
	// read against.
	input ClassDef
	// sets holds the rules for a first glyph by its coverage index.
	sets [][]ContextClassRule
}
```

ContextClass2 is one class-based plain-context subtable (type 5, format 2): a coverage for the first input glyph, one class definition, and one rule list per input class value. A NULL set offset is an empty rule list, kept positionally so later sets stay aligned with their class value.

[[Return to contents]](#Contents)

## ContextClassRule
```v
struct ContextClassRule {
pub mut:
	// input are the classes after the first input glyph, in order.
	input []u16
	// records are the lookups to run at the matched positions, position zero being
	// the covered glyph itself.
	records []ChainRecord
}
```

ContextClassRule is one class-based plain-context rule (type 5, format 2): the same three-part idea as a plain rule, with classes in place of glyphs. The input list holds the classes after the first glyph, whose own class selected the rule set it came from.

[[Return to contents]](#Contents)

## ContextRecord
```v
struct ContextRecord {
pub mut:
	// position is an index into the context's input sequence, and it is deliberately not an offset
	// into the glyph run: a rule matching three input glyphs can position the second of them and
	// leave the other two alone.
	position int
	// lookup is the lookup to run at that position, resolved against the same lookup list this
	// context came from.
	lookup u16
}
```

ContextRecord is one positioning a chaining context performs once its pattern has matched: which of the input positions it applies to, and which lookup does the work.

A record is a pair of indices and carries no value of its own. That is worth saying because the substitution side of the specification has a field here that looks like it belongs in a positioning record too, and reading it takes a word that belongs to this record instead. The whole thing then shifts by one, and the lookup index becomes whatever the sequence index should have been.

[[Return to contents]](#Contents)

## ContextRule
```v
struct ContextRule {
pub mut:
	// input are the glyphs after the first, matched in order.
	input []u16
	// records are the lookups to run at the matched positions, position zero being
	// the covered glyph itself.
	records []ChainRecord
}
```

Context1 is one plain context (type 5) subtable in format 1: a coverage naming the first glyph and, per covered glyph, the rules for what follows it.

Format 1 names glyphs directly, which is why it needs no class definition: the input is a list of glyph ids matched in order against the run, and the records name the lookups to run at each matched position. Formats 2 and 3 match through classes and are not read. The one format-1 rule in the corpus is Noto Nastaliq's lam-alef: coverage lam-medi/lam-init, input alef-fina, lookup 0 at both positions, which is what turns the pair into the .LA forms HarfBuzz draws.

[[Return to contents]](#Contents)

## CoverageList
```v
struct CoverageList {
pub mut:
	ranges [][]CoverageRange
	next   int
}
```

CoverageList is one of a chaining context's three coverage lists, together with where the field after it begins.

The position is returned rather than advanced through a mutable argument because the three lists are read in sequence from one running offset, and threading an int by reference is not something V will do.

[[Return to contents]](#Contents)

## CoverageRange
```v
struct CoverageRange {
pub mut:
	first u16
	last  u16
	// start_index is the coverage index of first. The index of a glyph inside the range is
	// start_index + (glyph - first), and it is what the substitution tables index their
	// replacements by.
	start_index int
}
```

CoverageRange is one span of the glyphs a coverage table covers. Coverage is stored as ranges rather than one entry per glyph because a font that covers a whole contiguous block would otherwise need an entry for every glyph in it.

[[Return to contents]](#Contents)

## CpAffine
```v
struct CpAffine {
pub:
	xx i32
	xy i32
	yx i32
	yy i32
	dx i32
	dy i32
}
```

CpAffine is one Affine2x3 matrix, six OpenType Fixed 16.16 values where 0x00010000 is 1.0. The transform is x' = xx*x + yx*y + dx, y' = xy*x + yy*y + dy.

[[Return to contents]](#Contents)

## CpBase
```v
struct CpBase {
pub:
	base_gid u16
	paint    CpPaint
}
```

CpBase is one base glyph and the root of its paint graph.

[[Return to contents]](#Contents)

## CpColr
```v
struct CpColr {
pub:
	nodes       []CpNode
	paints      map[u16]int
	layers      []int
	index_map   []u32
	deltas      []i16
	region_peak i16
}
```

CpColr is a parsed extended COLR table. paints maps base gid to a node index; layers lists the LayerList paints in index order. index_map holds decoded DeltaSetIndexMap entries (outer in the high 16 bits).

[[Return to contents]](#Contents)

## CpLine
```v
struct CpLine {
pub:
	extend    u8
	stops     []CpStop
	is_var    bool
	var_index u32
}
```

CpLine is a ColorLine or VarColorLine. is_var selects the record width: 6 bytes for ColorStop, 10 for VarColorStop.

[[Return to contents]](#Contents)

## CpNode
```v
struct CpNode {
pub mut:
	format        u8
	glyph         u16
	palette_index u16
	alpha         i16
	var_index     u32
	line          CpLine
	affine        CpAffine
	x0            i16
	y0            i16
	x1            i16
	y1            i16
	x2            i16
	y2            i16
	r0            u16
	r1            u16
	start_angle   i16
	end_angle     i16
	num_layers    u8
	first_layer   u32
	child         int
}
```

[[Return to contents]](#Contents)

## CpPaint
```v
struct CpPaint {
pub:
	kind          CpKind
	glyph_id      u16
	palette_index u16
	alpha         i16
	var_index     u32
	line          CpLine
	affine        CpAffine
	x0            i16
	y0            i16
	x1            i16
	y1            i16
	x2            i16
	y2            i16
	r0            u16
	r1            u16
	start_angle   i16
	end_angle     i16
	children      []CpPaint
}
```

CpPaint is one caller-owned paint node. Only fields its kind uses are meaningful; children holds a PaintGlyph fill, a PaintTransform sub-graph or PaintColrLayers' bottom-to-top layers.

[[Return to contents]](#Contents)

## CpRenderContext
```v
struct CpRenderContext {
pub:
	em_px   f64
	sub_x   i32
	sub_y   i32
	palette u16
	fg      raster.Rgba
	coord   f64
}
```

[[Return to contents]](#Contents)

## CpStop
```v
struct CpStop {
pub:
	stop_offset   i16
	palette_index u16
	alpha         i16
}
```

CpStop is one ColorStop / VarColorStop. stop_offset and alpha are F2Dot14; alpha multiplies the CPAL entry's own alpha. A VarColorStop varies offset (var_index + 0) and alpha (var_index + 1).

[[Return to contents]](#Contents)

## CpVariation
```v
struct CpVariation {
pub:
	deltas []i16
	peak   i16
}
```

CpVariation describes the single-region store the writer emits. deltas has one i16 per DeltaSetIndexMap entry; peak is the region's F2Dot14 peak. A positive coordinate scales the deltas by coord / peak clamped to 0..1.

[[Return to contents]](#Contents)

## Cpal
```v
struct Cpal {
pub:
	version  u16
	palettes [][]CpalColor
}
```

Cpal is a parsed CPAL table: the version plus one entry list per palette, each list holding num_entries colors in palette order.

[[Return to contents]](#Contents)

## num_palettes
```v
fn (c &Cpal) num_palettes() int
```

num_palettes answers how many palettes the table carries.

[[Return to contents]](#Contents)

## num_entries
```v
fn (c &Cpal) num_entries() int
```

num_entries answers how many colors one palette holds. Zero when the table carries no palette at all.

[[Return to contents]](#Contents)

## color
```v
fn (c &Cpal) color(palette u16, index u16) ?CpalColor
```

color answers palette p's entry i, or none when either is out of range. A palette index of 0xFFFF (the COLR foreground marker) is not a color in any palette, so it answers none here and the caller substitutes its own foreground.

[[Return to contents]](#Contents)

## CpalColor
```v
struct CpalColor {
pub:
	r u8
	g u8
	b u8
	a u8
}
```

CpalColor is one CPAL color entry: 8-bit straight red, green, blue, alpha. The table stores them blue-first; the struct is red-first the way callers name channels.

[[Return to contents]](#Contents)

## CqVec
```v
struct CqVec {
pub:
	x f64
	y f64
}
```

--- 14.5b: CFF/CFF2 cubic outlines → simple glyf -------------------------

CqVec is one point while a cubic is being fitted. It stays floating through the split: fontTools' fitter compares midpoints before otRound, and rounding earlier would move a control by a unit at exactly the boundary cases.

[[Return to contents]](#Contents)

## Cursive
```v
struct Cursive {
pub mut:
	// format is which of the two formats the subtable declared.
	format u16
	// ranges is the coverage of the glyphs that carry anchors.
	ranges []CoverageRange
	// marks is indexed by the glyph's coverage index.
	marks []EntryExit
}
```

Cursive is one cursive attachment rule: which glyphs carry anchors, and what they are.

The anchors are found by coverage index rather than by an offset, so a glyph is looked up the same way a mark is looked up by its class.

[[Return to contents]](#Contents)

## offset_for
```v
fn (rule &Cursive) offset_for(gid u16) ?EntryExit
```

offset_for finds the anchors of one glyph within a single rule.

[[Return to contents]](#Contents)

## CursiveAnchors
```v
struct CursiveAnchors {
pub:
	entry        Offset2
	exit         Offset2
	entry_exists bool
	exit_exists  bool
}
```

CursiveAnchors are the two ends of one glyph's joining stroke, in design units.

The two are separately optional, because a font says what a letter needs rather than what it has: the first letter of a word has an entry and no exit, the last has an exit and no entry, and a letter in the middle of a word has both. `entry_exists` and `exit_exists` say which a font actually gave, rather than a caller having to treat an absent anchor as the origin and attach a stroke that does not exist.

[[Return to contents]](#Contents)

## CursiveGlyph
```v
struct CursiveGlyph {
pub mut:
	gid u16
	x   f64
	y   f64
}
```

CursiveGlyph is a glyph as the cursive pass sees it: its gid and where it has been placed. x and y are in the same units the caller scales anchors into, the way a positioned line holds its glyphs.

[[Return to contents]](#Contents)

## CursiveStep
```v
struct CursiveStep {
pub:
	at   int
	dx   i32
	dy   i32
	prev u16
	cur  u16
}
```

CursiveStep is one adjacent pair a cursive attachment joins.

dx and dy are the design-unit displacement from the previous glyph's exit anchor to the current glyph's entry anchor. Moving the current glyph by that displacement is the whole cursive convention: the two ends coincide, so the stroke is continuous whatever the advances either side say. The run index at is the current glyph's place in the run the steps were asked about.

[[Return to contents]](#Contents)

## CvarTable
```v
struct CvarTable {
pub:
	axis_count int
	cvt_count  int
	tuples     []CvarTuple
}
```

CvarTable is a parsed cvar table: the tuples plus the shape they were parsed against.

[[Return to contents]](#Contents)

## CvarTuple
```v
struct CvarTuple {
pub:
	peak  []f64
	start []f64
	end   []f64
	// points are CVT indexes; when all_points is true the deltas cover
	// every CVT value in order and points is empty.
	points     []int
	deltas     []int
	all_points bool
}
```

CvarTuple is one cvar tuple variation: its applicability region and the CVT deltas for its points.

[[Return to contents]](#Contents)

## Device
```v
struct Device {
pub mut:
	// start and end are the smallest and largest ppem the table corrects.
	start u16
	end   u16
	// format is 1, 2 or 3: signed 2-, 4- or 8-bit deltas packed most-significant first.
	format u16
	// deltas holds one signed pixel adjustment per ppem from start, clamped to the bytes present.
	deltas []i8
}
```

Device is one size-dependent adjustment: how many pixels to add to a value at each ppem in a range. A Device table corrects the scaled design units where rounding lands a pixel off, so its deltas are pixels at a ppem, not design units, and there is one delta per size from start to end.

No font measured carries one — zero across 2,450,058 value records on this machine — so nothing in the engine applies it. This reader is the tested primitive for when one appears, in the same standing as the SinglePos format 2 reader: correct against the specification and pinned by bytes.

[[Return to contents]](#Contents)

## delta_at
```v
fn (d &Device) delta_at(ppem int) int
```

delta_at returns the pixel adjustment for ppem, or zero outside the table's range or past what its bytes cover. A ppem the table does not name is not corrected, which is the same answer as a table that never existed.

[[Return to contents]](#Contents)

## Eblc
```v
struct Eblc {
	strikes []EblcStrike
}
```

Eblc is a parsed EBLC/CBLC locator: the strikes plus where each strike's glyphs live. CBDT and EBDT share the shape; CBLC and EBLC share the bytes.

[[Return to contents]](#Contents)

## num_strikes
```v
fn (e &Eblc) num_strikes() int
```

num_strikes answers how many strikes the locator carries.

[[Return to contents]](#Contents)

## strike_for
```v
fn (e &Eblc) strike_for(ppem u16) !EblcStrike
```

strike_for answers the strike drawn for ppem. Matching is exact: a 16-ppem strike never stands in for a 17-ppem request, because embedded pixels do not scale without the caller asking (see render_embedded).

[[Return to contents]](#Contents)

## Edit
```v
struct Edit {
pub mut:
	start    int
	consumed int
	glyphs   []Ligatable
}
```

Edit is one replacement inside a run: where it starts, how many glyphs it took, and what stands there now.

consumed counts glyphs of the run rather than of the pattern, because a rule that ignores marks can match two letters that had a mark between them, and that mark is not part of the edit. The mark stays on the line.

[[Return to contents]](#Contents)

## EditSpan
```v
struct EditSpan {
pub mut:
	first int
	last  int
}
```

EditSpan is a half open range of run indices, first up to but not including last.

[[Return to contents]](#Contents)

## EmbeddedBitmap
```v
struct EmbeddedBitmap {
pub mut:
	coverage  []u8
	width     int
	height    int
	bearing_x int
	bearing_y int
	advance   int
	ppem      int
}
```

EmbeddedBitmap is one embedded strike glyph expanded to 8-bit coverage: row-major width*height bytes, 0 empty and 255 solid, in the same left/top convention GlyphBitmap uses, plus the strike it came from.

[[Return to contents]](#Contents)

## is_empty
```v
fn (b &EmbeddedBitmap) is_empty() bool
```

is_empty reports whether the glyph has no ink.

[[Return to contents]](#Contents)

## to_box
```v
fn (b &EmbeddedBitmap) to_box() raster.GlyphBitmap
```

to_box answers the strike bitmap as a GlyphBitmap box with no coverage, the embedded form of what box_only reports: left is how far the ink reaches left of the pen, top how far it reaches above the baseline.

[[Return to contents]](#Contents)

## to_bitmap
```v
fn (b &EmbeddedBitmap) to_bitmap() raster.GlyphBitmap
```

to_bitmap answers the strike bitmap as a full GlyphBitmap with coverage.

[[Return to contents]](#Contents)

## EntryExit
```v
struct EntryExit {
pub mut:
	entry Anchor
	exit  Anchor
}
```

EntryExit is one glyph's pair of cursive anchors: where its stroke enters and where it leaves.

This is the difference between a joined script and merely joined letters. A font that uses these says the pen should carry from the exit point of one letter to the entry point of the next, so two letters can be drawn at whatever spacing keeps the stroke continuous, and a letter can have a different width from the one its advance would give it.

Either anchor may be absent. A letter at the start of a word has nothing before it and some fonts give it no entry point, and a letter at the end has nothing after it and no exit point, so an absent one is a normal thing rather than a broken table.

[[Return to contents]](#Contents)

## Face
```v
struct Face {
pub mut:
	sfnt  &Sfnt
	cmaps []Cmap
	// cff2 is the parsed CFF2 table of a CFF2 face, populated in new_face so
	// the raster backend has outlines to draw; without this table a CFF2
	// face loads and shapes but has no ink. Inspection callers keep using
	// parse_cff2/parse_cff2_from_sfnt on the table bytes directly.
	// cff is the parsed CFF table of a CFF1 face, populated the same way
	// for the same reason: the raster backend reads it per glyph.
	cff2 ?&Cff2
	cff  ?&Cff
	// gsub is the font's glyph substitution table, when it has a usable one. It is how a
	// letter's Arabic shape is found, for a font that keeps its shapes in GSUB rather than
	// in the cmap.
	gsub ?&Gsub
	// gpos is the font's positioning table and gdef its glyph definition table, when it has
	// them. Together they say where a mark goes on the letter it belongs to.
	gpos ?&Gpos
	gdef ?&Gdef
	// kern is the font's legacy kerning table, when it carries a usable
	// one: horizontal format-0 pairs (see new_kern for what usable means).
	// It is read but not applied unless the caller asks: by default the
	// engine kerns from GPOS alone, which is where every font worth
	// using puts it.
	kern ?&KernTable
	// glyphs is retained for source compatibility but is no longer populated:
	// read_hmtx writes advances and lsbs directly, which is where every metric
	// accessor reads. Use those two arrays instead.
	glyphs       []GlyphMetrics
	units_per_em int
	num_glyphs   int
	// Vertical metrics, in design units.
	ascender  f64
	descender f64
	line_gap  f64
	// Typographic metrics from OS/2, preferred over hhea when present.
	typo_ascender  f64
	typo_descender f64
	typo_line_gap  f64
	has_typo       bool
	// Windows metrics: a fallback, and the box that clips the ink.
	win_ascent  f64
	win_descent f64
	// Global bounding box of the font, in design units.
	x_min f64
	y_min f64
	x_max f64
	y_max f64
	// post table: underline placement, italic angle, monospaced flag.
	underline_position  f64
	underline_thickness f64
	italic_angle        f64
	is_fixed_pitch      bool
	// OS/2 typographic extras.
	cap_height f64
	x_height   f64
	weight     int
	width      int
	// name table, filled in lazily.
	family_name string
	style_name  string
	advances    []u16
	lsbs        []i16
	// Vertical metrics from vhea/vmtx, read the same way as the horizontal ones:
	// advances and top side bearings per glyph, sharing the monospaced-tail rule.
	v_advances []u16
	v_tsbs     []i16
	// The vertical em box from vhea. Zero when the font has no vhea, which is
	// how has_vertical_metrics knows there is nothing vertical to report.
	v_ascender  f64
	v_descender f64
	v_line_gap  f64
	// vorg_default_y is the vertical origin when VORG names none explicitly for
	// a glyph, and vorg_y holds the ones it does name. With no VORG table the
	// default is the top of the vertical em box.
	vorg_default_y int
	vorg_y         map[u16]int
	units_per_em_f f64
	// var_coords holds the caller-chosen design coordinates, one per fvar
	// axis, the way an FT_Face holds what FT_Set_Var_Design_Coordinates
	// stored. Empty means the default instance. It is the only new state on
	// the face, and nothing already here reads it.
	var_coords []f64
	// Prepared variable state, computed once in set_var_coords instead of
	// re-parsing fvar/avar/HVAR on every instanced glyph. Best-effort: if any
	// parse fails, var_cache_ready stays false and the caller takes the old
	// per-glyph path.
	var_cache_ready bool
	var_cache_axes  []VariableAxis
	var_cache_blend []f64
	var_cache_hvar  ?HvarTable
}
```

Face is a loaded font: its sfnt directory and parsed tables. Everything the shaper needs to place a glyph comes from here; outlines stay in their tables until the raster backend flattens them.

Fields are mutable because they are filled in once during construction; the accessors below are the intended read path.

[[Return to contents]](#Contents)

## autohint_fit
```v
fn (f &Face) autohint_fit(gid u16, em_px f64, opt AutoHintOptions) AutoHintedOutline
```

autohint_fit grid-fits one glyph. Horizontal on-curve runs become y levels; vertical runs become x levels. Both levels sets are snapped, then used as the knots of a monotone piecewise-linear map applied to every point.

[[Return to contents]](#Contents)

## autohint_box
```v
fn (f &Face) autohint_box(gid u16, em_px f64, opt AutoHintOptions) raster.GlyphBitmap
```

autohint_box measures the fitted ink without filling it. The box is the whole-pixel envelope of the flattened outline, in stb's left/top convention (positive left is how far the ink reaches left of the pen, positive top how far above the baseline), and it carries no coverage. It answers the zero offset; a caller drawing at a quarter-pixel shift moves the box with the ink, exactly as it would for rasterize_glyph.

[[Return to contents]](#Contents)

## autohint_rasterize
```v
fn (f &Face) autohint_rasterize(gid u16, em_px f64, sub_x i32, sub_y i32, opt AutoHintOptions) raster.GlyphBitmap
```

autohint_rasterize fills the fitted outline into a bitmap. sub_x/sub_y are quarter-pixel pen offsets, the same convention rasterize_glyph uses. A fixed subrow count and a fixed traversal order make the coverage byte-for- byte repeatable; there is no early trim, so an outlined glyph never loses all of its ink to the snap.

[[Return to contents]](#Contents)

## bytecode_outline
```v
fn (f &Face) bytecode_outline(gid u16, em_px f64, opt BytecodeOptions) !BytecodeOutline
```

bytecode_outline runs the interpreter for one glyph. The returned points are 26.6, y positive up. A refusal is an error carrying the opcode or the feature that could not be honoured; it is never a half-hinted outline.

[[Return to contents]](#Contents)

## bytecode_hinted_box
```v
fn (f &Face) bytecode_hinted_box(gid u16, em_px f64, opt BytecodeOptions) !raster.GlyphBitmap
```

bytecode_hinted_box answers the same box contract as Face.hinted_box but from the interpreter's fitted points. It is separate from that method because font/hint.v is not owned by this slice; wiring it in is a ratchet step recorded in the report.

[[Return to contents]](#Contents)

## bytecode_hinted_rasterize
```v
fn (f &Face) bytecode_hinted_rasterize(gid u16, em_px f64, sub_x i32, sub_y i32, opt BytecodeOptions) !raster.GlyphBitmap
```

bytecode_hinted_rasterize draws through the interpreter and reboxes onto its own box, the same contract hinted_rasterize uses for the autohinter.

[[Return to contents]](#Contents)

## cff2_box
```v
fn (f &Face) cff2_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

cff2_box answers gid's ink box without rendering, through the interpreter and the flattener. Empty when the glyph has no ink or the face has no usable CFF2 table.

[[Return to contents]](#Contents)

## cff2_bitmap
```v
fn (f &Face) cff2_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

cff2_bitmap renders gid's outline at em_px and the caller's shift: the box from cff2_box with coverage from the same polygons, so measuring and drawing agree. The outline instances at the face's prepared blend.

[[Return to contents]](#Contents)

## cff2_render_into
```v
fn (f &Face) cff2_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int)
```

cff2_render_into fills the caller's w*h buffer with gid's outline at the caller's shift, positioned the way render_into positions stb ink: buffer pixel (dx, dy) covers the square at the shifted origin plus (dx, dy).

[[Return to contents]](#Contents)

## has_colr
```v
fn (f &Face) has_colr() bool
```

has_colr reports whether the face carries a COLR table.

[[Return to contents]](#Contents)

## has_cpal
```v
fn (f &Face) has_cpal() bool
```

has_cpal reports whether the face carries a CPAL table.

[[Return to contents]](#Contents)

## has_cblc
```v
fn (f &Face) has_cblc() bool
```

has_cblc reports whether the face carries a CBLC locator.

[[Return to contents]](#Contents)

## has_cbdt
```v
fn (f &Face) has_cbdt() bool
```

has_cbdt reports whether the face carries CBDT bitmap data.

[[Return to contents]](#Contents)

## has_eblc
```v
fn (f &Face) has_eblc() bool
```

has_eblc reports whether the face carries an EBLC locator.

[[Return to contents]](#Contents)

## has_ebdt
```v
fn (f &Face) has_ebdt() bool
```

has_ebdt reports whether the face carries EBDT bitmap data.

[[Return to contents]](#Contents)

## has_sbix
```v
fn (f &Face) has_sbix() bool
```

has_sbix reports whether the face carries an sbix table.

[[Return to contents]](#Contents)

## has_svg
```v
fn (f &Face) has_svg() bool
```

has_svg reports whether the face carries an SVG table. Presence is the refusal condition (see check_svg): the engine draws nothing from it.

[[Return to contents]](#Contents)

## has_color
```v
fn (f &Face) has_color() bool
```

has_color reports whether the face carries any color table this reader reads: COLR with CPAL, a bitmap locator with its data, or sbix. SVG alone does not count: it is refused, not read.

[[Return to contents]](#Contents)

## colr_layers
```v
fn (f &Face) colr_layers(gid u16) ![]ColrLayer
```

colr_layers answers gid's COLR layer list, or an empty list when the face has no COLR table or names none for gid. A corrupt table is an error rather than an empty list, so a damaged font never reads as monochrome.

[[Return to contents]](#Contents)

## layer_color
```v
fn (f &Face) layer_color(layer ColrLayer, palette u16, fg raster.Rgba) raster.Rgba
```

layer_color resolves one layer's color: the palette entry for ordinary layers, the caller's foreground for 0xFFFF layers, opaque white when the font names a palette entry no palette holds. White is the documented fallback rather than an error because a color glyph that fails to draw draws less than one drawn in the wrong color, and the wrong color is visible where a hole is not.

[[Return to contents]](#Contents)

## render_colr_v1
```v
fn (f &Face) render_colr_v1(gid u16, em_px f64, sub_x i32, sub_y i32, palette u16, fg raster.Rgba) !raster.ColorBitmap
```

render_colr_v1 draws gid's v1 paint graph at em_px. Unlike render_color this is fallible: an unsupported paint, a bad offset or an out-of-range palette index answers its reason instead of an empty glyph, so a caller that must not paint a wrong glyph can refuse it.

[[Return to contents]](#Contents)

## color_box
```v
fn (f &Face) color_box(gid u16, em_px f64) raster.GlyphBitmap
```

color_box answers gid's color ink box at em_px: the union of its COLR layers' box_only boxes, with no coverage, the color form of what box_only reports. A glyph with no layers answers box_only, so callers measuring a mixed line need only one call.

[[Return to contents]](#Contents)

## render_color
```v
fn (f &Face) render_color(gid u16, em_px f64, sub_x i32, sub_y i32, palette u16, fg raster.Rgba) raster.ColorBitmap
```

render_color draws gid's COLR layers at em_px into one RGBA bitmap: each layer through render_into at the caller's subpixel shift, tinted with its palette color, composited bottom to top. A glyph with a v1 paint graph takes that path instead (see render_colr_v1); a refusal there paints nothing, the same answer the old v1-only layers_for refusal gave. palette selects the CPAL palette; fg is the caller-owned foreground for 0xFFFF layers. A glyph with no layers answers its outline tinted with fg, so a mixed line renders through one call and the corpus pin (alpha equals outline coverage at opaque fg) holds exactly.

[[Return to contents]](#Contents)

## embedded_bitmap
```v
fn (f &Face) embedded_bitmap(gid u16, ppem u16) !EmbeddedBitmap
```

embedded_bitmap answers gid's strike bitmap at ppem through the CBLC/CBDT or EBLC/EBDT pair, whichever the face carries. CBLC wins when both are present: color strikes ride CBLC, and a font carrying both wrote its color there.

[[Return to contents]](#Contents)

## embedded_box
```v
fn (f &Face) embedded_box(gid u16, ppem u16, em_px f64) raster.GlyphBitmap
```

embedded_box answers gid's strike box scaled to em_px, with no coverage: the embedded form of what box_only reports. The scale is em over ppem, because strike pixels are device pixels at their own ppem.

[[Return to contents]](#Contents)

## render_embedded
```v
fn (f &Face) render_embedded(gid u16, ppem u16, em_px f64) raster.GlyphBitmap
```

render_embedded draws gid's strike bitmap scaled to em_px: nearest neighbour, because strike pixels are authored pixels and filtering them would invent ink the strike never drew. No strike, no ink.

[[Return to contents]](#Contents)

## sbix_glyph
```v
fn (f &Face) sbix_glyph(gid u16, ppem u16) !SbixGlyph
```

sbix_glyph answers gid's sbix blob at ppem, dupe chains followed.

[[Return to contents]](#Contents)

## sbix_box
```v
fn (f &Face) sbix_box(gid u16, ppem u16, em_px f64) raster.GlyphBitmap
```

sbix_box answers gid's sbix box scaled to em_px, with no coverage. PNG blobs read their box from the IHDR; 'dupe' blobs follow the chain first. The scale is em over the strike ppem, the same device-pixel reasoning as the embedded strikes.

[[Return to contents]](#Contents)

## sbix_pixels
```v
fn (f &Face) sbix_pixels(gid u16, ppem u16) ![]u8
```

sbix_pixels is the refusal half of the sbix contract: PNG/JPG/TIFF blobs carry their bytes for the caller, but decoding them needs an image decoder and there is none in this tree. The box (see sbix_box) and the raw bytes (see sbix_glyph) are answered; pixels are an error with the reason.

[[Return to contents]](#Contents)

## check_svg
```v
fn (f &Face) check_svg() !bool
```

check_svg answers whether the face's SVG table refuses rendering: false when the face has none (nothing to refuse), an error naming SVG when it carries documents. An SVG table naming no documents answers false the way an empty cmap answers no coverage: present but saying nothing.

[[Return to contents]](#Contents)

## render_colr_v1_clipped
```v
fn (f &Face) render_colr_v1_clipped(gid u16, em_px f64, sub_x i32, sub_y i32,
	palette u16, fg raster.Rgba, coord f64) !raster.ColorBitmap
```

(f &Face).render_colr_v1_clipped draws gid through the 14.7b painter and crops it to its ClipList box. coord is the normalized variation coordinate used by both the paints and a variable box. A glyph with no clip box is rendered unchanged; a malformed list or degenerate box answers its reason.

[[Return to contents]](#Contents)

## render_colr_v1_paint
```v
fn (f &Face) render_colr_v1_paint(gid u16, em_px f64, sub_x i32, sub_y i32,
	palette u16, fg raster.Rgba, coord f64) !raster.ColorBitmap
```

render_colr_v1_paint draws gid's extended v1 graph through the same Face rasterizer and compositor as 14.7a. coord is the normalized variation coordinate; empty means zero. A refusal answers its reason rather than falling back to a monochrome glyph.

[[Return to contents]](#Contents)

## read_head
```v
fn (mut f Face) read_head()
```

read_head fills the metrics the head table owns: units per em and the global ink box. A missing table or a bad magic keeps the defaults; the line-height fallback is decided where the metrics are read.

[[Return to contents]](#Contents)

## read_hhea_maxp
```v
fn (mut f Face) read_hhea_maxp()
```

read_hhea_maxp fills the horizontal metrics header: ascender, descender, line gap and the glyph count maxp reports. Either table missing leaves the matching field at its zero value, which the fallback below repairs.

[[Return to contents]](#Contents)

## read_hmtx
```v
fn (mut f Face) read_hmtx()
```

read_hmtx reads the horizontal metrics into advances and lsbs. It used to fill a third `glyphs` array first and copy each field out of it; that array was never read outside this function, so the values are written straight to the two live arrays now — one fewer allocation and two fewer copies per glyph. The truncation, tail-advance and LSB-default rules are unchanged.

[[Return to contents]](#Contents)

## read_vhea
```v
fn (mut f Face) read_vhea()
```

read_vhea reads the vertical em box. No fallback is set here: the horizontal metrics already guarantee a usable line height, and vertical presence is what has_vertical_metrics reports.

[[Return to contents]](#Contents)

## read_vmtx
```v
fn (mut f Face) read_vmtx()
```

read_vmtx reads vertical advances and top side bearings the way read_hmtx reads the horizontal ones: numOfLongVerMetrics long records, then a tail of bearings sharing the last advance.

[[Return to contents]](#Contents)

## read_vorg
```v
fn (mut f Face) read_vorg()
```

read_vorg reads the vertical origins: an explicit y per glyph where the font names one, and a default for the rest. With no VORG table the default is the top of the vertical em box — the vertical ascender when the font names one, the horizontal ascender otherwise, which read_hhea_maxp guarantees is usable.

[[Return to contents]](#Contents)

## read_os2
```v
fn (mut f Face) read_os2()
```

read_os2 fills the typographic extras: weight, width, the typo and win metrics, cap/x heights on OS/2 version 2 and up. A missing table leaves has_typo false, which is what prefers hhea in vmetrics.

[[Return to contents]](#Contents)

## read_post
```v
fn (mut f Face) read_post()
```

read_post fills the underline placement, italic angle and the monospace flag. A missing table keeps zeros, which rasterize as no slant and no underline rather than as a guess.

[[Return to contents]](#Contents)

## read_variable_axes
```v
fn (f &Face) read_variable_axes() []VariableAxis
```

read_variable_axes reads the axis records out of an `fvar` table.

This is a report about the font rather than an ability to act on it. Nothing else in the engine reads `fvar`, so a caller that reads the axes and then asks for a weight gets the default instance and no error, which is exactly the case worth being able to see coming. Reading the ranges costs nothing and is the difference between a program that knows it cannot vary and one that finds out after drawing.

The table is: uint16 majorVersion uint16 minorVersion Offset16 axesArray      measured from the beginning of the table uint16 reserved         always 2 uint16 axisCount uint16 axisSize         always 20 uint16 instanceCount uint16 instanceSize then the axis records, and the named instances after them, which are not read here.

The axis size is checked rather than assumed. A table claiming records that are not twenty bytes long is one whose axes are not the shape this reader knows, and reading them anyway would produce plausible numbers that are not the font's.

[[Return to contents]](#Contents)

## is_cff2
```v
fn (f &Face) is_cff2() bool
```

is_cff2 reports whether the face rasterizes through the CFF2 backend: the table parsed and populated in new_face. A CFF2 face has no glyf, so without this branch it would have no ink.

[[Return to contents]](#Contents)

## glyph_index
```v
fn (f &Face) glyph_index(cp rune) u16
```

glyph_index maps a codepoint to a glyph index via 'cmap'.

[[Return to contents]](#Contents)

## has_glyph
```v
fn (f &Face) has_glyph(cp rune) bool
```

has_glyph reports whether the font maps cp to something other than .notdef.

[[Return to contents]](#Contents)

## codepoint_for
```v
fn (f &Face) codepoint_for(gid u16) ?rune
```

codepoint_for maps a glyph index back to a character, or none when the font does not say which.

The forward direction is a table and this is a search, because a font may map several codepoints to one glyph and the table does not record which came first. The lowest is returned, so a glyph is named the same way everywhere in this library.

[[Return to contents]](#Contents)

## glyph_index_variation
```v
fn (f &Face) glyph_index_variation(cp rune, selectors []rune) u16
```

glyph_index_variation maps a base codepoint with variation selectors after it.

selectors is the list that followed the base in the text, in order, and it is a list rather than one selector because the specification allows several and because a caller that has lost track of them should get the base's plain glyph rather than a guess about which one mattered.

With no selectors this is exactly glyph_index, which is the property that makes the rest of the pipeline able to ignore variation sequences entirely: a caller that never passes one gets the old answer.

[[Return to contents]](#Contents)

## has_variation_sequence
```v
fn (f &Face) has_variation_sequence(cp rune, selector rune) bool
```

has_variation_sequence reports whether the font has anything to say about this base and selector together, as opposed to what it says about the base on its own.

[[Return to contents]](#Contents)

## glyph_advance_units
```v
fn (f &Face) glyph_advance_units(gid u16) u16
```

glyph_advance_units returns the horizontal advance in design units.

[[Return to contents]](#Contents)

## glyph_lsb
```v
fn (f &Face) glyph_lsb(gid u16) i16
```

glyph_lsb returns the left side bearing in design units.

[[Return to contents]](#Contents)

## has_vertical_metrics
```v
fn (f &Face) has_vertical_metrics() bool
```

has_vertical_metrics reports whether the font carries vhea/vmtx: CJK fonts do, and it is what a vertical line is measured with.

[[Return to contents]](#Contents)

## vertical_advance_units
```v
fn (f &Face) vertical_advance_units(gid u16) u16
```

vertical_advance_units returns the vertical advance in design units: how far the pen moves down past this glyph in a vertical line.

[[Return to contents]](#Contents)

## vertical_tsb
```v
fn (f &Face) vertical_tsb(gid u16) i16
```

vertical_tsb returns the top side bearing in design units: how far the ink reaches down from the vertical origin.

[[Return to contents]](#Contents)

## vertical_origin_units
```v
fn (f &Face) vertical_origin_units(gid u16) int
```

vertical_origin_units returns the y of the vertical origin in design units: the VORG entry when the font names one for this glyph, else the default.

[[Return to contents]](#Contents)

## scale
```v
fn (f &Face) scale(units f64, em_px f64) f64
```

scale converts design units to pixels at the given em size.

[[Return to contents]](#Contents)

## glyph_advance
```v
fn (f &Face) glyph_advance(gid u16, em_px f64) f64
```

glyph_advance returns the horizontal advance in pixels.

[[Return to contents]](#Contents)

## vmetrics
```v
fn (f &Face) vmetrics() VMetrics
```

vmetrics returns vertical metrics in design units. Typographic metrics win when the font provides them; hhea is the fallback.

[[Return to contents]](#Contents)

## line_height
```v
fn (f &Face) line_height(em_px f64) f64
```

line_height returns the distance between successive baselines in pixels.

[[Return to contents]](#Contents)

## ascent
```v
fn (f &Face) ascent(em_px f64) f64
```

ascent returns the ascent above the baseline, in pixels.

[[Return to contents]](#Contents)

## descent
```v
fn (f &Face) descent(em_px f64) f64
```

descent returns the positive distance below the baseline, in pixels.

[[Return to contents]](#Contents)

## set_var_coords
```v
fn (mut f Face) set_var_coords(coords []f64) !
```

set_var_coords stores caller-chosen design coordinates, one per fvar axis, in design units. It is the FT_Set_Var_Design_Coordinates half of the pair: the coordinates sit on the face, and instanced_glyph_points reads them. A count that does not match the axis count is an error, the same call FreeType rejects. An empty list on a static font stores empty, which reads back as nothing to instance.

[[Return to contents]](#Contents)

## var_coords
```v
fn (f &Face) var_coords() []f64
```

var_coords answers the effective design coordinates: what the caller stored, or the fvar defaults when nothing was stored. A static font answers empty, which is how the caller tells there is nothing to instance.

[[Return to contents]](#Contents)

## instanced_glyph_points
```v
fn (f &Face) instanced_glyph_points(gid u16) !InstancedOutline
```

instanced_glyph_points instances one glyph at the stored design coordinates: the default instance when the caller stored nothing, the chosen one once set_var_coords ran. A font with no fvar table, or with fvar but no gvar, is an error rather than a silent default: instancing a font that cannot vary would pretend a choice was applied. Simple and composite `glyf` outlines instance alike; when the font carries `HVAR` that table overrides the phantom-derived advance.

[[Return to contents]](#Contents)

## glyph_outline
```v
fn (f &Face) glyph_outline(gid u16) !GlyfOutline
```

glyph_outline reads one glyph's outline: its points, curve flags, contour ends and header box, composites flattened and transforms applied. A font with no `glyf` table (a CFF font) is an error rather than an empty answer: nothing about the glyph is missing, the outlines live in a table this reader does not speak.

[[Return to contents]](#Contents)

## glyf_box
```v
fn (f &Face) glyf_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

glyf_box answers gid's ink box without rendering: the outline header's box, scaled, in the same left/top convention box_only uses. Coverageless, like box_only.

[[Return to contents]](#Contents)

## cff1_box
```v
fn (f &Face) cff1_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

cff1_box answers gid's ink box without rendering: the charstring points' box, scaled, in the same left/top convention box_only uses. Coverageless, like box_only.

[[Return to contents]](#Contents)

## glyf_bitmap
```v
fn (f &Face) glyf_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

glyf_bitmap renders gid's TrueType outline at em_px and the caller's shift: the header box from glyf_box with coverage from the flattened polygons, so measuring and drawing agree. A glyph with header ink but no drawable contours answers the box with zero coverage.

[[Return to contents]](#Contents)

## cff1_bitmap
```v
fn (f &Face) cff1_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

cff1_bitmap renders gid's CFF outline at em_px and the caller's shift: the charstring box from cff1_box with coverage from the flattened polygons, so measuring and drawing agree. A glyph with measured ink but no drawable contours answers the box with zero coverage.

[[Return to contents]](#Contents)

## glyf_render_into
```v
fn (f &Face) glyf_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int)
```

glyf_render_into fills the caller's w*h buffer with gid's TrueType outline at the caller's shift, positioned the way the other render_into paths position ink: buffer pixel (dx, dy) covers the shifted origin plus (dx, dy).

[[Return to contents]](#Contents)

## cff1_render_into
```v
fn (f &Face) cff1_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int)
```

cff1_render_into fills the caller's w*h buffer with gid's CFF outline at the caller's shift, positioned the way the other render_into paths position ink: buffer pixel (dx, dy) covers the shifted origin plus (dx, dy).

[[Return to contents]](#Contents)

## render_into
```v
fn (f &Face) render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int)
```

render_into draws gid into a caller-owned buffer of exactly w*h bytes, at the same scale and subpixel shift rasterize_glyph would use. The buffer is the caller's so that a C caller can own it outright: a V array dropped across the C boundary would have to be freed with the C free, which couples the caller to the allocator the V array came from. When the face carries a non-default variation instance, the instanced outline is authoritative instead: the fill comes from the flattened instanced polygons, so instanced (and composite) glyphs rasterize varied rather than as their default. CBDT/sbix strikes and COLR layers keep their own paths and never reach this branch for strike glyphs.

[[Return to contents]](#Contents)

## rasterize_glyph
```v
fn (f &Face) rasterize_glyph(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

rasterize_glyph renders one glyph at an integer pixel size.

sub_x and sub_y snap the position to quarter-pixel bins, which is what stops animated text from shimmering as the pen lands on fractional coordinates. A non-default variation instance renders from the instanced outline; otherwise the default outline fills through the shared even-odd backend.

[[Return to contents]](#Contents)

## box_only
```v
fn (f &Face) box_only(gid u16, em_px f64) raster.GlyphBitmap
```

box_only reports a glyph's ink box without rendering.

The bitmap it returns carries left, top, width and height and no coverage, which is everything a caller measuring an extent needs and nothing a caller drawing would want. This is the difference between measuring a line and drawing one: rasterize_glyph runs a scanline fill over the whole box and allocates a width*height buffer to do it, and a layout pass that wants to know how tall a line is throws all of that away. Asking for the box instead skips the fill, skips the allocation, and is what makes measuring a paragraph cheap enough to do for every candidate width.

The box comes from the same flattened polygons the fill walks: box and bitmap agree because they share the outline walk, not because two implementations were kept in step. A non-default variation instance measures the instanced outline instead, so instanced composites measure varied; CBDT/sbix/COLR callers keep their own boxes.

[[Return to contents]](#Contents)

## affine_box
```v
fn (f &Face) affine_box(gid u16, em_px f64, m raster.Affine) raster.GlyphBitmap
```

affine_box answers gid's ink box under an arbitrary matrix: the floor/ceil of the transformed flattened outline, in the same left/top convention box_only uses. The identity answers box_only itself, so the untransformed case keeps the reference-matching box exactly; under a transform the box is the coverage's own, because a transformed outline has no reference box to match.

[[Return to contents]](#Contents)

## rasterize_affine
```v
fn (f &Face) rasterize_affine(gid u16, em_px f64, m raster.Affine) raster.GlyphBitmap
```

rasterize_affine renders gid at em_px and then applies m: the outline is flattened at the pen origin in y-down pixel space, every point is mapped through m, and the result fills with the shared nonzero-winding rule. This is the arbitrary-matrix rasterizer rotated and sheared runs need; the identity answers rasterize_glyph unchanged. LCD masks stay axis-aligned (raster.to_lcd works on the bitmap afterwards) because an LCD filter is defined along the pixel grid, not along a rotated baseline.

[[Return to contents]](#Contents)

## affine_render_into
```v
fn (f &Face) affine_render_into(gid u16, em_px f64, m raster.Affine, out &u8, w int, h int)
```

affine_render_into fills the caller's w*h buffer with gid under m, the buffer-owning form of rasterize_affine: the box is affine_box's, and buffer pixel (dx, dy) covers the transformed origin plus (dx, dy).

[[Return to contents]](#Contents)

## autohint_outline
```v
fn (f &Face) autohint_outline(gid u16, em_px f64) HintedOutline
```

autohint_outline grid-fits one glyph: its TrueType points scaled to pixels and each rounded onto the grid. A space answers empty (no points to fit); a CFF face answers empty (no TrueType points at all); anything else answers one rounded point per outline point, in order, ends intact. The rounding is var_ot_round, the same half-up the instancing path uses, because a .5 that went down here and up there would grid-fit and instance to different pixels.

[[Return to contents]](#Contents)

## hinted_box
```v
fn (f &Face) hinted_box(gid u16, em_px f64) raster.GlyphBitmap
```

hinted_box answers the grid-fitted ink box without rendering: the inclusive bounds of the fitted outline, widened by the +1 that turns inclusive pixel coverage into a width, in the same left/top convention box_only uses (left is how far the ink reaches left of the pen, top how far above the baseline). A glyph with no fitted points (space, CFF, 0 px) falls back to box_only, which is exact rather than approximate: there is nothing to fit, so the unhinted box is the hinted one.

[[Return to contents]](#Contents)

## hinted_rasterize
```v
fn (f &Face) hinted_rasterize(gid u16, em_px f64, sub_x i32, sub_y i32, mode HintMode) raster.GlyphBitmap
```

hinted_rasterize renders one glyph through the autohinter: the unhinted stb fill at the caller's size and subpixel offset, stem-snapped and trimmed by the raster half of the hinter, then reboxed onto the fitted outline's box. The rebox is what keeps measure and draw on one box: the bitmap it answers always spans exactly hinted_box's left/top/width/height, clipped or zero-padded where the snapped fill and the fitted outline disagree by a pixel. Mode hint_none answers rasterize_glyph unchanged, so a caller that never opts in keeps the buffer it always got.

[[Return to contents]](#Contents)

## var_instanced_box
```v
fn (f &Face) var_instanced_box(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

var_instanced_box answers the instanced ink box without rendering: the floor/ceil of the scaled instanced points, in the same left/top convention `box_only` uses. Coverageless, like `box_only`: measuring needs no fill.

[[Return to contents]](#Contents)

## var_instanced_bitmap
```v
fn (f &Face) var_instanced_bitmap(gid u16, em_px f64, sub_x i32, sub_y i32) raster.GlyphBitmap
```

var_instanced_bitmap renders the instanced outline at em_px and the caller's subpixel shift: the box from `var_instanced_box` with the same left/top/width/height, coverage from a 4x4 supersampled even-odd fill of the flattened polygons. Empty when the box is empty or the outlines disagree.

[[Return to contents]](#Contents)

## var_render_into
```v
fn (f &Face) var_render_into(gid u16, em_px f64, sub_x i32, sub_y i32, out &u8, w int, h int)
```

var_render_into fills the caller's w*h buffer with the instanced outline at the caller's shift, positioned the way `render_into` positions stb ink: buffer pixel (dx, dy) covers the square at the shifted origin plus (dx, dy). A glyph with no instanced ink leaves the buffer zeros.

[[Return to contents]](#Contents)

## FeaResult
```v
struct FeaResult {
pub:
	gsub ?[]u8
	gpos ?[]u8
}
```

FeaResult is the pair of table bodies a caller feeds to Builder.set under 'GSUB' and 'GPOS'. Either half may be absent in a later slice that has rules to choose a table; 14.3a fills both.

[[Return to contents]](#Contents)

## Feature
```v
struct Feature {
pub mut:
	tag     string
	lookups []u16
}
```

Feature is one entry of the FeatureList: a tag and the lookups it names.

[[Return to contents]](#Contents)

## Gdef
```v
struct Gdef {
pub mut:
	// glyph_classes says what each glyph is. Marks are the ones attachment cares about.
	glyph_classes ClassDef
	// mark_classes says which anchor on a base each mark belongs under. A font may leave this
	// out, in which case every mark is class zero and uses the base's only anchor.
	mark_classes     ClassDef
	has_mark_classes bool
	// mark_sets are the mark filtering sets, which a lookup can name in place of testing the
	// mark class. They are a later addition than the classes and live behind a version check,
	// and no Arabic font on Windows carries them, so this is empty for most of the fonts this
	// engine is pointed at.
	mark_sets [][]CoverageRange
}
```

Gdef is the parsed glyph definition table: what kind of glyph each glyph is, and which mark attachment class each mark belongs to.

[[Return to contents]](#Contents)

## glyph_class
```v
fn (g &Gdef) glyph_class(gid u16) u16
```

glyph_class returns what kind of glyph this is: 0 unclassified, 1 base, 2 ligature, 3 mark. An unclassified glyph is not a mark, which is the answer a font that classifies nothing gives.

[[Return to contents]](#Contents)

## is_mark
```v
fn (g &Gdef) is_mark(gid u16) bool
```

is_mark reports whether the font says this glyph is a mark.

[[Return to contents]](#Contents)

## mark_class
```v
fn (g &Gdef) mark_class(gid u16) int
```

mark_class returns the attachment class of a mark, which selects one of the base's anchors. A font with no mark attachment class table puts every mark in class zero.

[[Return to contents]](#Contents)

## is_base
```v
fn (g &Gdef) is_base(gid u16) bool
```

is_base reports whether the font says this glyph is something a mark can attach to. A ligature counts, since a mark over a ligature attaches to the ligature's own anchor.

[[Return to contents]](#Contents)

## is_ligature
```v
fn (g &Gdef) is_ligature(gid u16) bool
```

is_ligature reports whether the font says this glyph is a ligature, which a substitution lookup told to ignore ligatures has to be able to recognise.

[[Return to contents]](#Contents)

## is_base_or_component
```v
fn (g &Gdef) is_base_or_component(gid u16) bool
```

is_base_or_component reports whether a lookup told to ignore base glyphs has to step over this one. Components count as base for that purpose, which is the whole reason GDEF 1.3 introduced them: a mark that is a component of a composite glyph is a mark, and a base that is one is a base.

[[Return to contents]](#Contents)

## in_mark_set
```v
fn (g &Gdef) in_mark_set(index int, gid u16) bool
```

in_mark_set reports whether a glyph is in one of the mark filtering sets.

A set index that names nothing is not a match. The alternative is to treat a missing set as covering everything, which would make a lookup that named a set silently apply to every mark on the line, which is the failure this whole mechanism exists to avoid.

[[Return to contents]](#Contents)

## GlyfOutline
```v
struct GlyfOutline {
pub mut:
	xs       []int
	ys       []int
	on_curve []bool
	end_pts  []int
	x_min    int
	y_min    int
	x_max    int
	y_max    int
}
```

GlyfOutline is one glyph's outline in design units: every contour's points back to back, end_pts marking each contour's last point index, on_curve saying which points sit on the curve. An empty glyph (a space, or a zero-length loca range) has no points and no contours; its box is whatever the header claims, or zeros when there are no bytes at all.

[[Return to contents]](#Contents)

## n_points
```v
fn (o &GlyfOutline) n_points() int
```

n_points answers how many points the outline holds.

[[Return to contents]](#Contents)

## n_contours
```v
fn (o &GlyfOutline) n_contours() int
```

n_contours answers how many contours the outline holds.

[[Return to contents]](#Contents)

## GlyphChainRule
```v
struct GlyphChainRule {
pub mut:
	// backtrack are the glyphs before the first input glyph, nearest first.
	backtrack []u16
	// input are the glyphs after the first input glyph, in order.
	input []u16
	// lookahead are the glyphs after the last input glyph, nearest first.
	lookahead []u16
	// records is the list of substitutions to apply once the pattern has matched.
	records []ChainRecord
}
```

GlyphChainRule is one glyph-based chaining rule (format 1 of lookup type 6): the same three sequences as a coverage or class rule, named as glyph ids. The input list holds the glyphs after the covered first, whose own match is the coverage that selected the rule's set.

[[Return to contents]](#Contents)

## GlyphMetrics
```v
struct GlyphMetrics {
pub mut:
	advance u16
	lsb     i16
}
```

GlyphMetrics is the per-glyph part of 'hmtx'.

[[Return to contents]](#Contents)

## Gpos
```v
struct Gpos {
pub mut:
	lookups []GposLookup
	scripts []Script
	// declared is the whole FeatureList, including the features no language system enables.
	//
	// It is kept apart from the scripts for a reason that only shows up in a report. A script's features
	// are the ones its default language system enables, which is the right answer for shaping a run of
	// text and the wrong answer for "what does this font offer": a font can enable a feature only under a
	// tagged language, and a count built from the scripts misses it. So the list is kept whole and the
	// shaping path is left reading the scripts.
	declared []Feature
	// mark_feature_lookups are the lookups of the mark feature for the Arabic script, which is
	// where a font puts mark-to-base rules for Arabic letters.
	mark_feature_lookups []u16
	// mark_sets are the GDEF mark filtering sets, carried so a gated lookup
	// can test membership: a lookup whose flag names USE_MARK_FILTERING_SET
	// applies only to marks in its set. Copied from the face's GDEF at load;
	// a font with no sets answers no membership, so a gated lookup in it
	// matches nothing rather than everything.
	mark_sets [][]CoverageRange
}
```

Gpos is a parsed GPOS table, reduced to mark attachment.

[[Return to contents]](#Contents)

## cursive_step
```v
fn (g &Gpos) cursive_step(prev_gid u16, cur_gid u16, script string, lang string) ?CursiveStep
```

cursive_step answers the join between two glyph ids under a script's curs feature. The lookups are tried in feature order and the first rule that covers both glyphs with the two ends a join needs wins, the same way cursive_anchors picks the first rule that names a glyph.

[[Return to contents]](#Contents)

## cursive_steps
```v
fn (g &Gpos) cursive_steps(gids []u16, script string, lang string) []CursiveStep
```

cursive_steps walks a run in logical order and answers every join the font's curs feature asks for. A glyph is reported once per pair it closes: the current glyph of one pair can be the previous glyph of the next, which is what makes a chain of letters continuous rather than a set of isolated pairs. Pairs the font gives no two ends for are absent, so a font with no cursive rule leaves the run alone.

[[Return to contents]](#Contents)

## mark_feature_lookups_for
```v
fn (g &Gpos) mark_feature_lookups_for(script string, lang string) []u16
```

mark_feature_lookups_for returns the lookups of the mark features for the script a caller names, which is where a font puts mark-to-base rules for that script. Arabic fonts put above-base marks under abvm and below-base marks under blwm; Latin fonts use mark and mkmk the same way. Asking per script rather than collecting once is what keeps an Arabic rule from placing a Latin mark, and a Latin rule from placing an Arabic one. The parse-time list names arab because that is the script this library was developed against; the shaping path asks per run instead.

[[Return to contents]](#Contents)

## has_mark_attachment
```v
fn (g &Gpos) has_mark_attachment() bool
```

has_mark_attachment reports whether the font has any mark-to-base rule, which is the difference between a mark that lands on its letter and one that lands beside it.

[[Return to contents]](#Contents)

## feature_tags
```v
fn (g &Gpos) feature_tags() []string
```

feature_tags lists every feature tag the table's FeatureList names, with the duplicates a font creates by listing the same tag twice collapsed into one.

The list is the FeatureList rather than the scripts' features, because those are one language system's answer and this is a question about the font. The two differ in both directions, and both directions matter: a font can offer a feature no default language system reaches, and it can offer one nothing in this engine will ever read.

Dubai is the case worth naming for the second. Its GPOS declares 'curs', so a report of the tags says the font has cursive positioning, and not one of its lookups is applied by anything here. That is not a contradiction to be resolved by hiding the tag. It is the difference between what a font can do and what this engine does, and the only way to see it is to print both.

[[Return to contents]](#Contents)

## script_tags
```v
fn (g &Gpos) script_tags() []string
```

script_tags lists the script tags the table declares, which is what its ScriptList holds.

[[Return to contents]](#Contents)

## lookups_for
```v
fn (g &Gpos) lookups_for(script string, feature string) []u16
```

lookups_for returns the lookups a script's feature names, in the order to apply them.

[[Return to contents]](#Contents)

## lookups_for_lang
```v
fn (g &Gpos) lookups_for_lang(script string, lang string, feature string) []u16
```

lookups_for_lang is lookups_for under a language: the tagged language system when the font names it, the default language system otherwise. An empty language is the default, which is what every line shaped before the language control existed. Sibling script tags are tried in order, the way the GSUB resolver does, so Indic v2 layouts answer under either spelling.

[[Return to contents]](#Contents)

## contextual_for
```v
fn (g &Gpos) contextual_for(script string, lang string) []u16
```

contextual_for returns the chaining-context lookups a script's features name.

The features are the ones a font uses for this and the list is not the same for every font: a Latin font carries none at all, and an Arabic font carries them under calt, mark and mkmk depending on which of them has rules that need context. Asking per script rather than collecting once is what keeps a Latin lookup from being run over Arabic text. dist rides beside kern because Indic and Thai/Khmer faces kern their marks through it: Thai SARA U after 0331 and Khmer above-marks after a subscript resolve their chain SinglePos there, and HarfBuzz applies it over the anchor.

[[Return to contents]](#Contents)

## has_contextual_positioning
```v
fn (g &Gpos) has_contextual_positioning(script string, lang string) bool
```

has_contextual_positioning reports whether the font positions a glyph based on what is around it, which is what a script with stacked forms needs and a Latin font does not.

[[Return to contents]](#Contents)

## apply_pos_records
```v
fn (g &Gpos) apply_pos_records(records []ContextRecord, m ChainMatchPositions, gids []u16,
	left int, right int, left_gid u16, right_gid u16) ?Offset2
```

apply_pos_records answers one matched pattern by running its records: every record that names a positioning contributes, because matching lookups all apply, and the caller adds each pattern's answer into the pair's total for the same reason.

[[Return to contents]](#Contents)

## context_offset
```v
fn (g &Gpos) context_offset(gids []u16, left int, right int, script string, lang string, gdef ?&Gdef) ?Offset2
```

context_offset returns what a rule under the kern feature says about a pair of adjacent glyphs in a run, where the answer may depend on what is around them.

A record names a lookup, and that lookup's own kind is what decides the answer. This is the part worth writing down, because the name of the feature is misleading: a rule under kern is usually not a kerning rule. Across the Arabic fonts on this machine, of the records a kern feature reaches, 186 name a single positioning and 12 name a pair. Andalus is the clearest case: its first rule is "if one of glyphs 160 through 167 comes before glyph 3, apply lookup 21", and lookup 21 moves one glyph rather than closing a gap between two. Reading a record as though it named a pair finds no pair rule and answers nothing, on a font whose rules are working perfectly.

The record's position says which glyph of the pattern it applies to, and the lookup then decides which glyph it covers. Those are two different things and they are not always the same glyph: this rule matches glyphs 160 to 167 followed by glyph 3, and asks lookup 21 to move something, and lookup 21 covers glyph 3 rather than the 160s. So the answer is whichever of the pair the lookup covers, and asking only about the first glyph of the pattern misses every rule shaped like this one.

The plain pair rules are answered first, because a rule that says one thing about a pair regardless of its surroundings is a more specific answer than one that says what to do only in a context, and a font may put both kinds under one feature.

Both answers count when both exist: adjustments accumulate across lookups rather than stopping at the first, so a class-0 zero from the pairs does not hide a contextual kern for the same glyphs. e-f in Amiri is (0, 0) plain and -11 in context, and HarfBuzz draws the sum.

[[Return to contents]](#Contents)

## kern_chain_offsets
```v
fn (g &Gpos) kern_chain_offsets(gids []u16, script string, lang string, gdef ?&Gdef) []KernChainPair
```

kern_chain_offsets answers every adjacent pair's chaining adjustment in one run walk, which is what kern_pairs distributes to the advances.

context_offset asks the same question one pair at a time and walks the whole run for each, which is quadratic in the run length: a thousand-pair line evaluates a thousand full runs. The matches do not depend on the pair — only the span filter and the record application do — so one walk collects every match and each match pays out to the pairs its span covers, with the same spans_run rule and the same apply_pos_records call context_offset would have made for that pair: spans_run over (p, p+1) holds exactly for p in [lo-1, hi].

[[Return to contents]](#Contents)

## apply_contextual
```v
fn (g &Gpos) apply_contextual(gids []u16, script string, lang string, gdef ?&Gdef) []ChainApplication
```

apply_contextual walks a glyph run and returns every positioning a chaining context asks for.

gids is the run in logical order, which is the order the context's pattern is written in: a rule's backtrack list reads backwards from the position and its lookahead list reads forwards, and neither reverses for a right-to-left run, because the flag is about the order lookups are applied in rather than the order a font writes its pattern in.

A glyph is reported at most once. Two rules can both match at the same position and both want to move it, and which one wins is the order the lookups are applied in, which the caller owns; this returns what each rule asks for and lets the caller decide.

[[Return to contents]](#Contents)

## match_chain_class_at
```v
fn (g &Gpos) match_chain_class_at(cc &ChainClass2, gids []u16, eff []int, at int) ?(ChainMatchPositions, ChainClassRule)
```

match_chain_class_at tests every rule of a class subtable's selected set at one effective position. The coverage gates first — a glyph it does not name starts no rule — and then the input class of the glyph selects the set; the first rule whose three class sequences all match wins, with classes read off the subtable's own definitions — including class zero, which is every glyph no definition names.

It returns the match together with the rule that matched, because the span check and the records both belong to the rule rather than to the subtable.

[[Return to contents]](#Contents)

## match_chain_glyph_at
```v
fn (g &Gpos) match_chain_glyph_at(cg &ChainGlyph1, gids []u16, eff []int, at int) ?(ChainMatchPositions, ChainGlyphRule)
```

match_chain_glyph_at tests every rule of a glyph subtable's selected set at one effective position. The coverage gates first — a glyph it does not name starts no rule — and then the coverage index selects the set; the first rule whose three glyph-id sequences all match wins.

It returns the match together with the rule that matched, because the span check and the records both belong to the rule rather than to the subtable.

[[Return to contents]](#Contents)

## cursive_anchors
```v
fn (g &Gpos) cursive_anchors(gid u16, script string, lang string) ?CursiveAnchors
```

cursive_anchors returns where a glyph's joining stroke enters and leaves, in design units.

A glyph the font gives no anchors for returns none rather than a pair of absent anchors, because a font that does not describe a glyph's joining is not making a statement the caller can act on.

y is positive upwards, as in the rest of the table's output. A renderer working in screen coordinates has to flip it.

[[Return to contents]](#Contents)

## covers_mark
```v
fn (g &Gpos) covers_mark(gid u16) bool
```

covers_mark reports whether any mark-to-base rule covers this glyph, which is how a caller can tell "this font has no rule for that mark" from "this font's rules are written against a different glyph".

[[Return to contents]](#Contents)

## mark_offset
```v
fn (g &Gpos) mark_offset(mark_gid u16, base_gid u16, base_is_mark bool) ?Offset2
```

mark_offset returns where to put a mark, relative to the origin of the base it belongs to, in design units.

The offset is the difference between the two anchors: the mark's own anchor has to land on the base's anchor for the mark's class, so the mark moves by however far apart they are. A base with no anchor for that class is not an error, it is a font that does not say where to put this mark, and none is returned so that the caller can leave the mark at the pen rather than invent a position for it.

y is positive upwards, which is the direction the font's own coordinates run in. A renderer working in screen coordinates has to flip it.

[[Return to contents]](#Contents)

## mark_offset_in
```v
fn (g &Gpos) mark_offset_in(mark_gid u16, base_gid u16, base_is_mark bool, script string, lang string) ?Offset2
```

mark_offset_in is mark_offset for the script the run is in, rather than for the script the library was developed against. The lookups are collected the same way, so for 'arab' the two ask exactly the same list; for anything else the second one reaches rules the first cannot see.

[[Return to contents]](#Contents)

## mark_offset_on
```v
fn (g &Gpos) mark_offset_on(mark_gid u16, base_gid u16, base_is_mark bool, lookups []u16) ?Offset2
```

mark_offset_on answers one mark pair from an explicit lookup list, which is what the two public forms share: the arab list collected at parse time, and the per-script list collected per run.

A lookup gated by USE_MARK_FILTERING_SET applies only to marks in its GDEF set: the Thai SARA II stacks on MAI HAN AKAT through a rule whose set does not contain it, and matching it anyway puts the vowel on the wrong letter. The ignore-class bits and the mark attachment class are still open: only the filtering-set bit is honored, and only here on the mark rules.

[[Return to contents]](#Contents)

## has_mark_to_ligature
```v
fn (g &Gpos) has_mark_to_ligature() bool
```

has_mark_to_ligature reports whether the font places marks on ligatures at all, which is what tells a caller that a mark over a fused pair is going to be found rather than assumed.

[[Return to contents]](#Contents)

## has_mark_to_mark
```v
fn (g &Gpos) has_mark_to_mark() bool
```

has_mark_to_mark reports whether the font places a mark on another mark, which is what stacking two accents needs.

[[Return to contents]](#Contents)

## kerning_for
```v
fn (g &Gpos) kerning_for(script string, lang string) []u16
```

kern_lookups are the lookups of the kern feature, for the script a caller names, which is where a font puts its pair adjustments.

They are resolved per script rather than collected once, because a font is free to give a script its own kerning: a Persian font kerns Arabic letters with one set of rules and Latin letters with another, and a single list would apply the wrong one to both. The Arabic set is collected eagerly because that is the script this library shapes.

[[Return to contents]](#Contents)

## kern_offset
```v
fn (g &Gpos) kern_offset(left_gid u16, right_gid u16, script string, lang string) ?Offset2
```

kern_offset returns how far to move left_gid when right_gid follows it, in design units.

The order of the arguments is the order of the pair in the text's own direction, which for a right-to-left script means the rightmost glyph comes first. This matches the specification's rule that a pair is written in the order the layout direction reads, and getting it backwards is silent: a font that kerns "AV" tightly has a rule for A then V, and asking for V then A finds nothing and leaves the line a little too wide rather than wrong.

A value of zero is a real answer, and it is different from no answer: it is the font saying the pair is already correct. The caller cannot tell the two apart from the number, so this returns none only when the font has no rule at all.

Adjustments accumulate across lookups rather than stopping at the first: every lookup that matches applies, and the line moves by their sum. A PairPos class-0 row matches any glyph its classes do not name, usually for zero, so stopping at the first match would let that zero hide a real kern a contextual lookup holds for the same pair — e-f in Amiri reports (0, 0) from the class row and -11 from the chain, and HarfBuzz draws the -11.

[[Return to contents]](#Contents)

## kern_offset_in
```v
fn (g &Gpos) kern_offset_in(left_gid u16, right_gid u16, lookups []u16) ?Offset2
```

kern_offset_in answers kern_offset's question from an explicit lookup list, which is what the layout pass resolves once per font per run instead of once per pair.

[[Return to contents]](#Contents)

## vkerning_for
```v
fn (g &Gpos) vkerning_for(script string, lang string) []u16
```

vkerning_for are the lookups of the vkrn feature, for the script a caller names: the vertical half of kerning_for. A font is free to kern horizontally and vertically under different rules, and Yu Gothic does — its kern and vkrn are different lookups — so one list cannot answer both.

[[Return to contents]](#Contents)

## vkern_offset
```v
fn (g &Gpos) vkern_offset(left_gid u16, right_gid u16, script string, lang string) ?Offset2
```

vkern_offset returns how far to move left_gid down when right_gid follows it in a vertical line, in design units: the y advance the pair's rule names, which closes the downward step the way an x advance closes the horizontal one. Plain pairs only, the contextual half of vkrn is not read: no font on this machine writes one, and a reader verified only against tables built to match it is the failure this repository rejects.

The answer is the first glyph's, in the text's own direction, the same convention kern_offset keeps. A value of zero is a real answer like it is there, and none means no rule at all.

[[Return to contents]](#Contents)

## vkern_offset_in
```v
fn (g &Gpos) vkern_offset_in(left_gid u16, right_gid u16, lookups []u16) ?Offset2
```

vkern_offset_in answers vkern_offset's question from an explicit lookup list, resolved once per font per run like the kern half.

[[Return to contents]](#Contents)

## has_kerning
```v
fn (g &Gpos) has_kerning(script string, lang string) bool
```

has_kerning reports whether the font has any pair adjustment for a script, which is what a caller needs to know before deciding whether to lay a line out twice to find the answer.

A context counts. A font whose only rules are context-sensitive kerns just as much as one with a plain pair table, and reporting false for it would make a caller lay a line out twice to learn there was nothing to learn.

[[Return to contents]](#Contents)

## single_offset_on
```v
fn (g &Gpos) single_offset_on(gid u16, lookups []u16) ?PairValue
```

single_offset_on answers one glyph's single positioning from an explicit lookup list, in design units: the placements and the advances together, with the format saying which fields the font wrote. A value of zero in every field is a real answer, like it is for kern_offset, and none means no rule at all.

Adjustments accumulate across lookups rather than stopping at the first, the same rule kern_offset keeps: every lookup that matches applies, and the line moves by their sum. Within one lookup the first matching rule wins, because one lookup applies once however many of its subtables cover the glyph.

[[Return to contents]](#Contents)

## single_lookups
```v
fn (g &Gpos) single_lookups(script string, lang string, extra []string, vertical bool) []u16
```

single_lookups resolves the lookups single_adjustment consults, in the order it consults them: the pair-kerning feature's single half (kern in a horizontal line, vkrn in a vertical one), plus the default-on discretionary features and the caller's extras, resolved with the same off-switch semantics substitute_glyphs keeps: `-tag` turns a default off, `+tag` names one explicitly. Each lookup is listed once however many features name it, because a shift applied twice is a letter moved to where no shaper puts it. Mark features (abvm, blwm, mark, mkmk) are not consulted: position_marks owns marks, and a second shift from here would move them twice.

The resolution is pure in the inputs, which is what lets the layout pass resolve it once per font per run and reuse the list for every glyph instead of rebuilding the asked list, the lookup list and the seen-set per glyph.

[[Return to contents]](#Contents)

## GposLookup
```v
struct GposLookup {
pub mut:
	kind u16
	// flag is the lookup's flag field: mark attachment class high, ignore
	// glyph classes and USE_MARK_FILTERING_SET (0x0010) low. Only the
	// filtering-set bit is honored, and only on the mark rules below: a
	// lookup gated to a set the mark is not in is skipped. The ignore bits
	// and the attachment class stay open, recorded on mark_offset_on.
	flag u16
	// mark_filtering_set is the GDEF mark glyph set index, meaningful only
	// when flag names USE_MARK_FILTERING_SET. A font whose GDEF carries no
	// sets answers no membership, so a gated lookup in it matches nothing.
	mark_filtering_set u16
	// mark_bases are mark-to-base rules, where the second glyph is a letter.
	mark_bases []MarkToBase
	// mark_marks are mark-to-mark rules, which have exactly the shape of a mark-to-base rule and
	// differ only in what the second glyph is. They are held apart because the engine has to know
	// which one it is applying: a mark attaches to a mark only when the font says how, and
	// attaching it to the letter underneath instead is a different placement.
	mark_marks []MarkToBase
	// mark_ligatures are mark-to-ligature rules, where the second glyph has one anchor set per
	// component.
	mark_ligatures []MarkToLigature
	// pairs are pair-adjustment rules, which is kerning: how far to move one glyph when a
	// particular glyph follows it. A lookup holds either these or the mark rules, never both,
	// because a lookup has one type and the type says which of the two it is.
	pairs []PairPos
	// chains are chaining-context rules, which position a glyph based on what is around it.
	chains []ChainPosition
	// chain_classes are the class-based chaining rules, the same idea through glyph
	// classes rather than coverage tables. A lookup holds one kind or the other.
	chain_classes []ChainClass2
	// chain_glyphs are the glyph-based chaining rules (format 1): the same idea
	// through glyph ids, one rule list per covered first glyph.
	chain_glyphs []ChainGlyph1
	// singles are single positioning rules, which move one glyph on its own. A context record usually
	// names one of these rather than a pair rule, so a font that says "this glyph moves when it follows
	// that one" is reachable only if these are parsed.
	singles []SinglePos
	// cursives are cursive attachment rules, which say where a glyph's stroke enters and leaves. This
	// is what makes a cursive script continuous rather than merely joined, and it changes the shape of
	// a line rather than adding something beside it.
	cursives []Cursive
}
```

GposLookup is one positioning lookup, holding the rules of the kinds this milestone applies.

[[Return to contents]](#Contents)

## GraphiteClassMap
```v
struct GraphiteClassMap {
pub mut:
	n_class  int
	n_linear int
	// offsets[i] is an index into data, not a byte offset: the byte offsets
	// in the font are converted to uint16 units while parsing.
	offsets []int
	data    []u16
}
```

GraphiteClassMap is the class subtable of Silf. Linear classes store glyph ids directly; lookup classes store sorted (gid, index) pairs after a four-word binary-search header.

[[Return to contents]](#Contents)

## glyph
```v
fn (m &GraphiteClassMap) glyph(class_id int, index int) ?u16
```

glyph returns the gid at `index` of a linear output class, or none.

[[Return to contents]](#Contents)

## index
```v
fn (m &GraphiteClassMap) index(class_id int, gid u16) ?int
```

index returns the class index of `gid` in a class. Linear classes are searched directly; lookup classes are binary searched over their pairs.

[[Return to contents]](#Contents)

## GraphiteFeat
```v
struct GraphiteFeat {
pub mut:
	version  u32
	features []GraphiteFeature
}
```

GraphiteFeat is the parsed Feat table: feature definitions and their default values, in table order.

[[Return to contents]](#Contents)

## GraphiteFeature
```v
struct GraphiteFeature {
pub mut:
	id            u32
	num_settings  int
	settings      []GraphiteFeatureSetting
	flags         u16
	ui_name       u16
	default_value int
}
```

GraphiteFeature is one feature definition from Feat.

[[Return to contents]](#Contents)

## GraphiteFeatureSetting
```v
struct GraphiteFeatureSetting {
pub mut:
	value   i16
	name_id u16
}
```

GraphiteFeatureSetting is one named value of a feature.

[[Return to contents]](#Contents)

## GraphiteFont
```v
struct GraphiteFont {
pub mut:
	silf ?GraphiteSilf
	glat ?GraphiteGlat
	gloc ?GraphiteGloc
	feat ?GraphiteFeat
	sill ?GraphiteSill
}
```

GraphiteFont bundles the five Graphite tables of one sfnt font. A table that is absent stays as none rather than being invented: callers must not mistake a zero-valued table for a real one.

[[Return to contents]](#Contents)

## has_graphite
```v
fn (f &GraphiteFont) has_graphite() bool
```

has_graphite reports whether the font carries a usable Silf table.

[[Return to contents]](#Contents)

## glyph_attributes
```v
fn (f &GraphiteFont) glyph_attributes(gid u16) []GraphiteGlatAttr
```

glyph_attributes reads one glyph's (id, value) pairs from Glat through Gloc. An unmapped glyph answers an empty slice. Box bytes, when present, are skipped with the same 6 + 8*bitmap-count arithmetic graphite2 uses.

[[Return to contents]](#Contents)

## feature_default
```v
fn (f &GraphiteFont) feature_default(id u32) int
```

feature_default returns the default value of a feature id, or 0 when the font does not define it.

[[Return to contents]](#Contents)

## attribute_ids
```v
fn (f &GraphiteFont) attribute_ids() []u16
```

attribute_ids lists the attribute indices Gloc supplies for a glyph, or an empty slice when the table has no explicit ids.

[[Return to contents]](#Contents)

## GraphiteGlat
```v
struct GraphiteGlat {
pub mut:
	version   u32
	flags     u32
	has_boxes bool
	// data is the usable table bytes. Attributes are read per glyph through
	// Gloc, because Glat slices are addressed by glyph instead of by array.
	data []u8
}
```

GraphiteGlat is the parsed Glat table. Version 3 carries box data before the attributes; it is skipped with length guards but not interpreted, since collision resolution is outside the narrow pass.

[[Return to contents]](#Contents)

## GraphiteGlatAttr
```v
struct GraphiteGlatAttr {
pub mut:
	key   u16
	value u16
}
```

GraphiteGlatAttr is one (attribute id, value) pair of a glyph's attributes.

[[Return to contents]](#Contents)

## GraphiteGloc
```v
struct GraphiteGloc {
pub mut:
	version   u32
	flags     u16
	num_attrs int
	long_fmt  bool
	attr_ids  []u16
	starts    []int
	ends      []int
}
```

GraphiteGloc maps glyph ids to their slice of Glat attributes.

[[Return to contents]](#Contents)

## GraphiteLanguage
```v
struct GraphiteLanguage {
pub mut:
	id       u32
	settings []GraphiteLanguageSetting
}
```

GraphiteLanguage is one language entry from Sill.

[[Return to contents]](#Contents)

## GraphiteLanguageSetting
```v
struct GraphiteLanguageSetting {
pub mut:
	id    u32
	value u16
}
```

GraphiteLanguageSetting is one feature override of a Sill language.

[[Return to contents]](#Contents)

## GraphitePass
```v
struct GraphitePass {
pub mut:
	index           int
	flags           u8
	max_loop        int
	collision_runs  int
	kern_collisions int
	is_reverse      bool
	num_rules       int
	num_states      int
	num_transitions int
	num_success     int
	num_columns     int
	num_ranges      int
	min_pre         int
	max_pre         int
	col_threshold   u8
	columns         []int // per glyph column, -1 when the glyph is unmapped
	start_states    []int
	transitions     []int // row-major, num_transitions * num_columns
	rules           []GraphiteRule
	// success_rules[i] lists the rule indices accepted by the i-th success
	// state, in the order the state's rule-map window gives them.
	success_rules   [][]int
	pass_constraint []u8
}
```

GraphitePass is one parsed pass of Silf. Code offsets and rule offsets in the font are absolute from the Silf subtable; they are resolved to slices here so the interpreter never has to do unchecked arithmetic.

[[Return to contents]](#Contents)

## GraphitePseudo
```v
struct GraphitePseudo {
pub mut:
	uid u32
	gid u16
}
```

GraphitePseudo is one Unicode-to-glyph pseudo mapping in Silf.

[[Return to contents]](#Contents)

## GraphiteRule
```v
struct GraphiteRule {
pub mut:
	index       int
	sort        int
	pre_context int
	constraint  []u8
	action      []u8
}
```

GraphiteRule is one rule of a pass. The constraint and action are the raw graphite2 VM bytecode; the narrow interpreter in graphite_shape.v decides whether it can run them and refuses with a reason when it cannot.

[[Return to contents]](#Contents)

## GraphiteShaper
```v
struct GraphiteShaper {
pub mut:
	font     GraphiteFont
	features []int
}
```

GraphiteShaper holds a parsed font and the feature values a pass sees.

[[Return to contents]](#Contents)

## set_feature
```v
fn (mut s GraphiteShaper) set_feature(id u32, value int)
```

set_feature applies a value by feature id, as Feat spells it. Unknown ids are ignored: a caller asking for a feature the font does not have gets the default behaviour rather than a silent out-of-range write.

[[Return to contents]](#Contents)

## apply_language
```v
fn (mut s GraphiteShaper) apply_language(id u32)
```

apply_language applies a Sill language's feature overrides on top of the current values. Language id 0 leaves them alone.

[[Return to contents]](#Contents)

## shape_pass
```v
fn (mut s GraphiteShaper) shape_pass(pass_index int, gids []u16) ![]GraphiteSlot
```

shape_pass runs one simple pass over `gids`. The caller must check check_pass first if it wants the refusal reasons; shape_pass checks again so it is safe on its own.

[[Return to contents]](#Contents)

## GraphiteSilf
```v
struct GraphiteSilf {
pub mut:
	version          u32
	compiler_version u32
	max_glyph        u16
	extra_ascent     u16
	extra_descent    u16
	num_passes       int
	s_pass           int
	p_pass           int
	j_pass           int
	b_pass           int
	flags            u8
	a_pseudo         u8
	a_break          u8
	a_bidi           u8
	a_mirror         u8
	a_pass_bits      u8
	num_just         int
	a_lig            u16
	a_user           u8
	max_comp         u8
	direction        u8
	a_collision      u8
	end_line_glyph   u16
	classes          GraphiteClassMap
	pseudos          []GraphitePseudo
	passes           []GraphitePass
}
```

GraphiteSilf is the parsed Silf table: one Silf subtable with its classes, pseudos and passes.

[[Return to contents]](#Contents)

## GraphiteSill
```v
struct GraphiteSill {
pub mut:
	version   u32
	languages []GraphiteLanguage
}
```

GraphiteSill is the parsed Sill table: language ids and their feature overrides.

[[Return to contents]](#Contents)

## GraphiteSlot
```v
struct GraphiteSlot {
pub mut:
	gid         u16
	original    int
	attrs       map[int]int
	attached_to int = -1
}
```

GraphiteSlot is one output slot after a pass. attrs holds the raw slot attributes; attached_to is the resolved target slot index, or -1 when the slot names no attachment.

[[Return to contents]](#Contents)

## attr
```v
fn (s &GraphiteSlot) attr(code int) int
```

attr answers a slot attribute by its Silf-assigned code, or zero for a slot that never set it. Zero is the unset answer, not a measured value.

[[Return to contents]](#Contents)

## user_attr
```v
fn (s &GraphiteSlot) user_attr(index int) int
```

user_attr answers a user-defined attribute by index, through the same unset-is-zero rule as attr.

[[Return to contents]](#Contents)

## Gsub
```v
struct Gsub {
pub mut:
	lookups []Lookup
	scripts []Script
	// declared is the whole FeatureList, including the features no language system enables.
	//
	// It is kept apart from the scripts for a reason that only shows up in a report. A script's features
	// are the ones its default language system enables, which is the right answer for shaping a run of
	// text and the wrong answer for "what does this font offer": a font can enable 'isol' only under a
	// tagged language, and a count built from the scripts misses it. Segoe UI is exactly that case, and
	// its FeatureList names two tags no default language system reaches. So the list is kept whole and
	// the shaping path is left reading the scripts.
	declared []Feature
	// gdef is the glyph definition table, which the lookup flags are written in terms of. A font
	// without one classifies nothing, so every glyph is unclassified and only the flags that
	// need no class do anything. That is a real answer rather than a default: a rule that says
	// "ignore the marks" against a font that does not say which glyphs are marks has to see
	// every glyph, and skipping nothing is what that means.
	gdef ?&Gdef
}
```

Gsub is a parsed GSUB table, reduced to what the positional features need.

[[Return to contents]](#Contents)

## feature_tags
```v
fn (g &Gsub) feature_tags() []string
```

feature_tags lists every feature tag the table's FeatureList names, with the duplicates a font creates by listing the same tag twice collapsed into one.

The list is the FeatureList rather than the scripts' features, and the difference is not academic. A script enables the features of one language system, which is the right question when shaping a run of text, and the wrong one when asking what a font has: Segoe UI declares 25 tags in GSUB and only 23 of them are reachable from any default language system, with 'isol' and 'locl' living under a tagged language alone. A count of 23 would say the font cannot isolate a letter, which is false. It is enabled only when the text says which language, and this engine does not ask the text.

Dubai is the other half of the shape of this: its GPOS offers a 'curs' tag, so a report of the tags says the font has cursive positioning, while nothing this engine reads will ever use it. Both facts are wanted, and they are wanted together.

[[Return to contents]](#Contents)

## script_tags
```v
fn (g &Gsub) script_tags() []string
```

script_tags lists the script tags the table declares, which is what its ScriptList holds.

The table may declare a script the font carries nothing for, and it may declare 'DFLT' rather than a real script tag. Both are reported as they are, because a caller comparing two fonts wants to know that one of them used DFLT rather than a script list.

[[Return to contents]](#Contents)

## substitute
```v
fn (g &Gsub) substitute(lookups []u16, items []Ligatable) []Ligatable
```

substitute runs a list of lookups over a run, in the order given.

The glyphs are in logical order, because that is the order the text was written in and the order a font's rules are written against. Reordering for display comes later and does not change which glyphs were substituted with which.

[[Return to contents]](#Contents)

## substitute_forms
```v
fn (g &Gsub) substitute_forms(lookups []u16, items []Ligatable, want ?JoiningForm) []Ligatable
```

substitute_forms is substitute with the run restricted to the glyphs in one joining shape.

This exists because the four joining features cannot be applied by calling substitute four times over the same run. Each of them is written against the base letters, so unmasked, `init` would claim every letter and turn the run entirely initial before `medi` ever ran. Passing the shape restricts the run to the glyphs that shape applies to, and each rule then finds the base letter it was written against.

It has to be a parameter and not a separate entry point that pre-filters the list, because a MultipleSubst rule changes the length of the list as it runs: 46 of Noto Nastaliq's 68 `init` rules turn one glyph into several, so a mask built from the input list would be addressing the wrong glyphs a few rules in.

[[Return to contents]](#Contents)

## substitute_one
```v
fn (g &Gsub) substitute_one(li u16, mut items []Ligatable, want ?JoiningForm) []Ligatable
```

substitute_one runs one lookup over a whole run.

The run is rebuilt and the effective sequence recomputed after every substitution, and the walk then resumes from just past what changed rather than from the beginning. Recomputing is not tidiness, it is the point: composing two marks can produce the glyph that a third mark's rule is written against, so a later match can be reachable only once an earlier one has been applied, and every position from before that edit is stale.

Resuming rather than restarting is what makes this terminate. Each edit consumes at least one glyph and the walk continues past all of them, so the run index under the walk strictly increases and the loop ends at the end of the run. A font whose rules do not reach a fixed point is a font this handles in one pass, which is the same contract every shaper works to.

[[Return to contents]](#Contents)

## effective
```v
fn (g &Gsub) effective(items []Ligatable, flag u16, mark_set u16, want ?JoiningForm) []int
```

effective lists the glyphs of a run that take part in matching, as indices into the run.

The flags do not merely filter the pattern, they filter the text. A mark a lookup says to ignore is not merely allowed to be missing from the pattern, it is invisible to the whole rule, which is why "letter, mark, letter" can match a pattern of two letters. That is what lets an Arabic font write a composition rule over letters at all, since a mark almost always sits between the letters whose combination it changes.

[[Return to contents]](#Contents)

## skipped
```v
fn (g &Gsub) skipped(flag u16, mark_set u16, gid u16) bool
```

skipped reports whether a lookup's flags say this glyph takes no part in matching.

A font with no glyph definition table classifies nothing, so nothing is skipped at all. That is deliberate rather than a fallback: a rule that says "ignore the marks" against a font that does not say which glyphs are marks has no way to tell a mark from a letter, and stepping over nothing is the reading that cannot substitute the wrong glyph.

[[Return to contents]](#Contents)

## apply_at
```v
fn (g &Gsub) apply_at(li u16, items []Ligatable, eff []int, at int, depth int) ?Substitution
```

apply_at runs one lookup against the run at one effective position and returns what it changed.

This is separate from the walk over a run because the two answer different questions. The walk asks where in a run a rule applies, which is the run's problem. This asks what a given lookup makes of the glyphs at a position it has been handed, which is the rule's problem, and it is what a chaining context needs in order to run a lookup of its own choosing.

[[Return to contents]](#Contents)

## ligatables
```v
fn (g &Gsub) ligatables(seq []u16, from Ligatable, is_fusion bool) []Ligatable
```

ligatables turns a replacement sequence into run items that all carry one character's cluster.

They share it because that is what they are: several glyphs of a single input character, which is the case a layout pass has to be told about separately.

A piece the font classifies as a mark is flagged as one even when the input was not: a 1:N split of a base letter produces the letter's dot components, and the font's GDEF table is what says those are marks. Without the flag they draw at the pen unplaced, which is how Nastaliq rendered its dots. A font with no GDEF answers from the input alone, which is what this did before.

A fusion is a new glyph, so the font classifies it: a ligature whose inputs are marks is still a mark only when the font says its product is one. Khmer's COENG is a mark, and every coeng fusion would otherwise ride as one — but the pstf and pref products are GDEF bases with a real advance (COENG+KHO is 0xba at 294 units, COENG+RO is 0xdc at 287), and HarfBuzz advances them as bases. Only the blwf products are GDEF marks. A single, multiple or alternate product the font positively classifies is classified the same way: a Bengali pres single turns the U-matra into a spacing variant (gid 276 is GDEF base with a 194-unit advance) and an abvs chain swaps AA and candrabindu (gid 59 is GDEF base), and a mark input staying a mark there would park both at the pen with no advance. A product the font leaves unclassified keeps the input flag, which is what a mark composing through ccmp keeps when the font never classified it.

[[Return to contents]](#Contents)

## script
```v
fn (g &Gsub) script(tag string) ?Script
```

script returns the script with the given tag.

The tag is lowercased first, because the two sources disagree on case and the engine has both: Unicode's Script property spells a tag 'Arab' while an OpenType script tag is 'arab'. Passing the Unicode spelling straight through would find nothing, and the symptom would be Arabic letters quietly drawing in their base shape with nothing to say why.

[[Return to contents]](#Contents)

## shaped_glyph
```v
fn (g &Gsub) shaped_glyph(gid u16, form JoiningForm, script string, lang string) u16
```

shaped_glyph returns the glyph that carries a shape, or the base glyph when the font has no rule for it.

script is the script of the letter rather than a fixed one, so a font that offers the same feature tag for several scripts resolves the right rule. Joining only produces Arabic shapes, so in practice this is 'arab'.

[[Return to contents]](#Contents)

## lookups_for
```v
fn (g &Gsub) lookups_for(script string, feature string) []u16
```

lookups_for returns the lookups a script's feature names, in the order to apply them.

[[Return to contents]](#Contents)

## lookups_for_lang
```v
fn (g &Gsub) lookups_for_lang(script string, lang string, feature string) []u16
```

lookups_for_lang is lookups_for under a language: the tagged language system when the font names it, the default language system otherwise. An empty language is the default, which is what every line shaped before the language control existed. A language the font does not tag falls back to the default the way HarfBuzz falls back, rather than to nothing.

[[Return to contents]](#Contents)

## apply_records
```v
fn (g &Gsub) apply_records(records []ChainRecord, m ChainMatch, items []Ligatable,
	eff []int, depth int) ?Substitution
```

apply_records runs a matched context's records against the run. Records run from the last input position backwards, which is what lets each one be run against the run as it stands: every edit made so far was at a higher index, and changing the length of a list after an index does not move that index. Both chaining and plain contexts share it, because a matched pattern is a matched pattern whichever table named it.

A nested lookup reads the run from its own position onward, not a single glyph: a chaining record that nests a ligature (Bengali cjct fusing consonant, halant, consonant through lookup 56) has to see the components that follow, and a one-glyph window starves every multi-glyph match while changing nothing for the single substitutions the window was written for.

[[Return to contents]](#Contents)

## apply_chain
```v
fn (g &Gsub) apply_chain(lookup Lookup, items []Ligatable, eff []int, at int,
	depth int) ?Substitution
```

apply_chain runs a chaining context's records against the run once its pattern has matched.

The first subtable whose pattern matches claims the glyph, even when it names no records at all: a no-op match still ends the search. MS Gothic's ccmp keeps a rule that expands a dakuten into a dotted circle plus the mark behind a rule that matches a dakuten after any of 127 bases and names nothing, and trying on past the no-op draws the dotted circle on every composed kana exactly as HarfBuzz does not.

[[Return to contents]](#Contents)

## apply_context
```v
fn (g &Gsub) apply_context(lookup Lookup, items []Ligatable, eff []int, at int,
	depth int) ?Substitution
```

apply_context runs a plain context's rules against the run: the first rule whose input follows the covered glyph wins, and its records run through the same path as a chain's.

[[Return to contents]](#Contents)

## match_context_at
```v
fn (g &Gsub) match_context_at(rule &ContextRule, eff []int, items []Ligatable,
	at int) ?ChainMatch
```

match_context_at tests one plain-context rule at one effective position: the covered glyph is already known to match, so the rule's input list is checked against the glyphs that follow it, in order, with nothing skipped that the effective sequence kept.

[[Return to contents]](#Contents)

## match_chain_at
```v
fn (g &Gsub) match_chain_at(c &ChainContext3, eff []int, items []Ligatable,
	at int) ?ChainMatch
```

match_chain_at tests a context's pattern at one effective position.

The backtrack and lookahead lists are both written nearest glyph first, in logical order, and that does not change with the right to left flag: the flag is about the order substitutions are applied in, not about the order a font writes its pattern in.

[[Return to contents]](#Contents)

## match_context_class_at
```v
fn (g &Gsub) match_context_class_at(cc &ContextClass2, eff []int, items []Ligatable,
	at int) ?(ChainMatch, ContextClassRule)
```

match_context_class_at tests every rule of a class subtable's selected set at one effective position. The coverage gates first — a glyph it does not name starts no rule — and then the input class of the glyph selects the set; the first rule whose input classes all match wins. The covered glyph is already known to match, so the rule's input list is checked against the glyphs that follow it.

It returns the match together with the rule that matched, because the records belong to the rule rather than to the subtable.

[[Return to contents]](#Contents)

## match_chain_glyph_at
```v
fn (g &Gsub) match_chain_glyph_at(cg &ChainGlyphSub1, eff []int, items []Ligatable,
	at int) ?(ChainMatch, GlyphChainRule)
```

match_chain_glyph_at tests every rule of a glyph subtable's selected set at one effective position. The coverage gates first — a glyph it does not name starts no rule — and then the coverage index selects the set; the first rule whose three glyph-id sequences all match wins.

It returns the match together with the rule that matched, because the span check and the records both belong to the rule rather than to the subtable.

[[Return to contents]](#Contents)

## match_chain_class_at
```v
fn (g &Gsub) match_chain_class_at(cc &ChainClassSub2, eff []int, items []Ligatable,
	at int) ?(ChainMatch, ClassChainRule)
```

match_chain_class_at tests every rule of a class subtable's selected set at one effective position. The coverage gates first — a glyph it does not name starts no rule — and then the input class of the glyph selects the set; the first rule whose three class sequences all match wins.

It returns the match together with the rule that matched, because the span check and the records both belong to the rule rather than to the subtable.

[[Return to contents]](#Contents)

## apply_ligature
```v
fn (g &Gsub) apply_ligature(lookup Lookup, items []Ligatable, eff []int, at int) ?Substitution
```

apply_ligature fuses the run at a position.

The components are matched against the effective sequence rather than against the run, so a ligature rule still applies when a mark sits between the letters it names. When a mark does sit between them the rule is then refused, because fusing across it would swallow the mark. The letters stay apart, which is legible, rather than the mark vanishing, which is not.

[[Return to contents]](#Contents)

## apply
```v
fn (g &Gsub) apply(lookups []u16, gid u16) u16
```

apply runs a list of lookups over one glyph and returns the result. A lookup that does not cover the glyph leaves it alone, which is what lets a feature be a set of small rules rather than one complete mapping.

[[Return to contents]](#Contents)

## GvarGlyphDelta
```v
struct GvarGlyphDelta {
pub:
	dx []i16
	dy []i16
}
```

GvarGlyphDelta is one glyph's deltas for the single tuple build_gvar emits. dx and dy must have the same length, one signed value per outline point plus the four phantom points, in the glyf point order the reader uses. An all-zero pair is not stored at all: the glyph gets an empty variation range and reads back unchanged, which is what a zero-scalar tuple would contribute.

[[Return to contents]](#Contents)

## HintedOutline
```v
struct HintedOutline {
pub mut:
	xs      []int
	ys      []int
	end_pts []int
	scale   f64
	upm     int
}
```

HintedOutline is one glyph's grid-fitted points in pixel space: every TrueType point scaled by em_px/upm and rounded onto the grid with var_ot_round, contour ends carried over. Empty when the glyph has no outline (a space) or the font has no TrueType outlines (CFF).

[[Return to contents]](#Contents)

## is_empty
```v
fn (o &HintedOutline) is_empty() bool
```

is_empty reports whether the hinter had no points to fit.

[[Return to contents]](#Contents)

## n_points
```v
fn (o &HintedOutline) n_points() int
```

n_points answers how many fitted points the outline holds.

[[Return to contents]](#Contents)

## bounds
```v
fn (o &HintedOutline) bounds() (int, int, int, int)
```

bounds answers the inclusive pixel bounds (xmin, ymin, xmax, ymax) of the fitted points. Zeros when empty; the caller, not this function, decides what an empty glyph's box is.

[[Return to contents]](#Contents)

## HvarDeltaMap
```v
struct HvarDeltaMap {
pub:
	present  bool
	var_idxs []int
}
```

HvarDeltaMap is a parsed DeltaSetIndexMap: glyph id to varIdx. When present is false the table offset was NULL and the lookup is the identity (outer 0, inner gid).

[[Return to contents]](#Contents)

## HvarTable
```v
struct HvarTable {
pub:
	has_store bool
	store     HvarVarStore
	adv_map   HvarDeltaMap
	lsb_map   HvarDeltaMap
	rsb_map   HvarDeltaMap
}
```

HvarTable is a parsed HVAR table: the store plus the three glyph maps. Only the advance map is populated in the corpus; lsb/rsb stay absent (NULL offset) on every committed variable face.

[[Return to contents]](#Contents)

## HvarTriple
```v
struct HvarTriple {
pub:
	start f64
	peak  f64
	end   f64
}
```

HvarTriple is one axis of one variation region: start, peak and end in normalized coordinates, decoded from F2DOT14.

[[Return to contents]](#Contents)

## HvarVarData
```v
struct HvarVarData {
pub:
	region_indexes []int
	// deltas[item][region_pos] in font units.
	deltas [][]int
}
```

HvarVarData is one ItemVariationData subtable: the region indexes its items share and the deltas per item, one per region index.

[[Return to contents]](#Contents)

## HvarVarStore
```v
struct HvarVarStore {
pub:
	axis_count int
	// regions[region_idx][axis_idx].
	regions [][]HvarTriple
	datas   []HvarVarData
}
```

HvarVarStore is a parsed ItemVariationStore: the axis count its regions span, the regions themselves and the data subtables.

[[Return to contents]](#Contents)

## IftHeader
```v
struct IftHeader {
pub:
	major_version u16
	minor_version u16
	format        u16
	reserved      u16
	patch_count   u32
}
```

IftHeader is the 12-byte `IFT ` header. patchCount must equal the number of entries in the font's `IFTP` table; apply_ift_patches enforces that.

[[Return to contents]](#Contents)

## IftPatchEntry
```v
struct IftPatchEntry {
pub:
	tag   string
	flags u32
	data  []u8
}
```

IftPatchEntry is one table patch: the target tag, the operation flags and the full replacement bytes. A tag absent from the base font is an addition; a tag present there is a replacement. The distinction is in the flags, so apply never silently invents a table or drops one.

[[Return to contents]](#Contents)

## IftpTable
```v
struct IftpTable {
pub:
	format  u16
	entries []IftPatchEntry
}
```

IftpTable is a decoded `IFTP` format 1 dictionary.

[[Return to contents]](#Contents)

## InstanceSpec
```v
struct InstanceSpec {
pub:
	subfamily_name_id  u16
	flags              u16
	coords             []f64
	postscript_name_id u16
}
```

InstanceSpec is one named point in the design space: the name ID the `name` table resolves (see build_name_with_extras), the instance flags, one coordinate per axis in axis order, and an optional PostScript name ID (0 means the trailing field is absent). A nonzero PostScript ID on any instance makes every record carry the field, the way a uniform instanceSize requires.

[[Return to contents]](#Contents)

## InstancedOutline
```v
struct InstancedOutline {
pub mut:
	// xs and ys are the instanced point coordinates in design units, in `glyf`
	// order, contours running back to back the way the outline stores them.
	xs []int
	ys []int
	// end_pts are the contour end indices, the same numbers the `glyf` reader
	// reports for the uninterpolated outline: instancing moves points, it
	// never adds or removes them.
	end_pts []int
	// advance_dx is how much wider the glyph got, in design units, derived
	// from the two horizontal phantom points (right minus left, rounded).
	// The instanced advance is the base `hmtx` advance plus this. When the
	// font carries `HVAR` that table overrides it; see the module comment.
	advance_dx int
}
```

InstancedOutline is one glyph outline at one point in the design space.

[[Return to contents]](#Contents)

## KernChainPair
```v
struct KernChainPair {
pub mut:
	x     int
	y     int
	found bool
}
```

KernChainPair is one adjacent pair's chaining adjustment: the SinglePos placements the run's chaining kern lookups ask for, summed the way context_offset sums them for one pair. found tells a real zero from no rule at all, the same distinction context_offset's none carries.

[[Return to contents]](#Contents)

## KernPair
```v
struct KernPair {
pub:
	left  u16
	right u16
	value i16
}
```

KernPair is one legacy kerning pair: tighten left's advance by value design units when right follows it. Value is signed: negative closes the pair up, positive opens it.

[[Return to contents]](#Contents)

## KernTable
```v
struct KernTable {
pub mut:
	pairs []KernPair
}
```

KernTable is a parsed legacy `kern` table, reduced to its usable pairs.

pairs holds every horizontal format-0 pair of every accepted subtable, deduplicated keeping the first occurrence and sorted by (left, right), so lookup is a binary search. Duplicates across subtables are pathological — a font writes one value per pair — and first-wins keeps the answer deterministic whichever subtable a second one repeats.

[[Return to contents]](#Contents)

## offset_for
```v
fn (t &KernTable) offset_for(left u16, right u16) ?int
```

offset_for answers the legacy adjustment for one pair of glyph ids, in design units: negative tightens, positive opens. None means the table names no rule for this pair, which is the common case — most pairs are unkerned — and the caller leaves the advance alone rather than inventing a value for it.

[[Return to contents]](#Contents)

## Ligatable
```v
struct Ligatable {
pub mut:
	gid     u16
	cluster int
	// source is the position this item had in the list that went in. A fused run is shorter than
	// what it replaced, so the two lists do not line up and the caller cannot work out which
	// original glyph a fused one came from by counting. It is the first glyph of the run, whose
	// font, shape and mark flag are the ones the fused glyph inherits.
	source int
	// form is the joining shape this glyph is drawn in, or isolated when nothing has said otherwise.
	//
	// It rides here rather than being passed alongside the list because a rule that turns one glyph
	// into several changes the length of the list, so anything indexing it by position goes stale
	// the moment a substitution fires. Travelling with the glyph is the only way a mask stays
	// aligned with the run it is masking.
	form JoiningForm
	// is_mark says this glyph is a combining mark, which takes no part in joining but does take part in
	// the features that name a shape, because in Arabic those features double as mark composition.
	is_mark bool
}
```

Ligatable is what a ligature pass needs to know about one glyph on a line: which glyph it is, and which input character it came from. The fused glyph keeps the cluster of the first glyph it swallowed, which is what makes a ligature traceable back to the text it stands for.

[[Return to contents]](#Contents)

## LigatureAnchorPair
```v
struct LigatureAnchorPair {
pub mut:
	ligature Anchor
	mark     Anchor
}
```

LigatureAnchorPair is one component's anchor for one mark class: the point on the ligature a mark of that class meets at. The point on the mark lives once per mark in the rule's mark array, not once per component — a ComponentRecord carries one offset per class, not two — so the mark half of the pair is always empty and offset_for reads it from the mark array.

[[Return to contents]](#Contents)

## LigatureComponent
```v
struct LigatureComponent {
pub mut:
	pairs []LigatureAnchorPair
}
```

LigatureComponent is one component of one ligature, with a pair of anchors per mark class.

[[Return to contents]](#Contents)

## LigatureMatch
```v
struct LigatureMatch {
pub mut:
	glyph    u16
	consumed int
}
```

LigatureMatch is the outcome of a fusion: the glyph that replaces the run, and how many glyphs it swallowed.

[[Return to contents]](#Contents)

## LigatureRule
```v
struct LigatureRule {
pub mut:
	// glyph is what the run becomes.
	glyph u16
	// components are the glyphs that follow the first one and are swallowed with it. The first
	// glyph is not listed, because it is the one the coverage is indexed by and every rule in a
	// set starts with the same one.
	components []u16
}
```

LigatureRule is one way a run of glyphs can be fused into a single glyph.

[[Return to contents]](#Contents)

## LigatureSet
```v
struct LigatureSet {
pub mut:
	// first is the glyph these rules begin with.
	first u16
	rules []LigatureRule
}
```

LigatureSet holds every rule that starts with one particular glyph, longest first as the specification requires it to be written.

[[Return to contents]](#Contents)

## Lookup
```v
struct Lookup {
pub mut:
	kind u16
	// flag says which glyphs the rules take part in, as a set of gsub_flag bits.
	flag u16
	// mark_set names the mark filtering set to use, and is only meaningful when
	// gsub_flag_use_mark_filtering_set is set.
	mark_set   u16
	singles    []SingleSubst
	alternates []AlternateSubst
	ligatures  []LigatureSet
	multiples  []MultipleSubst
	chains     []ChainContext3
	// context_coverage names the first glyph of each plain-context rule, and
	// context_sets holds one rule list per covered glyph, in coverage order. A NULL
	// set offset parses to an empty list rather than shifting the rest, for the same
	// positional reason an empty multiple sequence is kept.
	context_coverage []CoverageRange
	context_sets     [][]ContextRule
	// context_classes holds the class-based plain-context subtables (format 2), one
	// per subtable in the order read. A lookup holds one context kind or the other.
	context_classes []ContextClass2
	// chain_glyphs holds the glyph-based chaining subtables (format 1), and
	// chain_classes holds the class-based ones (format 2). Like the plain side, a
	// lookup holds one chaining kind or the other.
	chain_glyphs  []ChainGlyphSub1
	chain_classes []ChainClassSub2
	// longest_ligature is how many components the longest ligature rule in this lookup has, and so
	// how many glyphs a match can read past the one it starts from.
	//
	// It is counted once when the lookup is parsed rather than while matching, because the matcher
	// needs an upper bound on how much of the run to look at and recomputing that bound at every
	// position of every run is the same walk it is trying to avoid. A lookup with no ligature rules
	// leaves it at zero, which is the correct bound: nothing can read past the first glyph.
	longest_ligature int
}
```

Lookup is one GSUB lookup, holding the rules of the kinds this milestone applies.

[[Return to contents]](#Contents)

## match_ligature
```v
fn (l &Lookup) match_ligature(gids []Ligatable, at int) ?LigatureMatch
```

match_ligature finds the longest rule that fuses a run of glyphs starting at a given position, or none when the run does not fuse.

Longest wins rather than first, because a font that offers both a two-glyph and a three-glyph rule for the same opening letter has to be given the three-glyph one, or "lam lam alef" would come out as a ligature plus a loose letter. The sets are already sorted that way when they are parsed, and this walks them in order, so the first rule that matches is the longest.

[[Return to contents]](#Contents)

## MarkToBase
```v
struct MarkToBase {
pub mut:
	// mark_ranges is the coverage of the marks this lookup covers.
	mark_ranges []CoverageRange
	// base_ranges is the coverage of the bases it can attach to.
	base_ranges []CoverageRange
	// class_count is how many anchors each base carries.
	class_count int
	// mark_anchors and mark_classes are indexed by the mark's coverage index, which is the
	// order the mark array is written in.
	mark_anchors []Anchor
	mark_classes []u16
	// base_anchors is indexed by the base's coverage index, and each entry is indexed by the
	// mark's class.
	base_anchors [][]Anchor
}
```

MarkToBase is one mark-to-base lookup: for a mark and a base, the offset that puts the mark onto one of the base's anchors.

[[Return to contents]](#Contents)

## offset_for
```v
fn (rule &MarkToBase) offset_for(mark_gid u16, base_gid u16) ?Anchor
```

offset_for finds the attachment for one mark and base pair within a single rule.

The mark class the font recorded in its own mark array wins over the one the caller asked with. Both come from the same GDEF, so they agree, and reading it from the lookup keeps the rule self contained: a caller that has not read GDEF still gets the right anchor.

[[Return to contents]](#Contents)

## MarkToLigature
```v
struct MarkToLigature {
pub mut:
	// mark_ranges is the coverage of the marks this lookup covers.
	mark_ranges []CoverageRange
	// ligature_ranges is the coverage of the ligatures it can attach to.
	ligature_ranges []CoverageRange
	// class_count is how many mark classes there are, and so how many anchor pairs each component
	// carries.
	class_count int
	// mark_anchors and mark_classes are indexed by the mark's coverage index, which is the order
	// the mark array is written in.
	mark_anchors []Anchor
	mark_classes []u16
	// components is indexed by the ligature's coverage index, and each entry is that ligature's
	// components in order.
	components [][]LigatureComponent
}
```

MarkToLigature is one mark-to-ligature lookup: where a mark goes on a ligature, which is not the same place for every part of the ligature.

A lam-alef is the case this exists for. The pair is drawn as one glyph, and a mark written after it belongs to the alef rather than to the lam, so the font carries an anchor per component and the engine has to know which component the mark belongs to. A mark written after the pair belongs to the last component, which is the only case a caller can express today: a mark in the middle of a lam-alef is a third thing, and one this does not model.

[[Return to contents]](#Contents)

## offset_for
```v
fn (rule &MarkToLigature) offset_for(mark_gid u16, ligature_gid u16) ?Offset2
```

offset_for finds the attachment for one mark on one component of one ligature.

The component is the last one that carries a ligature anchor for the mark's class, because a mark written after a fused pair belongs to the pair's last character: Khmer KAKABAT after a KA+SRAII ligature rides the SRII component's anchor, and taking the first lands it a full component to the left of HarfBuzz. A font that fills only the first component still resolves, because the scan stops at whatever carries an anchor: Tahoma's lam-alef keeps its anchors on the first component, and the scan finds them there.

Both anchors have to be there. A ligature anchor on its own says where a mark goes but not which way up the mark should sit, and a mark anchor on its own says where the mark's own origin belongs but nothing about the ligature, so a pair with only one half present is not enough to place the mark and none is returned.

[[Return to contents]](#Contents)

## MathAssembly
```v
struct MathAssembly {
pub mut:
	italics_correction int
	parts              []MathPart
}
```

MathAssembly is how a stretchy glyph is built when no single variant is tall enough: the italics correction of the assembled shape and its parts in order.

[[Return to contents]](#Contents)

## MathConstruction
```v
struct MathConstruction {
pub mut:
	variants []MathVariant
	assembly ?MathAssembly
}
```

MathConstruction is everything the MathVariants table says about one stretchy glyph: its larger sizes and, when those run out, its assembly.

[[Return to contents]](#Contents)

## MathPart
```v
struct MathPart {
pub mut:
	glyph           u16
	start_connector u16
	end_connector   u16
	full_advance    u16
	is_extender     bool
}
```

MathPart is one piece of a glyph assembly: the glyph, the connector lengths that overlap its neighbours, how far the pen moves past it, and whether it repeats to fill the middle (an extender).

[[Return to contents]](#Contents)

## MathTable
```v
struct MathTable {
pub mut:
	constants     [56]int
	italics_cover []CoverageRange
	italics       []int
	accents_cover []CoverageRange
	accents       []int
	extended      []CoverageRange
	vert_cover    []CoverageRange
	vert_constr   []MathConstruction
	horiz_cover   []CoverageRange
	horiz_constr  []MathConstruction
	min_overlap   int
}
```

MathTable is a parsed MATH table: the constants and, per coverage index, the italics corrections, top accents, extended-shape flags and the vertical and horizontal constructions.

[[Return to contents]](#Contents)

## constant
```v
fn (t &MathTable) constant(c MathConstant) int
```

constant returns one MATH constant in the units the table stores: a percentage for the two script scales, design units for the rest.

[[Return to contents]](#Contents)

## italics_correction
```v
fn (t &MathTable) italics_correction(gid u16) int
```

italics_correction returns the glyph's italics correction in design units: how far right a superscript or limit sits past the glyph's right edge. Zero means the font names none, which for an upright glyph is the usual case rather than a miss.

[[Return to contents]](#Contents)

## top_accent_attachment
```v
fn (t &MathTable) top_accent_attachment(gid u16) int
```

top_accent_attachment returns where a top accent centres over the glyph, measured from the glyph origin in design units. Zero means the font names none.

[[Return to contents]](#Contents)

## is_extended_shape
```v
fn (t &MathTable) is_extended_shape(gid u16) bool
```

is_extended_shape reports whether the glyph is an extended shape: one the engine may draw larger by choosing a variant or assembling parts.

[[Return to contents]](#Contents)

## covers_top_accent
```v
fn (t &MathTable) covers_top_accent(gid u16) bool
```

covers_top_accent reports whether the font names a top accent attachment for gid. A covered zero is a named zero; an uncovered glyph falls back to half its advance, which is why the two need telling apart.

[[Return to contents]](#Contents)

## stretch_glyphs_for
```v
fn (t &MathTable) stretch_glyphs_for(gid u16) []u16
```

stretch_glyphs_for lists every glyph the stretch constructions covering gid name: variant glyphs and assembly parts, both directions. Empty when the font stretches gid no way. The subset closure keeps these: the table is copied verbatim, so a variant resolves either way, but without its outline it draws nothing.

[[Return to contents]](#Contents)

## variants
```v
fn (t &MathTable) variants(gid u16, vertical bool) []MathVariant
```

variants returns the glyph's larger sizes along the stretch direction, in order, starting with the base size. Empty means the font offers no larger size in that direction.

[[Return to contents]](#Contents)

## assembly
```v
fn (t &MathTable) assembly(gid u16, vertical bool) ?MathAssembly
```

assembly returns how the glyph is built when no variant is tall enough, or none when the font names no assembly for it.

[[Return to contents]](#Contents)

## min_connector_overlap
```v
fn (t &MathTable) min_connector_overlap() int
```

min_connector_overlap returns the minimum overlap of two assembly parts, in design units: parts are placed this much closer than their connector lengths alone would put them.

[[Return to contents]](#Contents)

## MathVariant
```v
struct MathVariant {
pub mut:
	glyph   u16
	advance u16
}
```

MathVariant is one size of a stretchy glyph: the glyph to draw and how far it reaches along the stretch direction, in design units.

[[Return to contents]](#Contents)

## MultipleSubst
```v
struct MultipleSubst {
pub mut:
	// ranges is the coverage, which indexes the sequence list below.
	ranges []CoverageRange
	// sequences is one replacement list per covered glyph, in coverage order.
	sequences [][]u16
}
```

MultipleSubst is one rule that turns a single glyph into a sequence of them.

It is the mirror image of a ligature, and it is the only substitution that makes one input character into more than one glyph. That is why it needs its own bookkeeping downstream: a ligature leaves a gap to be covered by one glyph, whereas this fills one character with several glyphs, and a layout pass that assumes one glyph per character has to be told about the difference.

[[Return to contents]](#Contents)

## MvarRecord
```v
struct MvarRecord {
pub:
	tag     string
	var_idx int
}
```

MvarRecord pairs a four-letter metric tag (cpht, stro, xhgt, ...) with its combined variation index.

[[Return to contents]](#Contents)

## MvarTable
```v
struct MvarTable {
pub:
	has_store bool
	store     HvarVarStore
	records   []MvarRecord
}
```

MvarTable is a parsed MVAR table: the store plus the value records.

[[Return to contents]](#Contents)

## NameEntry
```v
struct NameEntry {
pub:
	id    u16
	value string
}
```

NameEntry is one caller-supplied extra record for build_name_with_extras: a Windows Unicode English-US name ID and its string. IDs must be above 6 and strictly increasing, so the table stays sorted by name ID the way the four minimal records are.

[[Return to contents]](#Contents)

## Offset2
```v
struct Offset2 {
pub:
	x i32
	y i32
}
```

Offset2 is a displacement in font design units, with y positive upwards. It is returned as an option everywhere it appears, because a font that does not say where to put a mark has to be distinguishable from a font that says to put it at the origin.

[[Return to contents]](#Contents)

## PairPos
```v
struct PairPos {
pub mut:
	// first_ranges is the coverage of the first glyph of a pair, which is the glyph that moves.
	first_ranges []CoverageRange
	// value_format1 and value_format2 are the field masks of the first and second sides. They are
	// kept because they say how wide a record is, which is what steps the reader onto the next pair.
	value_format1 u16
	value_format2 u16
	// pair_sets is the set of rules of format 1, indexed by the first glyph's coverage index.
	pair_sets []PairSet
	// class_def1 and class_def2 are the class definitions of format 2. A glyph's class says which
	// column or row of the matrix its adjustment is in, which is how a font writes one rule for a
	// group of glyphs rather than one rule for each pair.
	class_def1 ClassDef
	class_def2 ClassDef
	// class1_records is indexed by the second glyph's class, and each entry is that row of the
	// matrix: one value for every class the first glyph might be in.
	class1_records [][]PairValue
	// class2_records is the last column, which is what a glyph with a valueFormat2 of zero gets.
	class2_records []PairValue
	// is_format2 says which format the subtable declared, and is what the lookup does with it.
	is_format2 bool
}
```

PairPos is one pair-adjustment rule: for a covered first glyph, how far to move it and the glyph that follows it.

The two formats are kept apart in the fields rather than resolved at parse time, because they share a header and diverge immediately after it: format 1 has a pairSetCount where format 2 has two class definitions, so reading one as the other produces a plausible count and rows of numbers that are not adjustments of anything.

[[Return to contents]](#Contents)

## offset_for
```v
fn (rule &PairPos) offset_for(left_gid u16, right_gid u16) ?Anchor
```

offset_for finds the adjustment for one pair of glyphs within a single rule.

The two formats are answered from different tables and it is worth saying which, because the answer is the same number either way and only one of them can be checked by looking.

Format 1 names each pair, so it has to find the first glyph in its coverage, then the second glyph in that glyph's own set. The second coverage is what says how many records follow, and a record is found through it rather than by assuming an order, so a font that writes its records in a different order still works.

Format 2 names no pair at all. It says what class each glyph is in and looks the answer up in a matrix, so every pair of glyphs in two classes shares one adjustment. A font that uses it has usually also written a format 1 rule for the pairs it wants to treat differently, and a lookup holds both, so the order of the rules decides which one is reached.

The adjustment returned is the first glyph's, and it is only reported when it is a change of advance. A record that only moves a glyph without changing the gap is a placement rule, and reporting it as a kern would take a letter out from under its neighbour.

[[Return to contents]](#Contents)

## offset_for_vertical
```v
fn (rule &PairPos) offset_for_vertical(left_gid u16, right_gid u16) ?Anchor
```

offset_for_vertical finds the vertical adjustment for one pair of glyphs within a single rule.

It walks the same tables as offset_for, and the answer is reported when it changes the vertical advance rather than the horizontal one: a vkrn record carries only a y advance, which the horizontal gate reads as no kern at all.

[[Return to contents]](#Contents)

## PairSet
```v
struct PairSet {
pub mut:
	// seconds are the second glyphs, in the order the records are written.
	seconds []u16
	// records is indexed the same way as seconds, and holds the two sides of the adjustment in order.
	records [][]PairValue
}
```

PairSet is every adjustment one first glyph has.

A PairSet has no coverage. It names the second glyphs as an array of glyph ids, in the order the records that follow are written, so a record is found by counting along the array rather than by looking the glyph up in a coverage. Reading a coverage at the offset where the second glyphs start reads the first glyph id as a coverage format, which is not 1 or 2, so the whole set comes back empty and the format reports as having no rules at all.

[[Return to contents]](#Contents)

## PairValue
```v
struct PairValue {
pub mut:
	x_placement i16
	y_placement i16
	x_advance   i16
	y_advance   i16
	// format is the value format of the side this record came from, which is what says whether a
	// field is present or merely zero.
	format u16
}
```

parse_pair_pos reads one PairPos subtable, in whichever of the two formats it declares.

The formats are the same rule with a different indexing scheme, and the format is the first field because the two cannot be told apart any other way: both start with a coverage, and both go on writing structures whose width depends on the value formats.

Format 1 names every pair. Format 2 says which glyphs share an adjustment by class and writes the adjustments in a matrix, which is how a font keeps a kerning table to a size that can be shipped. PairValue is one side of a pair adjustment: the four numbers a font can change about a glyph, and which of them it wrote.

The four are placement and advance in each direction, and they are not the same adjustment: xPlacement moves the glyph where it is drawn without changing how far the pen travels, and xAdvance changes the gap after it. Kerning uses xAdvance, because the whole point is the space between two letters, and a rule that used xPlacement instead would move the first letter out from under the second one and leave the gap the same.

Which fields a record has is decided by the subtable's value format, not by the record itself, so this keeps a mask per side. A record with x of zero and no x at all is not a kern of nothing, it is a rule that says nothing about the horizontal, and the two cannot be told apart without it.

[[Return to contents]](#Contents)

## has_x_advance
```v
fn (v &PairValue) has_x_advance() bool
```

present_x_advance reports whether this record adjusts the horizontal advance at all, which is what kerning is. A rule that adjusts only a placement is not a kern, and applying it as one would move a letter without closing the gap.

[[Return to contents]](#Contents)

## has_y_advance
```v
fn (v &PairValue) has_y_advance() bool
```

present_y_advance reports whether this record adjusts the vertical advance at all, which is what vertical kerning is. A vkrn record carries only this, so the horizontal gate drops it.

[[Return to contents]](#Contents)

## PosOverride
```v
struct PosOverride {
pub mut:
	index int
	value PairValue
}
```

PosOverride is one format 2 exception: a set of coverage indices and the value they take instead of the rule's single value.

[[Return to contents]](#Contents)

## Reader
```v
struct Reader {
	data []u8
}
```

Reader is a bounds-checked big-endian view over a byte slice. Reads are positional rather than cursor-based, and going past the end yields zero rather than panicking; use has() when a zero and an absent byte must be told apart.

[[Return to contents]](#Contents)

## len
```v
fn (r &Reader) len() int
```

len answers how many bytes the view holds.

[[Return to contents]](#Contents)

## has
```v
fn (r &Reader) has(off int, n int) bool
```

has reports whether off .. off+n lies fully inside the buffer.

[[Return to contents]](#Contents)

## u8_at
```v
fn (r &Reader) u8_at(off int) u8
```

u8_at reads one byte, or zero past the end.

[[Return to contents]](#Contents)

## u16_at
```v
fn (r &Reader) u16_at(off int) u16
```

u16_at reads one big-endian word, or zero past the end.

[[Return to contents]](#Contents)

## i16_at
```v
fn (r &Reader) i16_at(off int) i16
```

i16_at reads one big-endian signed word, or zero past the end.

[[Return to contents]](#Contents)

## u32_at
```v
fn (r &Reader) u32_at(off int) u32
```

u32_at reads one big-endian double word, or zero past the end.

[[Return to contents]](#Contents)

## u24_at
```v
fn (r &Reader) u24_at(off int) u32
```

u24_at reads a big-endian 24-bit value at off.

cmap formats 13 and 14 store codepoints as uint24, which is a specification quirk rather than a space-saving one: a codepoint fits in 21 bits and the format's own authors still wrote three bytes. Both formats are read through here.

The width matters more than it looks. A uint24 read as a uint32 picks up the following byte as its low byte, so a codepoint at the end of a table reads as a different and much larger codepoint — one that is not in the table and therefore answers "no opinion" instead of an error. Reading it as a uint16 instead loses the top eight bits and collides codepoints a quarter of a million apart.

[[Return to contents]](#Contents)

## i32_at
```v
fn (r &Reader) i32_at(off int) i32
```

i32_at reads one big-endian signed double word, or zero past the end.

[[Return to contents]](#Contents)

## u64_at
```v
fn (r &Reader) u64_at(off int) u64
```

u64_at reads one big-endian quad word, or zero past the end.

[[Return to contents]](#Contents)

## tag_at
```v
fn (r &Reader) tag_at(off int) string
```

tag_at reads the 4-byte table tag at off as a string. Non-printable bytes become '.', which keeps malformed tags visible in diagnostics.

[[Return to contents]](#Contents)

## ResolvedSubtable
```v
struct ResolvedSubtable {
pub mut:
	kind u16
	at   int
	// length is the subtable's own length in bytes, or zero when nothing states one.
	//
	// Only an extension states one: ExtensionPos writes a uint32 extensionLength after its offset, and
	// the reader had no use for it until a format that runs to the end of its subtable. A lookup's
	// own subtable offsets carry no length, so a subtable reached directly has none and a parser that
	// needs a bound has to find another.
	length int
	// wrapper is where that length is measured from, which is the start of the extension rather than
	// the start of the subtable it points at.
	wrapper int
}
```

ResolvedSubtable is a subtable together with the lookup type that actually governs it. It is shared with the substitution parser, because the idea is the same: a lookup header may point at an extension that names the real type and where it lives.

[[Return to contents]](#Contents)

## Sbix
```v
struct Sbix {
	strikes []SbixStrike
}
```

Sbix is a parsed sbix table: the strikes keyed by ppem in table order.

[[Return to contents]](#Contents)

## num_strikes
```v
fn (s &Sbix) num_strikes() int
```

num_strikes answers how many strikes the table carries.

[[Return to contents]](#Contents)

## strike_for
```v
fn (s &Sbix) strike_for(ppem u16) !SbixStrike
```

strike_for answers the strike drawn for ppem.

[[Return to contents]](#Contents)

## sbix_glyph
```v
fn (s &Sbix) sbix_glyph(ppem u16, gid u16) !SbixGlyph
```

sbix_glyph answers strike ppem's blob for gid, following 'dupe' chains to the blob they name. A loop, a dupe past the face, or a missing glyph is an error rather than an empty blob: the strike has nothing to say about that glyph, and an empty box would claim it drew blank.

[[Return to contents]](#Contents)

## SbixGlyph
```v
struct SbixGlyph {
pub:
	origin_x     int
	origin_y     int
	graphic_type string
	data         []u8
	dupe_gid     u16
	is_dupe      bool
}
```

SbixGlyph is one sbix glyph blob: the origin the screen point sits at, the graphic type ('png ', 'dupe', ...), and the payload after the 8-byte header. A 'dupe' payload is a glyph id whose own blob should be used instead, which is_dupe reports and dupe_gid names.

[[Return to contents]](#Contents)

## SbixStrike
```v
struct SbixStrike {
pub:
	ppem       u16
	resolution u16
	blobs      map[u16]SbixGlyph
}
```

SbixStrike is one sbix strike: the ppem it was drawn for and the glyph blobs indexed by glyph id. Missing glyphs (equal offsets) are absent from the map rather than empty blobs: a strike that never drew a glyph has nothing to say about it.

[[Return to contents]](#Contents)

## Script
```v
struct Script {
pub mut:
	tag      string
	features []ScriptFeature
	// langs holds every tagged language system in the script, in the order the
	// ScriptList names them. A language override resolves here; an empty
	// language answers `features`, which is the default language system.
	langs []ScriptLang
}
```

Script is one script in the table, with its features in the order the language system lists them. Order is kept because a font can give the same feature more than one lookup and the order decides which wins.

[[Return to contents]](#Contents)

## ScriptFeature
```v
struct ScriptFeature {
pub mut:
	tag     string
	lookups []u16
}
```

ScriptFeature pairs a feature tag with the lookups it names, for one script.

[[Return to contents]](#Contents)

## ScriptLang
```v
struct ScriptLang {
pub mut:
	tag      string
	features []ScriptFeature
}
```

ScriptLang is one tagged language inside a script: its tag and the features that language system enables. The default language system is not listed here; it is `Script.features`, which is what every line shaped before the language control existed.

[[Return to contents]](#Contents)

## Sfnt
```v
struct Sfnt {
pub mut:
	data []u8
	// base is the byte offset of this font inside data. It is 0 for a plain
	// font and non-zero for the n-th member of a 'ttcf' collection.
	base int
	// sfnt_version is the raw 4-byte tag: 0x00010000 for glyf outlines, 'OTTO'
	// for CFF outlines, 'true' for the classic Apple variant.
	sfnt_version u32
	tables       map[string]TableRecord
}
```

Sfnt is a parsed sfnt container: the table directory of one font, which may be the first member of a TrueType collection.

[[Return to contents]](#Contents)

## has
```v
fn (s &Sfnt) has(tag string) bool
```

has reports whether the font carries the named table.

[[Return to contents]](#Contents)

## record
```v
fn (s &Sfnt) record(tag string) ?TableRecord
```

record returns the directory entry for a table, or none when it is absent. Map indexing would hand back a zero TableRecord, which would silently look like a real table sitting at offset 0.

[[Return to contents]](#Contents)

## table_data
```v
fn (s &Sfnt) table_data(tag string) []u8
```

table_data returns the bytes of the named table, or an empty slice.

[[Return to contents]](#Contents)

## table_reader
```v
fn (s &Sfnt) table_reader(tag string) ?Reader
```

table_reader returns a Reader positioned at the start of the named table.

[[Return to contents]](#Contents)

## has_magic_at
```v
fn (s &Sfnt) has_magic_at(off int, magic u32) bool
```

has_magic_at reports whether the 4 bytes at off equal the big-endian value.

[[Return to contents]](#Contents)

## has_glyf_outlines
```v
fn (s &Sfnt) has_glyf_outlines() bool
```

has_glyf_outlines reports whether the font stores TrueType 'glyf' outlines. When false the font uses CFF ('OTTO') outlines, which the rasteriser handles but the outline-level APIs do not.

[[Return to contents]](#Contents)

## is_cff
```v
fn (s &Sfnt) is_cff() bool
```

is_cff reports whether the font uses CFF outlines.

[[Return to contents]](#Contents)

## SinglePos
```v
struct SinglePos {
pub mut:
	// ranges is the coverage of the glyphs this rule moves.
	ranges []CoverageRange
	// format is the value format, which says which of the four numbers each record holds. It is kept
	// because a record with an x of zero and no x at all means the font says nothing about the
	// horizontal, which is not the same as saying zero.
	format u16
	// values is indexed by the glyph's coverage index, so a record is found through the coverage
	// rather than by an offset the caller would have to know about.
	values []PairValue
	// base is format 2's single value, which every covered glyph takes unless an override names it.
	// It is an Option because format 1 has no such thing, and a rule that has a base of zero would
	// otherwise be indistinguishable from one that has none.
	base ?PairValue
	// overrides are format 2's exceptions, keyed by the glyph's *coverage index* rather than by glyph
	// id, which is the whole reason format 2 cannot be read as format 1.
	overrides []PosOverride
}
```

SinglePos is one positioning rule: for a covered glyph on its own, move it.

It is the smallest of the positioning tables and the one a context record most often names. A font says "this glyph sits further left when it follows that one" with a rule of this shape inside a context, and a rule of this shape is a placement rather than a kern: the glyph moves and the gap after it does not, which is the difference between the two that matters when a context record is applied.

[[Return to contents]](#Contents)

## offset_for
```v
fn (rule &SinglePos) offset_for(gid u16) ?Offset2
```

offset_for finds the adjustment for one glyph within a single rule.

[[Return to contents]](#Contents)

## value_for
```v
fn (rule &SinglePos) value_for(gid u16) ?PairValue
```

value_for finds the full value record for one glyph within a single rule: the placements and the advances together, with the format saying which fields the font wrote. offset_for answers the placement half for callers that position marks; a caller that also folds advances needs the record itself, because a record that says nothing about placement is still a kern when it carries an advance, and placement_of would report it as no rule at all.

[[Return to contents]](#Contents)

## SingleSubst
```v
struct SingleSubst {
pub mut:
	ranges []CoverageRange
	// delta is added to a covered glyph index, which is how the format 1 table stores a
	// substitution. subs is the explicit replacement list of format 2, indexed by coverage
	// index. Exactly one of the two is used.
	delta i32
	subs  []u16
}
```

SingleSubst is one single-substitution rule: the glyphs it covers and what each becomes.

[[Return to contents]](#Contents)

## Substitution
```v
struct Substitution {
pub mut:
	edits []Edit
}
```

Substitution is what a lookup did at one place in a run.

It is a list of edits rather than one replacement because a context rule may substitute several of its input glyphs, and because which of them it touched is not knowable until each record has been tried: a record naming a lookup that does not cover the glyph there is simply skipped.

[[Return to contents]](#Contents)

## span
```v
fn (s &Substitution) span() ?EditSpan
```

span is the range of the run the edits cover, and is what the caller steps over so the same rule is not immediately reapplied to what it just changed. It is none when there is nothing to step over, which happens when every record in a matched context found nothing to do.

[[Return to contents]](#Contents)

## TableRecord
```v
struct TableRecord {
pub:
	offset int
	length int
}
```

TableRecord locates one table inside an Sfnt.

[[Return to contents]](#Contents)

## VMetrics
```v
struct VMetrics {
pub mut:
	ascent   f64
	descent  f64
	line_gap f64
}
```

VMetrics is a face's vertical metrics, in design units.

[[Return to contents]](#Contents)

## VariableAxis
```v
struct VariableAxis {
pub mut:
	// tag is the four character axis tag: 'wght' for weight, 'wdth' for width, 'ital', 'slnt', 'opsz'.
	tag string
	// minimum, deflt and maximum are the axis's range in design units. A font's named instances are points
	// inside this range, and its variation store is indexed by how far along the range a point is.
	minimum f64
	deflt   f64
	maximum f64
}
```

VariableAxis is one axis of a variable font: its tag, its range, and its default.

[[Return to contents]](#Contents)

## VariableAxisSpec
```v
struct VariableAxisSpec {
pub:
	tag     string
	minimum f64
	deflt   f64
	maximum f64
	flags   u16
	name_id u16
}
```

VariableAxisSpec is one fvar axis: a raw four-byte tag (trailing spaces kept), the design-space minimum/default/maximum, the axis flags and the name ID for the axis name. The reader uses only the tag and the three ranges; the writer stores the flags and name ID verbatim so a font built here can match a corpus table byte for byte.

[[Return to contents]](#Contents)

## VsMapping
```v
struct VsMapping {
pub:
	base u32
	gid  u16
}
```

VsMapping is one base codepoint and the glyph a selector asks for instead of the base's own.

[[Return to contents]](#Contents)

## VsRange
```v
struct VsRange {
pub:
	start  u32
	length u32
}
```

VsRange is one span of codepoints in a format 14 default table, which says "these bases have an emoji presentation" without naming a glyph. The glyph is the base's own, from the ordinary subtable.

[[Return to contents]](#Contents)

## VsRecord
```v
struct VsRecord {
pub:
	selector  u32
	def_off   int
	nodef_off int
}
```

VsRecord is one variation selector's two offsets into a format 14 subtable's tables.

Both offsets are from the start of the subtable rather than from the record, which is the specification's own choice and the reason a format 14 length field is a uint32 while every other format's is a uint16.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 18 Dec 2026 13:32:09
