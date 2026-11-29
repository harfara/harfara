module glyphs

// The text syntax a .glyphs file uses is an OpenStep-style property list:
// dictionaries, arrays, quoted/bare strings and numbers. This file owns that
// syntax only. It deliberately knows nothing about font data — the projection
// from a plist tree to glyphs.Font lives in font.v.
//
// The writer emits the same shape Glyphs.app and glyphsLib 6.x use: no
// indentation, one `key = value;` per line, `(` / `)` and `{` / `}` on their
// own lines, and a final newline at the document level. Keeping syntax here
// means the font writer cannot accidentally pick a different layout for two
// values of the same shape.

import math
import strconv
import strings

struct PlistEntry {
	key   string
	value PlistValue
}

struct PlistValue {
mut:
	kind    string // 'dict', 'array', 'string' or 'number'
	text    string
	num     f64
	items   []PlistValue
	entries []PlistEntry
}

fn plist_dict(entries []PlistEntry) PlistValue {
	return PlistValue{ kind: 'dict', entries: entries }
}

fn plist_array(items []PlistValue) PlistValue {
	return PlistValue{ kind: 'array', items: items }
}

fn plist_string(text string) PlistValue {
	return PlistValue{ kind: 'string', text: text }
}

fn plist_number(num f64) PlistValue {
	return PlistValue{ kind: 'number', num: num }
}

// get answers the named entry of a dictionary, or none. A non-dictionary
// answers none too: callers use the explicit key sets in font.v to decide
// whether that is a refusal.
fn (v &PlistValue) get(key string) ?PlistValue {
	if v.kind != 'dict' {
		return none
	}
	for entry in v.entries {
		if entry.key == key {
			return entry.value
		}
	}
	return none
}

fn (v &PlistValue) has(key string) bool {
	return v.get(key) != none
}

fn (v &PlistValue) keys() []string {
	mut out := []string{cap: v.entries.len}
	for entry in v.entries {
		out << entry.key
	}
	return out
}

// require answers a value or a named error. The `where` argument is the
// enclosing structure, so an error says which object missed the key.
fn (v &PlistValue) require(key string, where string) !PlistValue {
	return v.get(key) or { return error('glyphs: ${where} has no ${key}') }
}

fn (v &PlistValue) as_text() !string {
	if v.kind == 'string' {
		return v.text
	}
	return error('glyphs: expected a string, got ${v.kind}')
}

fn (v &PlistValue) text_at(key string, where string) !string {
	value := v.require(key, where)!
	return value.as_text() or { return error('glyphs: ${where}.${key}: ${err}') }
}

fn (v &PlistValue) number_at(key string, where string) !f64 {
	value := v.require(key, where)!
	if value.kind != 'number' {
		return error('glyphs: ${where}.${key} is not a number')
	}
	return value.num
}

fn (v &PlistValue) int_at(key string, where string) !int {
	num := v.number_at(key, where)!
	if num != math.floor(num) || num < -2147483648.0 || num > 2147483647.0 {
		return error('glyphs: ${where}.${key} is not an integer: ${num}')
	}
	return int(num)
}

// bool_at accepts the 1/0 encoding Glyphs writes and the true/false spelling
// hand-edited files sometimes use. Anything else is refused rather than read
// as "false".
fn (v &PlistValue) bool_at(key string, where string) !bool {
	value := v.get(key) or { return false }
	if value.kind == 'number' {
		if value.num == 1 {
			return true
		}
		if value.num == 0 {
			return false
		}
	}
	if value.kind == 'string' && (value.text == 'true' || value.text == 'false') {
		return value.text == 'true'
	}
	return error('glyphs: ${where}.${key} is not a boolean')
}

// ---- parsing -------------------------------------------------------------

struct PlistParser {
mut:
	src string
	pos int
}

fn (p &PlistParser) line_no() int {
	mut line := 1
	for i in 0 .. p.pos {
		if i < p.src.len && p.src[i] == 10 {
			line++
		}
	}
	return line
}

fn (mut p PlistParser) skip_space() {
	for p.pos < p.src.len {
		ch := p.src[p.pos]
		if ch == 32 || ch == 9 || ch == 10 || ch == 13 {
			p.pos++
			continue
		}
		if ch == 47 && p.pos + 1 < p.src.len {
			next := p.src[p.pos + 1]
			if next == 42 {
				end := p.src.index_after('*/', p.pos + 2) or {
					p.pos = p.src.len
					return
				}
				p.pos = end + 2
				continue
			}
			if next == 47 {
				for p.pos < p.src.len && p.src[p.pos] != 10 {
					p.pos++
				}
				continue
			}
		}
		return
	}
}

fn (mut p PlistParser) parse_document() !PlistValue {
	root := p.parse_value() or { return error('glyphs: ${err}') }
	p.skip_space()
	if p.pos != p.src.len {
		return error('glyphs: line ${p.line_no()}: trailing text after the font dictionary')
	}
	if root.kind != 'dict' {
		return error('glyphs: the font root is not a dictionary')
	}
	return root
}

fn plist_number_token(token string) bool {
	mut digit := false
	for i, ch in token.bytes() {
		if ch >= 48 && ch <= 57 {
			digit = true
		} else if ch == 43 || ch == 45 {
			if i != 0 && token[i - 1] != 101 && token[i - 1] != 69 {
				return false
			}
		} else if ch == 46 || ch == 101 || ch == 69 {
			// decimal point and exponent marker
		} else {
			return false
		}
	}
	return digit
}

fn (mut p PlistParser) parse_value() !PlistValue {
	p.skip_space()
	if p.pos >= p.src.len {
		return error('glyphs: line ${p.line_no()}: unexpected end of file')
	}
	ch := p.src[p.pos]
	if ch == 123 {
		return p.parse_dict()
	}
	if ch == 40 {
		return p.parse_array()
	}
	if ch == 34 {
		return p.parse_quoted()
	}
	if ch == 60 {
		return error('glyphs: line ${p.line_no()}: data values (<hex>) are not supported')
	}
	start := p.pos
	for p.pos < p.src.len {
		c := p.src[p.pos]
		if c == 32 || c == 9 || c == 10 || c == 13 || c == 44 || c == 59 || c == 40 || c == 41 || c == 123 || c == 125 {
			break
		}
		p.pos++
	}
	if p.pos == start {
		return error('glyphs: line ${p.line_no()}: unexpected character ${ch}')
	}
	token := p.src[start..p.pos]
	if !plist_number_token(token) {
		return plist_string(token)
	}
	num := strconv.atof64(token, strconv.AtoF64Param{}) or { return plist_string(token) }
	return plist_number(num)
}

fn (mut p PlistParser) parse_key() !string {
	p.skip_space()
	if p.pos >= p.src.len {
		return error('glyphs: line ${p.line_no()}: expected a key')
	}
	if p.src[p.pos] == 34 {
		value := p.parse_quoted()!
		return value.text
	}
	start := p.pos
	for p.pos < p.src.len {
		c := p.src[p.pos]
		if c == 61 || c == 32 || c == 9 || c == 10 || c == 13 || c == 59 {
			break
		}
		p.pos++
	}
	if p.pos == start {
		return error('glyphs: line ${p.line_no()}: empty key')
	}
	return p.src[start..p.pos]
}

fn (mut p PlistParser) parse_quoted() !PlistValue {
	p.pos++ // opening quote
	mut out := strings.new_builder(p.src.len - p.pos)
	for p.pos < p.src.len {
		ch := p.src[p.pos]
		if ch == 34 {
			p.pos++
			return plist_string(out.str())
		}
		if ch == 92 {
			if p.pos + 1 >= p.src.len {
				return error('glyphs: line ${p.line_no()}: dangling escape in a string')
			}
			esc := p.src[p.pos + 1]
			if esc == 110 {
				out.write_u8(10)
			} else if esc == 116 {
				out.write_u8(9)
			} else if esc == 114 {
				out.write_u8(13)
			} else if esc == 34 {
				out.write_u8(34)
			} else if esc == 92 {
				out.write_u8(92)
			} else {
				return error('glyphs: line ${p.line_no()}: unsupported string escape')
			}
			p.pos += 2
			continue
		}
		out.write_u8(ch)
		p.pos++
	}
	return error('glyphs: line ${p.line_no()}: unterminated string')
}

fn (mut p PlistParser) parse_dict() !PlistValue {
	p.pos++ // {
	mut entries := []PlistEntry{}
	for {
		p.skip_space()
		if p.pos >= p.src.len {
			return error('glyphs: line ${p.line_no()}: unterminated dictionary')
		}
		if p.src[p.pos] == 125 {
			p.pos++
			break
		}
		key := p.parse_key() or { return error('glyphs: line ${p.line_no()}: ${err}') }
		p.skip_space()
		if p.pos >= p.src.len || p.src[p.pos] != 61 {
			return error('glyphs: line ${p.line_no()}: expected = after key ${key}')
		}
		p.pos++
		value := p.parse_value() or { return error('glyphs: line ${p.line_no()}: ${err}') }
		for entry in entries {
			if entry.key == key {
				return error('glyphs: line ${p.line_no()}: duplicate key ${key}')
			}
		}
		entries << PlistEntry{key, value}
		p.skip_space()
		if p.pos >= p.src.len {
			return error('glyphs: line ${p.line_no()}: unterminated dictionary')
		}
		if p.src[p.pos] == 59 {
			p.pos++
			continue
		}
		if p.src[p.pos] == 125 {
			p.pos++
			break
		}
		return error('glyphs: line ${p.line_no()}: expected ; after ${key}')
	}
	return plist_dict(entries)
}

fn (mut p PlistParser) parse_array() !PlistValue {
	p.pos++ // (
	mut items := []PlistValue{}
	for {
		p.skip_space()
		if p.pos >= p.src.len {
			return error('glyphs: line ${p.line_no()}: unterminated array')
		}
		if p.src[p.pos] == 41 {
			p.pos++
			break
		}
		items << p.parse_value() or { return error('glyphs: line ${p.line_no()}: ${err}') }
		p.skip_space()
		if p.pos >= p.src.len {
			return error('glyphs: line ${p.line_no()}: unterminated array')
		}
		if p.src[p.pos] == 44 {
			p.pos++
			continue
		}
		if p.src[p.pos] == 41 {
			p.pos++
			break
		}
		return error('glyphs: line ${p.line_no()}: expected , or ) in array')
	}
	return plist_array(items)
}

fn parse_plist(text string) !PlistValue {
	mut parser := PlistParser{ src: text }
	return parser.parse_document()
}

// ---- canonical output ----------------------------------------------------

// plist_num_text renders a number the way Glyphs files spell it: integers
// have no decimal point, and a fractional value keeps at most five decimals
// with no trailing zeros. That makes a read/write cycle a fixed point for
// hand-authored values such as 0.2939 or -12.5.
fn plist_num_text(value f64) string {
	if value == math.floor(value) && value < 9.0e15 && value > -9.0e15 {
		return int(value).str()
	}
	mut rounded := value
	if rounded < 0 {
		rounded = -(math.round(-rounded * 100000.0) / 100000.0)
	} else {
		rounded = math.round(rounded * 100000.0) / 100000.0
	}
	if rounded == math.floor(rounded) {
		return int(rounded).str()
	}
	return rounded.str()
}

// plist_numeric_like answers whether a string would be mistaken for a number
// by a plist reader, in which case it must be quoted.
fn plist_numeric_like(value string) bool {
	mut digit := false
	for i, ch in value.bytes() {
		if ch >= 48 && ch <= 57 {
			digit = true
		} else if ch == 46 || ((ch == 43 || ch == 45) && i == 0) {
			// sign and decimal point are still numeric-looking
		} else {
			return false
		}
	}
	return digit
}

// plist_quote follows the Glyphs/GlyphsLib rule: a bare token may contain
// letters, digits and a few punctuation marks; everything else, and anything
// numeric-looking, is quoted with \\ and " escaped. Newlines are emitted as
// \\n, the v3-safe spelling of a newline inside a string.
fn plist_quote(value string) string {
	if value.len == 0 {
		return '""'
	}
	mut bare := true
	for ch in value.bytes() {
		letter := (ch >= 65 && ch <= 90) || (ch >= 97 && ch <= 122)
		digit := ch >= 48 && ch <= 57
		// glyphsLib's NSPropertyListNameSet: letters, digits, _, ., $ and +
		// may be bare. A hyphen is not in that set, so "x-height" is quoted.
		punct := ch == 95 || ch == 46 || ch == 43 || ch == 36
		if !letter && !digit && !punct {
			bare = false
			break
		}
	}
	if bare && plist_numeric_like(value) {
		bare = false
	}
	if bare {
		return value
	}
	mut out := strings.new_builder(value.len + 4)
	out.write_byte(34)
	for ch in value.bytes() {
		if ch == 92 || ch == 34 {
			out.write_byte(92)
			out.write_byte(ch)
		} else if ch == 10 {
			out.write_string('\\n')
		} else if ch == 9 {
			out.write_string('\\t')
		} else if ch == 13 {
			out.write_string('\\r')
		} else {
			out.write_byte(ch)
		}
	}
	out.write_byte(34)
	return out.str()
}

fn plist_bool(value bool) string {
	if value {
		return '1'
	}
	return '0'
}

fn plist_array_text(values []string) string {
	mut out := strings.new_builder(16 + values.len * 8)
	out.write_string('(\n')
	for i, value in values {
		out.write_string(value)
		out.write_string(if i + 1 < values.len { ',\n' } else { '\n' })
	}
	out.write_string(')')
	return out.str()
}

// plist_entry adds one `key = value;` line. A builder is used rather than
// string concatenation so the font writer can assemble a large document
// without repeatedly copying it.
fn plist_entry(mut out strings.Builder, key string, value string) {
	out.write_string(key)
	out.write_string(' = ')
	out.write_string(value)
	out.write_string(';\n')
}

fn plist_nullable_text(value string) string {
	if value == '' {
		return '""'
	}
	return plist_quote(value)
}
