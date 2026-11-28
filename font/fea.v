module font

// Feature compiler core: a small FEA subset compiled to GSUB (and GPOS
// scaffolding). This is the writer-side counterpart of the GSUB/GPOS readers
// in gsub.v and gpos.v, and it shares their byte discipline: every offset is
// from the table that owns the field, every list carries an explicit count,
// and no table is written that the readers would refuse.
//
// What is accepted here is deliberately narrow: `languagesystem <script4>
// <lang4>;`, glyph-class declarations (`@Name = [ A B ... ];`), `feature
// <tag4> { ... } <tag4>;` and `lookup <name> { ... } <name>;`, with `#` to end
// of line. Since 14.3b a `sub <glyph-or-class> by <glyph-or-class>;` rule in a
// feature or named lookup block is emitted as GSUB type 1 SingleSubst: format
// 1 when every rule in that lookup has the same glyph delta, format 2 with an
// explicit substitute list when the deltas differ. Since 14.3c a `sub A B [..]
// by C;` rule with two or more single-glyph operands on the left and one glyph
// on the right is emitted as GSUB type 4 LigatureSubst format 1: coverage holds
// the first glyphs in ascending order, one LigatureSet sits at each coverage
// index, and each set writes its rules longest-first. A `lookup <name>;` line
// in a feature block names a declared lookup for that feature. Anything else —
// `pos`, a `from` form, a contextual rule, a class operand in a ligature, or
// more than one glyph on a ligature's right — is refused rather than dropped,
// so a caller cannot mistake a scaffolding-only font for one that carries
// rules. A lookup holds one rule type: mixing single and ligature rules in it
// is refused instead of inventing a second subtable of a different type. A
// `sub` and a `pos` rule in one source are refused as mixed kinds before that,
// because the two tables need different lookup types.
//
// The scaffold every table gets is the smallest one the readers accept. An
// empty LookupList is refused by both new_gsub and new_gpos (a font with no
// lookups has nothing to apply), so this slice gives every declared lookup
// one subtable, and invents one lookup when the source declares none. A
// lookup with no `sub` rules keeps the legal no-op subtable: GSUB type 1
// SingleSubst format 1 and GPOS type 1 SinglePos format 1, each covering glyph
// 0 with a zero delta / zero value. parse_single_subst rejects a zero-glyph
// coverage (it returns none for an empty range list), which is why the
// coverage holds one glyph rather than none; a covered glyph mapped to itself
// is the engine's "no change" answer in both `Gsub.apply` and `Gsub.apply_at`,
// and a zero ValueRecord is the GPOS equivalent.
//
// Both tables are emitted for every compilable source. The GPOS half stays
// this no-op scaffolding in 14.3c: `sub` rules go only into GSUB, and `pos`
// emission belongs to a later slice. With no rules in the source there is
// nothing that says which table a block belongs to, so duplicating the
// scaffolding is more honest than guessing from a feature tag.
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
// 'pos', 'lookup' or 'other'; 'other' covers the rest of the FEA grammar this
// slice does not compile. The kinds are kept so a mixed source can be refused
// for that reason first, which is the more useful diagnostic. scope/scope_index
// say which declaration the rule came from: a feature's `sub` rules get their
// own lookup, while a named lookup's rules go into that lookup.
struct FeaStatement {
	kind   string
	tokens []string
mut:
	scope       string
	scope_index int
}

// FeaRulePair is one glyph-to-glyph mapping a `sub` rule asks for. Coverage
// indices are assigned after sorting by source gid, because OpenType coverage
// format 1 requires its glyph array in ascending order.
struct FeaRulePair {
	from u16
	to   u16
}

// FeaLigRule is one multi-glyph `sub ... by ...;` rule before it is grouped
// into a set. first is the glyph at coverage position zero; components are the
// glyphs that follow it, in the order the source wrote them. The engine's
// LigatureRule stores only the latter because its set already knows the first.
struct FeaLigRule {
	first      u16
	glyph      u16
	components []u16
}

// FeaLigSet is one coverage-indexed LigatureSet: every rule starting with the
// same glyph, longest first.
struct FeaLigSet {
	first u16
	rules []FeaLigRule
}

// FeaSubtable is the one subtable each lookup carries in this slice. For a
// SingleSubst, format 1 stores a signed delta over a coverage and format 2
// stores one explicit substitute per covered glyph, indexed by coverage index.
// lookup_type 0 means SingleSubst (1); gsub_lookup_ligature means the ligature
// writer below, which uses format 1 of GSUB type 4 and fills ligatures instead
// of gids/subs. The two shapes are mutually exclusive within one lookup.
struct FeaSubtable {
	format      int
	delta       i16
	gids        []u16
	subs        []u16
	ligatures   []FeaLigSet
	lookup_type u16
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
	idx := p.features.len
	p.expect('{')!
	mut body := []FeaStatement{}
	for p.peek() != '' && p.peek() != '}' {
		mut s := p.parse_statement()!
		s.scope = 'feature'
		s.scope_index = idx
		body << s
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
	idx := p.lookups.len
	p.expect('{')!
	mut body := []FeaStatement{}
	for p.peek() != '' && p.peek() != '}' {
		mut s := p.parse_statement()!
		s.scope = 'lookup'
		s.scope_index = idx
		body << s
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
	} else if toks[0] == 'lookup' && toks.len == 2 {
		kind = 'lookup'
	}
	if kind == 'sub' || kind == 'pos' {
		for tok in toks[1..] {
			if tok == '[' || tok == ']' || fea_is_number(tok) || fea_is_rule_word(tok) {
				continue
			}
			if tok.starts_with('@') {
				if tok !in p.classes {
					return error('fea: unknown class ${tok} in rule')
				}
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

// FeaOperand is one side of a `sub` rule. A bracketed list or a @class is a
// class, a lone glyph name is not; next is the token index just past it.
struct FeaOperand {
	is_class bool
	gids     []u16
	next     int
}

fn fea_operand(p &FeaParser, toks []string, at int) !FeaOperand {
	if at >= toks.len {
		return error('fea: missing operand in sub rule')
	}
	tok := toks[at]
	if tok == '[' {
		mut gids := []u16{}
		mut i := at + 1
		for i < toks.len && toks[i] != ']' {
			name := toks[i]
			if name.starts_with('@') {
				if name !in p.classes {
					return error('fea: unknown class ${name} in sub rule')
				}
				for gid in p.classes[name] {
					gids << gid
				}
			} else {
				if name !in p.glyphs {
					return error('fea: unknown glyph name "${name}" in sub rule')
				}
				gids << p.glyphs[name]
			}
			i++
		}
		if i >= toks.len {
			return error('fea: unterminated glyph class in sub rule')
		}
		return FeaOperand{
			is_class: true
			gids:     gids
			next:     i + 1
		}
	}
	if tok.starts_with('@') {
		if tok !in p.classes {
			return error('fea: unknown class ${tok} in sub rule')
		}
		return FeaOperand{
			is_class: true
			gids:     p.classes[tok]
			next:     at + 1
		}
	}
	if tok !in p.glyphs {
		return error('fea: unknown glyph name "${tok}" in sub rule')
	}
	mut gids := []u16{}
	gids << p.glyphs[tok]
	return FeaOperand{
		gids: gids
		next: at + 1
	}
}

// fea_sub_pairs flattens one `sub ... by ...;` rule into glyph pairs. A
// single glyph on the right maps every source glyph to it (which an f2
// subtable can express); a class on the right must match the source length,
// and a class on the right of a single source is not a single substitution.
fn fea_sub_pairs(p &FeaParser, toks []string) ![]FeaRulePair {
	// `by` is the separator, not a fixed token index: on the left it follows
	// either one glyph name or a whole bracketed class.
	mut by := -1
	for i, tok in toks {
		if tok == 'by' {
			by = i
			break
		}
	}
	if by < 2 || by + 1 >= toks.len {
		return error('fea: unsupported sub rule form')
	}
	lhs := fea_operand(p, toks, 1)!
	rhs := fea_operand(p, toks, by + 1)!
	if lhs.next != by || rhs.next != toks.len {
		return error('fea: unsupported sub rule form')
	}
	if !lhs.is_class && rhs.is_class {
		return error('fea: class vs single mismatch in sub rule')
	}
	if lhs.is_class && rhs.is_class && lhs.gids.len != rhs.gids.len {
		return error('fea: unequal list lengths in sub rule')
	}
	mut out := []FeaRulePair{}
	if !rhs.is_class {
		for from in lhs.gids {
			out << FeaRulePair{
				from: from
				to:   rhs.gids[0]
			}
		}
		return out
	}
	for i, from in lhs.gids {
		out << FeaRulePair{
			from: from
			to:   rhs.gids[i]
		}
	}
	return out
}

// fea_sub_ligature flattens a multi-glyph `sub A B [..] by C;` rule. It returns
// an empty rule when the left side has only one operand, which leaves that rule
// to the SingleSubst path (including the accepted `[A B] by C` list form). Once there
// are two or more operands both sides have to be single glyphs: a class cannot
// name one position of a ligature pattern, and a class on the right would be
// several different ligatures from the same source run, which this compiler
// cannot write as one lookup type 4 subtable. A trailing `lookup` or context
// word likewise leaves tokens past the right operand and is refused.
fn fea_sub_ligature(p &FeaParser, toks []string) !FeaLigRule {
	mut by := -1
	for i, tok in toks {
		if tok == 'by' {
			by = i
			break
		}
	}
	if by < 2 || by + 1 >= toks.len {
		return error('fea: unsupported sub rule form')
	}
	mut operands := []FeaOperand{}
	mut at := 1
	for at < by {
		op := fea_operand(p, toks, at)!
		operands << op
		at = op.next
	}
	if operands.len < 2 {
		return FeaLigRule{}
	}
	for op in operands {
		if op.is_class {
			return error('fea: class operand in ligature rule')
		}
	}
	rhs := fea_operand(p, toks, by + 1)!
	if rhs.is_class || rhs.next != toks.len {
		return error('fea: single glyph RHS required in ligature rule')
	}
	mut components := []u16{}
	for i, op in operands {
		if i == 0 {
			continue
		}
		components << op.gids[0]
	}
	return FeaLigRule{
		first:      operands[0].gids[0]
		glyph:      rhs.gids[0]
		components: components
	}
}

// fea_make_ligature_subtable groups rules by their first glyph and orders both
// levels the way the reader expects: firsts ascending so coverage index i owns
// set i, and rules longest-first so the engine's first match is the longest.
// Same-length rules get a stable tie-break on the target and then the
// components, so restating the source in a different order cannot move bytes.
fn fea_make_ligature_subtable(rules []FeaLigRule, glyph_count int) !FeaSubtable {
	mut by_first := map[u16][]FeaLigRule{}
	for rule in rules {
		if int(rule.first) >= glyph_count || int(rule.glyph) >= glyph_count {
			return error('fea: ligature glyph is outside the glyph order')
		}
		for component in rule.components {
			if int(component) >= glyph_count {
				return error('fea: ligature component is outside the glyph order')
			}
		}
		mut existing := by_first[rule.first]
		existing << rule
		by_first[rule.first] = existing
	}
	mut firsts := []u16{}
	for first in by_first.keys() {
		firsts << first
	}
	firsts.sort()
	mut sets := []FeaLigSet{}
	for first in firsts {
		mut group := by_first[first].clone()
		group.sort_with_compare(fn (a &FeaLigRule, b &FeaLigRule) int {
			if a.components.len != b.components.len {
				return b.components.len - a.components.len
			}
			if a.glyph != b.glyph {
				return int(a.glyph) - int(b.glyph)
			}
			for i, component in a.components {
				if i >= b.components.len {
					break
				}
				if component != b.components[i] {
					return int(component) - int(b.components[i])
				}
			}
			return 0
		})
		sets << FeaLigSet{
			first: first
			rules: group
		}
	}
	return FeaSubtable{
		ligatures:   sets
		lookup_type: gsub_lookup_ligature
	}
}

// fea_noop_subtable is the 14.3a subtable: SingleSubst f1 with a one-glyph
// coverage of .notdef and a zero delta, which leaves every glyph alone.
fn fea_noop_subtable() FeaSubtable {
	mut gids := []u16{}
	gids << u16(0)
	return FeaSubtable{
		format: 1
		gids:   gids
	}
}

// fea_make_subtable folds a lookup's pairs into one subtable. Equal deltas
// become f1 with a sorted coverage; differing deltas become f2, whose
// substitute list is indexed by the same coverage order. The no-op case keeps
// gid 0 covered because parse_single_subst refuses an empty coverage.
fn fea_make_subtable(pairs []FeaRulePair, glyph_count int) !FeaSubtable {
	if pairs.len == 0 {
		return fea_noop_subtable()
	}
	mut by_from := map[u16]u16{}
	for pair in pairs {
		if int(pair.to) >= glyph_count {
			return error('fea: substitution target is outside the glyph order')
		}
		if pair.from in by_from && by_from[pair.from] != pair.to {
			return error('fea: conflicting substitutions for the same glyph')
		}
		by_from[pair.from] = pair.to
	}
	mut gids := []u16{}
	for gid in by_from.keys() {
		gids << gid
	}
	gids.sort()
	delta := i32(by_from[gids[0]]) - i32(gids[0])
	mut uniform := true
	for gid in gids[1..] {
		if i32(by_from[gid]) - i32(gid) != delta {
			uniform = false
			break
		}
	}
	if uniform {
		// deltaGlyphID is signed 16-bit, so a uniform rule whose target is
		// too far from its source cannot be written as f1. Refuse it rather
		// than wrap the delta into a different glyph.
		if delta < -32768 || delta > 32767 {
			return error('fea: delta out of gid range in sub rule')
		}
		for gid in gids {
			to := i32(gid) + delta
			if to < 0 || to > 0xffff {
				return error('fea: delta out of gid range in sub rule')
			}
		}
		return FeaSubtable{
			format: 1
			delta:  i16(delta)
			gids:   gids
		}
	}
	mut subs := []u16{len: gids.len}
	for i, gid in gids {
		subs[i] = by_from[gid]
	}
	return FeaSubtable{
		format: 2
		gids:   gids
		subs:   subs
	}
}

// compile_fea parses a FEA subset and compiles it to a GSUB table plus a GPOS
// scaffold. glyph_order is the same kind of parameter a cmap writer takes:
// names are matched verbatim and their array index is the gid, so `A` at index
// 4 means glyph 4 everywhere in the emitted tables.
//
// Named lookups keep their declaration indices. A feature's own `sub` rules
// get one extra lookup appended after the named ones, in feature declaration
// order, and that feature names just the lookups it references (or its own
// rules' lookup). A feature with no rules keeps the 14.3a behavior of naming
// every lookup, which keeps an empty block useful as a scaffold.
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

	mut by_name := map[string]int{}
	for i, name in p.lookups {
		by_name[name] = i
	}
	mut lookup_pairs := map[int][]FeaRulePair{}
	mut feature_pairs := map[int][]FeaRulePair{}
	mut lookup_ligs := map[int][]FeaLigRule{}
	mut feature_ligs := map[int][]FeaLigRule{}
	mut lookup_kinds := map[int]string{}
	mut feature_kinds := map[int]string{}
	mut feature_refs := map[int][]u16{}
	for s in p.statements {
		if s.kind == 'sub' {
			// A lookup has one type. Recording the kind per declaration makes a
			// mix of single and ligature rules an error instead of silently
			// emitting only the last subtable's shape for both.
			lig := fea_sub_ligature(&p, s.tokens)!
			if lig.components.len > 0 {
				if s.scope == 'lookup' {
					idx := by_name[p.lookups[s.scope_index]]
					if idx in lookup_kinds && lookup_kinds[idx] != 'ligature' {
						return error('fea: mixed single and ligature rules in one lookup')
					}
					lookup_kinds[idx] = 'ligature'
					lookup_ligs[idx] << lig
				} else {
					idx := s.scope_index
					if idx in feature_kinds && feature_kinds[idx] != 'ligature' {
						return error('fea: mixed single and ligature rules in one lookup')
					}
					feature_kinds[idx] = 'ligature'
					feature_ligs[idx] << lig
				}
			} else {
				pairs := fea_sub_pairs(&p, s.tokens)!
				if s.scope == 'lookup' {
					idx := by_name[p.lookups[s.scope_index]]
					if idx in lookup_kinds && lookup_kinds[idx] != 'single' {
						return error('fea: mixed single and ligature rules in one lookup')
					}
					lookup_kinds[idx] = 'single'
					for pair in pairs {
						lookup_pairs[idx] << pair
					}
				} else {
					idx := s.scope_index
					if idx in feature_kinds && feature_kinds[idx] != 'single' {
						return error('fea: mixed single and ligature rules in one lookup')
					}
					feature_kinds[idx] = 'single'
					for pair in pairs {
						feature_pairs[idx] << pair
					}
				}
			}
		} else if s.kind == 'lookup' {
			if s.scope != 'feature' {
				return error('fea: rule kind not yet supported')
			}
			name := s.tokens[1]
			if name !in by_name {
				return error('fea: unknown lookup ${name}')
			}
			idx := u16(by_name[name])
			if idx !in feature_refs[s.scope_index] {
				feature_refs[s.scope_index] << idx
			}
		} else {
			return error('fea: rule kind not yet supported')
		}
	}

	mut tables := []FeaSubtable{}
	for i in 0 .. p.lookups.len {
		if lookup_ligs[i].len > 0 {
			tables << fea_make_ligature_subtable(lookup_ligs[i], glyph_order.len)!
		} else {
			tables << fea_make_subtable(lookup_pairs[i], glyph_order.len)!
		}
	}
	mut feature_lookup := map[int]int{}
	for j in 0 .. p.features.len {
		if feature_pairs[j].len > 0 || feature_ligs[j].len > 0 {
			feature_lookup[j] = tables.len
			if feature_ligs[j].len > 0 {
				tables << fea_make_ligature_subtable(feature_ligs[j], glyph_order.len)!
			} else {
				tables << fea_make_subtable(feature_pairs[j], glyph_order.len)!
			}
		}
	}
	if tables.len == 0 {
		tables << fea_noop_subtable()
	}
	mut gsub_feature_lookups := [][]u16{len: p.features.len}
	for j in 0 .. p.features.len {
		mut refs := feature_refs[j]
		if j in feature_lookup {
			refs << u16(feature_lookup[j])
		}
		if refs.len == 0 {
			for i in 0 .. tables.len {
				refs << u16(i)
			}
		}
		gsub_feature_lookups[j] = refs
	}

	// The GPOS half stays scaffolding: same lookup count and the same 14.3a
	// "every feature names every lookup" layout, with no-op subtables only.
	mut gpos_tables := []FeaSubtable{}
	for _ in tables {
		gpos_tables << fea_noop_subtable()
	}
	mut gpos_feature_lookups := [][]u16{len: p.features.len}
	for j in 0 .. p.features.len {
		mut refs := []u16{}
		for i in 0 .. gpos_tables.len {
			refs << u16(i)
		}
		gpos_feature_lookups[j] = refs
	}

	gsub := fea_build(p.lang_systems, p.features, tables, gsub_feature_lookups)
	gpos := fea_build(p.lang_systems, p.features, gpos_tables, gpos_feature_lookups)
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
// hold. Subtable sizes vary with coverage size and format, so each lookup's
// body is placed from a running total rather than a single fixed stride.
fn fea_build(langs []FeaLangSystem, features []string, tables []FeaSubtable, feature_lookups [][]u16) []u8 {
	nscripts := langs.len
	nfeatures := features.len
	nlookups := tables.len
	mut sub_ats := []int{len: nlookups}
	mut total_sub := 0
	for i, sub in tables {
		n := sub.gids.len
		sub_ats[i] = total_sub
		if sub.lookup_type == gsub_lookup_ligature {
			// f1 header (format/coverageOffset/setCount) + set offsets,
			// format-1 coverage of the first glyphs, then one set per glyph.
			total_sub += 10 + 4 * sub.ligatures.len
			for set in sub.ligatures {
				total_sub += 2 + 2 * set.rules.len // ligatureCount + set-relative offsets
				for rule in set.rules {
					// ligatureGlyph, componentCount and count-1 components.
					total_sub += 4 + 2 * rule.components.len
				}
			}
			continue
		}
		// f1 is a 6-byte header plus a format-1 coverage (4 + 2n bytes).
		// f2 is a 6-byte header, 2n substitute ids, then the same coverage.
		total_sub += if sub.format == 1 { 10 + 2 * n } else { 10 + 4 * n }
	}
	ll_at := 10
	sl_at := ll_at + 2 + 2 * nlookups
	fl_at := sl_at + 2 + 6 * nscripts
	lookup_base := fl_at + 2 + 6 * nfeatures
	sub_base := lookup_base + 8 * nlookups
	mut script_at := sub_base + total_sub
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
	mut max_refs := 1
	for refs in feature_lookups {
		if refs.len > max_refs {
			max_refs = refs.len
		}
	}
	feature_size := 4 + 2 * max_refs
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
	for i, sub in tables {
		lookup_at := lookup_base + 8 * i
		build_w16(mut out, ll_at + 2 + 2 * i, u16(lookup_at - ll_at))
		// lookupType 1 is SingleSubst (or SinglePos on the GPOS half); a
		// ligature rule writes type 4 instead. A zero in the subtable means
		// the 14.3a/14.3b single shape, so the scaffold stays type 1.
		build_w16(mut out, lookup_at, if sub.lookup_type == 0 { u16(1) } else { sub.lookup_type })
		build_w16(mut out, lookup_at + 2, 0) // lookupFlag
		build_w16(mut out, lookup_at + 4, 1) // subTableCount
		build_w16(mut out, lookup_at + 6, 8) // subtable offset from the lookup
		at := sub_base + sub_ats[i]
		if sub.lookup_type == gsub_lookup_ligature {
			nsets := sub.ligatures.len
			cov_at := at + 6 + 2 * nsets
			sets_at := cov_at + 4 + 2 * nsets
			build_w16(mut out, at, 1) // LigatureSubst format 1
			build_w16(mut out, at + 2, u16(cov_at - at))
			build_w16(mut out, at + 4, u16(nsets))
			// A set offset is from the subtable; a ligature offset is from
			// its set. Mixing the two bases is the classic misread here.
			mut set_cursor := sets_at
			for si, set in sub.ligatures {
				build_w16(mut out, at + 6 + 2 * si, u16(set_cursor - at))
				build_w16(mut out, set_cursor, u16(set.rules.len))
				mut lig_cursor := set_cursor + 2 + 2 * set.rules.len
				for li, rule in set.rules {
					build_w16(mut out, set_cursor + 2 + 2 * li, u16(lig_cursor - set_cursor))
					build_w16(mut out, lig_cursor, rule.glyph)
					build_w16(mut out, lig_cursor + 2, u16(rule.components.len + 1))
					for k, component in rule.components {
						build_w16(mut out, lig_cursor + 4 + 2 * k, component)
					}
					lig_cursor += 4 + 2 * rule.components.len
				}
				set_cursor = lig_cursor
			}
			// Coverage is format 1 and its i-th glyph owns set i.
			build_w16(mut out, cov_at, 1)
			build_w16(mut out, cov_at + 2, u16(nsets))
			for si, set in sub.ligatures {
				build_w16(mut out, cov_at + 4 + 2 * si, set.first)
			}
			continue
		}
		n := sub.gids.len
		cov_at := if sub.format == 1 { at + 6 } else { at + 6 + 2 * n }
		build_w16(mut out, at, u16(sub.format))
		build_w16(mut out, at + 2, u16(cov_at - at))
		if sub.format == 1 {
			// The third field is deltaGlyphID in GSUB and valueFormat in GPOS.
			build_w16(mut out, at + 4, u16(u32(i32(sub.delta)) & 0xffff))
		} else {
			build_w16(mut out, at + 4, u16(n))
			for k, to in sub.subs {
				build_w16(mut out, at + 6 + 2 * k, to)
			}
		}
		build_w16(mut out, cov_at, 1) // coverage format 1
		build_w16(mut out, cov_at + 2, u16(n))
		for k, gid in sub.gids {
			build_w16(mut out, cov_at + 4 + 2 * k, gid)
		}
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
		refs := feature_lookups[j]
		build_w16(mut out, at + 2, u16(refs.len))
		for k, li in refs {
			build_w16(mut out, at + 4 + 2 * k, li)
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
