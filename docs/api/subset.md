# module subset


## Contents
- [cid_is_font](#cid_is_font)
- [kept_glyph_ids](#kept_glyph_ids)
- [merge_cid_fonts](#merge_cid_fonts)
- [merge_fonts](#merge_fonts)
- [parse_cid_cff](#parse_cid_cff)
- [spans_of](#spans_of)
- [subset_cff2_font](#subset_cff2_font)
- [subset_cff2_with_keep](#subset_cff2_with_keep)
- [subset_cff_font](#subset_cff_font)
- [subset_cff_with_keep](#subset_cff_with_keep)
- [subset_cid_font](#subset_cid_font)
- [subset_cid_with_keep](#subset_cid_with_keep)
- [subset_font](#subset_font)
- [subset_font_with_keep](#subset_font_with_keep)
- [CidCff](#CidCff)
  - [charstring_raw](#charstring_raw)
- [CidSubset](#CidSubset)
- [Closure](#Closure)
- [Span](#Span)
- [Subset](#Subset)

## cid_is_font
```v
fn cid_is_font(f &shape.Font) bool
```

cid_is_font reports whether an sfnt's CFF table is CID-keyed, for callers that need to route between the name-keyed and CID paths.

[[Return to contents]](#Contents)

## kept_glyph_ids
```v
fn kept_glyph_ids(flags []bool) []u16
```

kept_glyph_ids lists the ids the closure left true. It exists so the verification can compare every glyph the tool decided to keep, rather than only the ones the shaped run happened to name.

[[Return to contents]](#Contents)

## merge_cid_fonts
```v
fn merge_cid_fonts(a []u8, b []u8) ![]u8
```

merge_cid_fonts is the merge_fonts directory union with an explicit CID contract: each input's CFF table must parse as CID-keyed, and the two sfnt versions must agree. Tables unique to an input are carried as-is; a shared tag must carry identical bytes, with head's derived adjustment excluded by parse_merge_input. The output is assembled by font.Builder.

It deliberately does not renumber CIDs or rewrite any table body: two CID subsets with different CharStrings hold different CFF bytes, so they are a conflict and are refused, not guessed between.

[[Return to contents]](#Contents)

## merge_fonts
```v
fn merge_fonts(a []u8, b []u8) ![]u8
```

merge_fonts returns one new sfnt built from the union of the two inputs' tables. Tables unique to an input are copied as-is; a tag shared by both inputs must carry the same bytes (head's derived adjustment excluded).

The inputs are plain sfnt byte slices. TTC and WOFF containers are refused with the reason rather than silently taking their first member.

[[Return to contents]](#Contents)

## parse_cid_cff
```v
fn parse_cid_cff(table []u8, num_glyphs int) !CidCff
```

parse_cid_cff reads one CID-keyed CFF1 table, or refuses with the reason. num_glyphs comes from maxp through shape.Font: FDSelect and the charset are both GID-indexed, so their lengths cannot be checked without it.

[[Return to contents]](#Contents)

## spans_of
```v
fn spans_of(f &shape.Font) map[string]Span
```

spans_of maps every tag to where its bytes sit, taken from the engine's own table directory. Using it rather than parsing the directory a second time is what stops this tool and the library disagreeing about where a table starts.

[[Return to contents]](#Contents)

## subset_cff2_font
```v
fn subset_cff2_font(f &shape.Font, seed []u16) !Subset
```

subset_cff2_font keeps the seed glyphs and everything they need, and rebuilds the font around them for a CFF2-outlined face.

.notdef is always kept, for the same reason subset_font keeps it: a character the font does not cover draws as it.

The closure is GSUB plus MATH plus COLR layers until neither changes anything, the same fixpoint subset_font and subset_cff_font run. There is no glyf pass here because a CFF2 face has no glyf table: composites are Type 2 charstrings, and their sharing runs through subrs the rebuild carries.

[[Return to contents]](#Contents)

## subset_cff2_with_keep
```v
fn subset_cff2_with_keep(f &shape.Font, keep []bool) !Subset
```

subset_cff2_with_keep rebuilds the font around an explicit keep mask.

This is the break-fix half of the API: subset_cff2_font computes the closure, and this rebuilds whatever mask it is handed — including one with a closure entry dropped — so the test can prove a dropped entry fails the outline comparison rather than silently drawing. .notdef is not forced here; the caller owns the mask outright.

[[Return to contents]](#Contents)

## subset_cff_font
```v
fn subset_cff_font(f &shape.Font, seed []u16) !Subset
```

subset_cff_font keeps the seed glyphs and everything they need, and rebuilds the font around them for a CFF-outlined face.

.notdef is always kept, for the same reason subset_font keeps it: a character the font does not cover draws as it.

The closure is GSUB plus MATH plus COLR layers until neither changes anything, the same fixpoint subset_font runs. There is no glyf pass here because a CFF face has no glyf table: composites are Type 2 charstrings, not component records, and their sharing runs through subrs the rebuild carries.

[[Return to contents]](#Contents)

## subset_cff_with_keep
```v
fn subset_cff_with_keep(f &shape.Font, keep []bool) !Subset
```

subset_cff_with_keep rebuilds the font around an explicit keep mask.

This is the break-fix half of the API: subset_cff_font computes the closure, and this rebuilds whatever mask it is handed — including one with a closure entry dropped — so the test can prove a dropped entry fails the outline comparison rather than silently drawing. .notdef is not forced here; the caller owns the mask outright.

[[Return to contents]](#Contents)

## subset_cid_font
```v
fn subset_cid_font(f &shape.Font, keep_cids []u16) !CidSubset
```

subset_cid_font keeps the named CIDs and rebuilds the font around them. CID 0 (.notdef) is always kept, for the same reason the other subsetters keep GID 0. CIDs outside the font are ignored rather than failing: a caller asking for CID 9999 of a 100-CID font is asking for no glyph, not corrupting one.

[[Return to contents]](#Contents)

## subset_cid_with_keep
```v
fn subset_cid_with_keep(f &shape.Font, keep []bool) !CidSubset
```

subset_cid_with_keep rebuilds around an explicit CID mask. The break-fix half of the API: dropping a kept CID here must change what fontTools decompiles from the rebuilt file, which is what proves the mask is load-bearing.

[[Return to contents]](#Contents)

## subset_font
```v
fn subset_font(f &shape.Font, seed []u16) !Subset
```

subset_font keeps the seed glyphs and everything they need, and rebuilds the font around them.

.notdef is always kept: a character the font does not cover is drawn as it, and a font that cannot draw its own missing-character box is not a smaller font.

The two closures are not a sequence, and running them one after the other is the bug this replaces. A substitution rule names glyphs that may themselves be composites, and a composite names glyphs a substitution rule may reach, so neither pass can be run once and trusted.

Measured: running glyf and then GSUB, in that order, kept **0** glyphs from composite outlines on Segoe UI, because every composite in that run arrived through a substitution and the pass that would have closed over it had already finished. The `i` in "difficulty" came out without its dot: gid 3388 is `glyph03315` plus `dotaccent`, and dotaccent was dropped.

So both run until neither changes anything, which is also the only ordering that cannot be wrong by accident. The counters count each pass, so a font whose passes interleave reports it.

[[Return to contents]](#Contents)

## subset_font_with_keep
```v
fn subset_font_with_keep(f &shape.Font, keep []bool) !Subset
```

subset_font_with_keep rebuilds the font around an explicit keep mask.

This is the break-fix half of the color closure, mirroring subset_cff_with_keep: subset_font computes the closure, and this rebuilds whatever mask it is handed, including one with a COLR layer's outline dropped. A raster comparison then has to fail, which is what proves the layer closure is load-bearing rather than a counter that happens to be printed. .notdef is not forced here; the caller owns the mask outright.

[[Return to contents]](#Contents)

## CidCff
```v
struct CidCff {
pub:
	table            []u8
	header_size      int
	name_at          int
	name_end         int
	top_at           int
	top_end          int
	str_at           int
	str_end          int
	global_at        int
	global_end       int
	charstrings_at   int
	charset_at       int
	fd_array_at      int
	fd_select_at     int
	fd_select_format int
	fd_count         int
	cid_count        int
	registry_sid     int
	ordering_sid     int
	supplement       int
	// cid_by_gid is the charset: one CID per glyph id, GID 0 implicit CID 0.
	cid_by_gid []int
	// fd_by_gid is FDSelect: one FD index per glyph id.
	fd_by_gid []int
	// Each FD's Private DICT offset and length, in FDArray order.
	fd_private_off []int
	fd_private_len []int
}
```

CidCff is one parsed CID-keyed CFF1 table. Every offset is CFF-relative and bounds-checked during the parse, so the rebuild can trust it.

[[Return to contents]](#Contents)

## charstring_raw
```v
fn (c &CidCff) charstring_raw(cid int) ![]u8
```

cid_charstring_raw answers one CID's Type 2 bytes. The INDEX is CID-ordered, which is the whole difference from font.Cff.charstring_raw.

[[Return to contents]](#Contents)

## CidSubset
```v
struct CidSubset {
pub:
	bytes            []u8
	sizes            map[string]int
	cid_keep         []bool
	cid_map          []int
	glyph_keep       []bool
	cid_count        int
	fd_count         int
	fd_select_format int
}
```

CidSubset is what the CID rebuild produced. cid_keep is indexed by CID, cid_map mirrors the preserved CID number (-1 when dropped), and glyph_keep is the same decision expressed per GID for callers that think in glyphs.

[[Return to contents]](#Contents)

## Closure
```v
struct Closure {
pub mut:
	from_composites int
	from_ligatures  int
	from_math       int
	from_color      int
}
```

Closure counts what the seed did not already contain.

[[Return to contents]](#Contents)

## Span
```v
struct Span {
pub:
	offset int
	length int
}
```

Span is where one table sits in the file.

[[Return to contents]](#Contents)

## Subset
```v
struct Subset {
pub:
	bytes   []u8
	sizes   map[string]int
	keep    []bool
	closure Closure
}
```

Subset is what was built: the bytes, how long each table came out, which glyphs were kept, and what the closure added beyond the seed — so the report can say which table the saving came from and the verification can compare every glyph the subset kept, not only the ones the shaped run named.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:42
