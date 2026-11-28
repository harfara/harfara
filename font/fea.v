module font

// Feature compiler core: a small FEA subset to GSUB/GPOS scaffolding
// (slice 14.3a). This is the writer-side counterpart of the GSUB/GPOS readers
// in gsub.v and gpos.v, and it shares their byte discipline: every offset is
// from the table that owns the field, every list carries an explicit count,
// and no table is written that the readers would refuse.
//
// What is accepted here is deliberately narrow: `languagesystem <script4>
// <lang4>;`, glyph-class declarations (`@Name = [ A B ... ];`), `feature
// <tag4> { ... } <tag4>;` and `lookup <name> { ... } <name>;`, with `#` to end
// of line. A rule inside a block is parsed and classified but not emitted;
// it is refused with "rule kind not yet supported" rather than dropped, so a
// caller cannot mistake a scaffolding-only font for one that carries rules.
// A `sub` and a `pos` rule in one source are refused as mixed kinds before
// that, because the two tables need different lookup types.
//
// The scaffold every table gets is the smallest one the readers accept. An
// empty LookupList is refused by both new_gsub and new_gpos (a font with no
// lookups has nothing to apply), so this slice gives every declared lookup
// one subtable, and invents one lookup when the source declares none. The
// subtable is a legal no-op: GSUB type 1 SingleSubst format 1 and GPOS type 1
// SinglePos format 1, each covering glyph 0 with a zero delta / zero value.
// parse_single_subst rejects a zero-glyph coverage (it returns none for an
// empty range list), which is why the coverage holds one glyph rather than
// none; a covered glyph mapped to itself is the engine's "no change" answer
// in both `Gsub.apply` and `Gsub.apply_at`, and a zero ValueRecord is the GPOS
// equivalent.
//
// Both tables are emitted for every compilable source. Until rules exist
// there is nothing in an empty block that says which table it belongs to, so
// duplicating the scaffolding is more honest than guessing from a feature
// tag: the caller picks whichever table its pipeline needs. Later slices
// narrow that by emitting rules into one table or the other.
//
// Script and language tags are normalized to the case the engine resolves:
// scripts lowercase (`DFLT` becomes `dflt`) and tagged languages uppercase.
// Without that, a `languagesystem DFLT dflt;` font parses but no
// `lookups_for_lang('DFLT', '', tag)` call can find its script, because the
// resolver lowercases the caller's name before comparing.

// FeaResult is the pair of table bodies a caller feeds to Builder.set under
// 'GSUB' and 'GPOS'. Either half may be absent in a later slice that has
// rules to choose a table; 14.3a fills both.
pub struct FeaResult {
pub:
	gsub ?[]u8
	gpos ?[]u8
}

// FeaToken is one lexical unit with its byte offset in the source, kept so a
// syntax error can name where it happened.
struct FeaToken {
	text string
	at   int
}

// FeaLangSystem is one `languagesystem` declaration. A `dflt` language is
// written as the script's default LangSys; any other tag becomes a tagged
// LangSys record beside it, which is where `lookups_for_lang` looks for a
// named language.
struct FeaLangSystem {
	script string
	lang   string
}

// FeaStatement is one rule inside a feature or lookup block. kind is 'sub',
// 'pos' or 'other'; 'other' covers lookup references and the rest of the FEA
// grammar this slice does not compile. All three are refused at compile time,
// but the kinds are kept so a mixed source can be refused for that reason
// first, which is the more useful diagnostic.
struct FeaStatement {
	kind   string
	tokens []string
}

// FeaParser walks a token stream and collects the declarations in source
// order. The order is load bearing: feature and lookup indices in the
// emitted tables are declaration indices.
struct FeaParser {
mut:
	tokens       []FeaToken
	pos          int
	glyphs       map[string]u16
	classes      map[string][]u16
	seen_lookup  map[string]bool
	lookups      []string
	features     []string
	lang_systems []FeaLangSystem
	statements   []FeaStatement
}

// fea_is_punct reports whether b is one of the five punctuation bytes the
// grammar uses. Anything else can be part of a name, which keeps glyph names
// such as `A.alt` and lookup names such as `liga_1` whole.
fn fea_is_punct(b u8) bool {
	return b == `{` || b == `}` || b == `;` || b == `[` || b == `]` || b == `=`
}

// fea_tokenize splits source into names, punctuation and comments. A `#`
// ends the line even when it follows a name without a space, and no string or
// escape syntax is needed for this subset.
fn fea_tokenize(text string) []FeaToken {
	mut out := []FeaToken{}
	mut i := 0
	for i < text.len {
		b := text[i]
		if b == ` ` || b == `\t` || b == `\r` || b == `\n` {
			i++
			continue
		}
		if b == `#` {
			for i < text.len && text[i] != `\n` {
				i++
			}
			continue
		}
		if fea_is_punct(b) {
			out << FeaToken{ text: text[i..i + 1], at: i }
			i++
			continue
		}
		start := i
		for i < text.len {
			c := text[i]
			if c == ` ` || c == `\t` || c == `\r` || c == `\n` || c == `#` || fea_is_punct(c) {
				break
			}
			i++
		}
		out << FeaToken{ text: text[start..i], at: start }
	}
	return out
}

// peek answers the next token's text, or '' at end of source.
fn (mut p FeaParser) peek() string {
	if p.pos < p.tokens.len {
		return p.tokens[p.pos].text
	}
	return ''
}

// next consumes one token. An empty text at end of source is handled by the
// caller, which is where the right "expected X" message can be produced.
fn (mut p FeaParser) next() FeaToken {
	if p.pos < p.tokens.len {
		t := p.tokens[p.pos]
		p.pos++
		return t
	}
	return FeaToken{ at: -1 }
}

// expect consumes one literal token or refuses the source.
fn (mut p FeaParser) expect(want string) !FeaToken {
	t := p.next()
	if t.text != want {
		where := if t.at >= 0 { ' at byte ${t.at}' } else { ' at end of source' }
		return error('fea: expected "${want}"${where}, found "${t.text}"')
	}
	return t
}

// expect_tag consumes a four-byte OpenType tag. Tags may contain a trailing
// space ('latn', 'DFLT'), so the check is on length and printable ASCII
// rather than on letters only.
fn (mut p FeaParser) expect_tag() !string {
	t := p.next()
	if t.text.len != 4 {
		return error('fea: tag "${t.text}" is ${t.text.len} bytes, want 4')
	}
	for i in 0 .. 4 {
		b := t.text[i]
		if b < 0x20 || b > 0x7e {
			return error('fea: tag "${t.text}" has a non-text byte')
		}
	}
	return t.text
}

// expect_lang_tag consumes a language-system tag. OpenType writes several of
// these as three letters plus a trailing space ('TRK '), which tokenizes as
// three bytes; a one- or two-byte token is not a tag and is refused.
fn (mut p FeaParser) expect_lang_tag() !string {
	t := p.next()
	if t.text.len < 3 || t.text.len > 4 {
		return error('fea: tag "${t.text}" is ${t.text.len} bytes, want 3 or 4')
	}
	for i in 0 .. t.text.len {
		b := t.text[i]
		if b < 0x20 || b > 0x7e {
			return error('fea: tag "${t.text}" has a non-text byte')
		}
	}
	return if t.text.len == 4 { t.text } else { '${t.text} ' }
}

// expect_name consumes a lookup name, which unlike a tag is variable length.
fn (mut p FeaParser) expect_name(kind string) !string {
	t := p.next()
	if t.text.len == 0 || t.text.starts_with('@') || fea_is_name_punct(t.text) {
		return error('fea: ${kind} name is missing or malformed')
	}
	return t.text
}

fn fea_is_name_punct(s string) bool {
	for i in 0 .. s.len {
		if fea_is_punct(s[i]) {
			return true
		}
	}
	return false
}

// parse walks the top level: language systems, classes, features and
// lookups. Any other token is malformed rather than skipped, so a truncated
// or misspelled declaration cannot quietly compile into an empty table.
fn (mut p FeaParser) parse() ! {
	for p.pos < p.tokens.len {
		tok := p.next()
		if tok.text == 'languagesystem' {
			p.parse_langsystem()!
		} else if tok.text == 'feature' {
			p.parse_feature()!
		} else if tok.text == 'lookup' {
			p.parse_lookup()!
		} else if tok.text.starts_with('@') {
			p.parse_class(tok.text)!
		} else {
			return error('fea: unexpected token "${tok.text}" at byte ${tok.at}')
		}
	}
	// A source with no languagesystem still needs a script for the readers to
	// resolve anything, and DFLT/dflt is the generic answer.
	if p.lang_systems.len == 0 {
		p.lang_systems << FeaLangSystem{ script: 'DFLT', lang: 'dflt' }
	}
}

fn (mut p FeaParser) parse_langsystem() ! {
	script := p.expect_lang_tag()!
	lang := p.expect_lang_tag()!
	p.expect(';')!
	p.lang_systems << FeaLangSystem{
		script: script
		lang:   lang
	}
}

// parse_class validates every glyph name against the caller's glyph order.
// A class that names a glyph the font does not have is an error even though
// 14.3a does not emit class-based rules: carrying it forward would let a
// later slice build a lookup against a gid that does not exist.
fn (mut p FeaParser) parse_class(cls string) ! {
	p.expect('=')!
	p.expect('[')!
	mut gids := []u16{}
	for p.peek() != '' && p.peek() != ']' {
		name := p.next()
		if name.text.starts_with('@') {
			if name.text !in p.classes {
				return error('fea: unknown class ${name.text} in ${cls}')
			}
			for gid in p.classes[name.text] {
				gids << gid
			}
			continue
		}
		if name.text !in p.glyphs {
			return error('fea: unknown glyph name "${name.text}" in class ${cls}')
		}
		gids << p.glyphs[name.text]
	}
	p.expect(']')!
	p.expect(';')!
	if cls in p.classes {
		return error('fea: duplicate class ${cls}')
	}
	p.classes[cls] = gids
}

fn (mut p FeaParser) parse_feature() ! {
	tag := p.expect_tag()!
	p.expect('{')!
	mut body := []FeaStatement{}
	for p.peek() != '' && p.peek() != '}' {
		body << p.parse_statement()!
	}
	p.expect('}')!
	end := p.expect_tag()!
	if end != tag {
		return error('fea: feature ${tag} closed by ${end}')
	}
	p.expect(';')!
	p.features << tag
	for s in body {
		p.statements << s
	}
}

fn (mut p FeaParser) parse_lookup() ! {
	name := p.expect_name('lookup')!
	if name in p.seen_lookup {
		return error('fea: duplicate lookup name ${name}')
	}
	p.seen_lookup[name] = true
	p.expect('{')!
	mut body := []FeaStatement{}
	for p.peek() != '' && p.peek() != '}' {
		body << p.parse_statement()!
	}
	p.expect('}')!
	end := p.expect_name('lookup')!
	if end != name {
		return error('fea: lookup ${name} closed by ${end}')
	}
	p.expect(';')!
	p.lookups << name
	for s in body {
		p.statements << s
	}
}

// parse_statement collects one `;`-terminated rule. Braces inside a rule
// would mean nested blocks, which this subset does not have, so they are
// malformed rather than consumed. Names in `sub`/`pos` rules are validated
// against the glyph order for the same reason class members are.
fn (mut p FeaParser) parse_statement() !FeaStatement {
	mut toks := []string{}
	for {
		t := p.next()
		if t.at < 0 {
			return error('fea: unterminated rule at end of source')
		}
		if t.text == ';' {
			break
		}
		if t.text == '{' || t.text == '}' {
			return error('fea: malformed rule: unexpected "${t.text}" at byte ${t.at}')
		}
		toks << t.text
	}
	if toks.len == 0 {
		return error('fea: empty rule at byte ${p.tokens[p.pos - 1].at}')
	}
	mut kind := 'other'
	if toks[0] == 'sub' {
		kind = 'sub'
	} else if toks[0] == 'pos' {
		kind = 'pos'
	}
	if kind != 'other' {
		for tok in toks[1..] {
			if tok.starts_with('@') || fea_is_number(tok) || fea_is_rule_word(tok) {
				continue
			}
			if tok !in p.glyphs {
				return error('fea: unknown glyph name "${tok}" in rule')
			}
		}
	}
	return FeaStatement{
		kind:   kind
		tokens: toks
	}
}

fn fea_is_number(s string) bool {
	if s.len == 0 {
		return false
	}
	mut i := 0
	if s[0] == `-` || s[0] == `+` {
		i++
	}
	if i >= s.len {
		return false
	}
	for i < s.len {
		if s[i] < `0` || s[i] > `9` {
			return false
		}
		i++
	}
	return true
}

fn fea_is_rule_word(s string) bool {
	return match s {
		'by', 'from', 'to', 'lookup', 'ignore', 'context', 'subtable', 'enumerate', 'NULL', "'" {
			true
		}
		else { false }
	}
}

// compile_fea parses a FEA subset and compiles its GSUB and GPOS scaffolds.
// glyph_order is the same kind of parameter a cmap writer takes: names are
// matched verbatim and their array index is the gid, so `A` at index 4 means
// glyph 4 everywhere in the emitted tables.
pub fn compile_fea(text string, glyph_order []string) !FeaResult {
	if glyph_order.len == 0 {
		return error('fea: glyph order is empty')
	}
	mut glyphs := map[string]u16{}
	for i, name in glyph_order {
		if name.len == 0 {
			return error('fea: glyph order has an empty name at ${i}')
		}
		if i > 0xffff {
			return error('fea: glyph order has more than 65535 entries')
		}
		if name in glyphs {
			return error('fea: duplicate glyph name "${name}" in glyph order')
		}
		glyphs[name] = u16(i)
	}
	mut p := FeaParser{
		tokens: fea_tokenize(text)
		glyphs: glyphs
	}
	p.parse()!
	mut sub_rules := false
	mut pos_rules := false
	for s in p.statements {
		if s.kind == 'sub' {
			sub_rules = true
		}
		if s.kind == 'pos' {
			pos_rules = true
		}
	}
	if sub_rules && pos_rules {
		return error('fea: mixed GSUB/GPOS rule kinds')
	}
	if p.statements.len > 0 {
		return error('fea: rule kind not yet supported')
	}
	mut nlookups := p.lookups.len
	if nlookups == 0 {
		nlookups = 1
	}
	gsub := fea_build(p.lang_systems, p.features, nlookups, true)
	gpos := fea_build(p.lang_systems, p.features, nlookups, false)
	return FeaResult{
		gsub: gsub
		gpos: gpos
	}
}

// fea_build lays one layout table out in a fixed order: header, LookupList,
// ScriptList, FeatureList, then the lookup/subtable bodies, then scripts and
// their LangSys records, then features. With one script and one feature this
// puts the three header offsets at 14/22/10, the same positions the scoping
// pass measured on a minimal single-lookup font. The order is fixed so the
// same source always emits the same bytes, which is what the byte pins below
// hold.
fn fea_build(langs []FeaLangSystem, features []string, nlookups int, is_gsub bool) []u8 {
	nscripts := langs.len
	nfeatures := features.len
	ll_at := 10
	sl_at := ll_at + 2 + 2 * nlookups
	fl_at := sl_at + 2 + 6 * nscripts
	lookup_base := fl_at + 2 + 6 * nfeatures
	sub_base := lookup_base + 8 * nlookups
	// A type-1 SingleSubst and a type-1 SinglePos with valueFormat 0 are both
	// a 6-byte header followed by a 6-byte format-1 coverage.
	sub_size := 12
	mut script_at := sub_base + sub_size * nlookups
	mut script_ats := []int{len: nscripts}
	mut default_ats := []int{len: nscripts}
	mut tagged_ats := []int{len: nscripts}
	mut tagged := []bool{len: nscripts}
	for i, lang in langs {
		is_tagged := ascii_lower(lang.lang) != 'dflt'
		tagged[i] = is_tagged
		extra := if is_tagged { 6 } else { 0 }
		default_count := if is_tagged { 0 } else { nfeatures }
		script_ats[i] = script_at
		default_ats[i] = script_at + 4 + extra
		// A LangSys is 6 bytes of header plus two bytes per feature index.
		tagged_ats[i] = default_ats[i] + 6 + 2 * default_count
		script_at = tagged_ats[i] + if is_tagged { 6 + 2 * nfeatures } else { 0 }
	}
	feature_base := script_at
	feature_size := 4 + 2 * nlookups
	mut feature_ats := []int{len: nfeatures}
	for j in 0 .. nfeatures {
		feature_ats[j] = feature_base + j * feature_size
	}
	mut out := []u8{len: feature_base + nfeatures * feature_size}

	build_w16(mut out, 0, 1) // majorVersion
	build_w16(mut out, 2, 0) // minorVersion
	build_w16(mut out, 4, u16(sl_at))
	build_w16(mut out, 6, u16(fl_at))
	build_w16(mut out, 8, u16(ll_at))

	build_w16(mut out, ll_at, u16(nlookups))
	for i in 0 .. nlookups {
		lookup_at := lookup_base + 8 * i
		build_w16(mut out, ll_at + 2 + 2 * i, u16(lookup_at - ll_at))
		build_w16(mut out, lookup_at, 1) // lookupType: SingleSubst / SinglePos
		build_w16(mut out, lookup_at + 2, 0) // lookupFlag
		build_w16(mut out, lookup_at + 4, 1) // subTableCount
		build_w16(mut out, lookup_at + 6, 8) // subtable offset from the lookup
		sub_at := sub_base + sub_size * i
		build_w16(mut out, sub_at, 1) // format 1
		build_w16(mut out, sub_at + 2, 6) // coverage offset from the subtable
		// The third field is deltaGlyphID in GSUB and valueFormat in GPOS.
		// Zero in either place leaves the glyph unchanged.
		build_w16(mut out, sub_at + 4, 0)
		cov_at := sub_at + 6
		build_w16(mut out, cov_at, 1) // coverage format 1
		build_w16(mut out, cov_at + 2, 1) // one glyph
		build_w16(mut out, cov_at + 4, 0) // gid 0, the no-op glyph
	}

	build_w16(mut out, sl_at, u16(nscripts))
	for i, lang in langs {
		rec := sl_at + 2 + 6 * i
		// The engine resolves script names lowercased and language names
		// uppercased, so the writer normalizes the declaration the same way.
		// In particular a `DFLT` declaration is stored as `dflt`, which is
		// what `lookups_for_lang('DFLT', ...)` asks for.
		fea_write_tag(mut out, rec, ascii_lower(lang.script))
		build_w16(mut out, rec + 4, u16(script_ats[i] - sl_at))
		at := script_ats[i]
		build_w16(mut out, at, u16(default_ats[i] - at))
		count := if tagged[i] { 1 } else { 0 }
		build_w16(mut out, at + 2, u16(count))
		if count == 1 {
			// ot_lang_tag trims the pad, so put it back before writing the
			// four-byte LangSysRecord tag.
			mut lang_tag := ot_lang_tag(lang.lang)
			if lang_tag.len == 3 {
				lang_tag = '${lang_tag} '
			}
			fea_write_tag(mut out, at + 4, lang_tag)
			build_w16(mut out, at + 8, u16(tagged_ats[i] - at))
		}
		default_at := default_ats[i]
		build_w16(mut out, default_at, 0) // lookupOrder
		build_w16(mut out, default_at + 2, u16(0xffff)) // requiredFeatureIndex
		default_count := if tagged[i] { 0 } else { nfeatures }
		build_w16(mut out, default_at + 4, u16(default_count))
		for j in 0 .. default_count {
			build_w16(mut out, default_at + 6 + 2 * j, u16(j))
		}
		if count == 1 {
			tat := tagged_ats[i]
			build_w16(mut out, tat, 0)
			build_w16(mut out, tat + 2, u16(0xffff))
			build_w16(mut out, tat + 4, u16(nfeatures))
			for j in 0 .. nfeatures {
				build_w16(mut out, tat + 6 + 2 * j, u16(j))
			}
		}
	}

	build_w16(mut out, fl_at, u16(nfeatures))
	for j, tag in features {
		rec := fl_at + 2 + 6 * j
		fea_write_tag(mut out, rec, tag)
		build_w16(mut out, rec + 4, u16(feature_ats[j] - fl_at))
		at := feature_ats[j]
		build_w16(mut out, at, 0) // featureParams
		build_w16(mut out, at + 2, u16(nlookups))
		for k in 0 .. nlookups {
			build_w16(mut out, at + 4 + 2 * k, u16(k))
		}
	}
	return out
}

// fea_write_tag copies a validated four-byte tag into its record. The source
// tokenizer and expect_tag have already checked the length and the printable
// range, so no substitution of non-text bytes is needed here.
fn fea_write_tag(mut out []u8, at int, tag string) {
	for i in 0 .. 4 {
		out[at + i] = tag[i]
	}
}
