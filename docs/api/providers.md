# module providers


## Contents
- [coretext_font](#coretext_font)
- [directwrite_font](#directwrite_font)
- [discovery_order](#discovery_order)
- [is_power_of_two](#is_power_of_two)
- [pick_first](#pick_first)
- [system_font](#system_font)
- [system_font_covers_char](#system_font_covers_char)
- [system_font_covers_lang](#system_font_covers_lang)
- [system_fonts_sorted](#system_fonts_sorted)
- [variant_path](#variant_path)
- [VariantKind.from](#VariantKind.from)
- [VariantKind](#VariantKind)
- [DiscoveryInput](#DiscoveryInput)
- [SystemFont](#SystemFont)

## coretext_font
```v
fn coretext_font(family string) ?SystemFont
```

Everywhere else there is no CoreText. A caller asking here gets no font rather than a build break, and the reason is printed where the answer would have been.

[[Return to contents]](#Contents)

## directwrite_font
```v
fn directwrite_font(family string) ?SystemFont
```

directwrite_font resolves a family name through DirectWrite and answers the file backing the match, with the family the match actually named beside it. DirectWrite does not fall back at this level: a family that is not installed answers none, so a caller never draws in a font it never asked for. Anything unusable on the way there answers none with the reason printed.

[[Return to contents]](#Contents)

## discovery_order
```v
fn discovery_order(inp DiscoveryInput) []string
```

discovery_order flattens inputs to one ordered candidate list.

[[Return to contents]](#Contents)

## is_power_of_two
```v
fn is_power_of_two(n int) bool
```

is_power_of_two answers whether n is a valid atlas edge for callers that keep the old sfons power-of-two rule.

[[Return to contents]](#Contents)

## pick_first
```v
fn pick_first(cands []string, is_readable fn (string) bool) string
```

pick_first answers the first candidate the is_readable predicate accepts.

[[Return to contents]](#Contents)

## system_font
```v
fn system_font(family string) ?SystemFont
```

Everywhere else there is no provider yet. A caller asking here gets no font rather than a build break, and the test logs a skip saying so.

[[Return to contents]](#Contents)

## system_font_covers_char
```v
fn system_font_covers_char(family string, cp rune) bool
```

Off Linux there is no match whose charset could be asked: the coverage is reported as absent, with the reason printed.

[[Return to contents]](#Contents)

## system_font_covers_lang
```v
fn system_font_covers_lang(family string, lang string) bool
```

Off Linux there is no match whose language set could be asked: the coverage is reported as absent, with the reason printed.

[[Return to contents]](#Contents)

## system_fonts_sorted
```v
fn system_fonts_sorted(family string, limit int) ?[]SystemFont
```

Off Linux there is nothing to sort: no provider, so no ranked list, and the reason is printed where the answer would have been.

[[Return to contents]](#Contents)

## variant_path
```v
fn variant_path(font_path string, kind VariantKind) string
```

variant_path answers the filename for kind beside font_path without touching the filesystem. It mirrors the -Regular/-Bold/-Italic/Mono rules callers already rely on so vlib can delegate here.

[[Return to contents]](#Contents)

## VariantKind.from
```v
fn VariantKind.from[W](input W) !VariantKind
```

from returns the `VariantKind` value of an integer or of a field name, or an error if there is none.

[[Return to contents]](#Contents)

## VariantKind
```v
enum VariantKind {
	normal
	bold
	italic
	mono
}
```

variant_kind names the filename heuristic vlib/os.font.get_path_variant implements. Bold/italic/mono map a -Regular stem or well-known suffix; normal answers the input unchanged.

[[Return to contents]](#Contents)

## DiscoveryInput
```v
struct DiscoveryInput {
pub:
	env_font     string
	user_fonts   []string
	system_fonts []string
	bundled      []string
}
```

DiscoveryInput names every source a caller may consult, in priority order. Empty entries are skipped; the first readable entry wins. The caller decides readability (os.is_file / is_readable); this function only orders.

[[Return to contents]](#Contents)

## SystemFont
```v
struct SystemFont {
pub:
	path   string
	family string
}
```

SystemFont is what the provider found: the file to load, and the family the match actually named. The two are reported together because fontconfig falls back rather than failing: asking for a family that is not installed answers the closest installed one, and a caller that does not compare the two draws in a font it never asked for.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:42
