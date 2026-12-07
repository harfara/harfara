module validate

// Structural validation of sfnt fonts, in the spirit of fontbakery but with a
// deliberately small scope: every claim below is proved from the font's own
// directory and table bytes, and nothing claims that the font shapes well or
// that its outlines are correct.
//
// The difference from tools/fontcheck.v is the question being asked. fontcheck
// answers "what can this engine not use?" — an engine-capability report built
// on the inspection API. This module answers "does this font contradict the
// sfnt specification in ways a reader can prove?" — a file-level report built
// on the directory bytes themselves. A font can pass one and fail the other,
// and neither report is a substitute for the other.
//
// Each check returns one stable code, one severity and one message. Codes are
// part of the API: callers may gate on them, so they never depend on the
// message text or on the order of checks. Severity is one of `pass`, `warn`,
// `fail`; `fail` means a specific contradiction was observed, `warn` means a
// suspicious but permitted state, and `pass` means the check proved its
// narrowly stated claim — not that the whole table is well formed.

import os
import harfara.font

pub const severity_pass = 'pass'
pub const severity_warn = 'warn'
pub const severity_fail = 'fail'

// Check codes. Stable identifiers: rename only with a deliberate API change.
pub const code_container = 'container.sfnt'
pub const code_required_tables = 'tables.required'
pub const code_outline_version = 'sfnt.outline_version'
pub const code_directory_checksums = 'checksums.tables'
pub const code_whole_file_checksum = 'checksums.whole_file'
pub const code_units_per_em = 'head.units_per_em'
pub const code_hmetrics_count = 'hhea.number_of_h_metrics'
pub const code_loca_length = 'loca.length'
pub const code_cmap_formats = 'cmap.formats'
pub const code_name_identity = 'name.family_style'
pub const code_mac_style = 'os2.fs_selection_mac_style'

// Result is one check's claim about one font.
pub struct Result {
pub:
	code     string
	severity string
	message  string
}

// Check is one entry in the registry: a code and the function that proves it.
pub struct Check {
pub:
	code string
	run  CheckFn
}

pub type CheckFn = fn (ctx &Context) Result

// Context is the parsed directory shared by one run of every check. The
// original bytes are kept because checksums are about the file, not about a
// decoded face; a WOFF container is unwrapped once up front so the same checks
// apply to its reconstructed sfnt.
pub struct Context {
pub:
	data       []u8
	sfnt       font.Sfnt
	num_tables int
	unwrapped  string
	error      string
}

// Summary aggregates a run. The counts are stored rather than recomputed by
// callers so there is one place that decides what a failure is.
pub struct Summary {
pub:
	results  []Result
	passes   int
	warnings int
	failures int
}

// new_context parses the directory once for all checks. A failure is carried
// as text rather than returned as an error: each check then reports that it
// could not prove its claim, which is more useful than one silent abort.
pub fn new_context(data []u8) Context {
	mut input := data
	mut unwrapped := ''
	if font.is_woff(data) || font.is_woff2(data) {
		bytes := font.maybe_woff_to_sfnt(data) or {
			return Context{
				data:  data
				error: 'cannot unwrap WOFF container: ${err}'
			}
		}
		input = bytes.clone()
		unwrapped = ' (WOFF container unwrapped first)'
	}
	sfnt := font.parse_sfnt(input) or {
		return Context{
			data:  input
			error: 'cannot parse sfnt directory: ${err}'
		}
	}
	table_count := int(font.new_reader(input).u16_at(sfnt.base + 4))
	return Context{
		data:       input
		sfnt:       sfnt
		num_tables: table_count
		unwrapped:  unwrapped
	}
}

// all_checks is the registry. Order is the report order and is fixed here so
// two callers see the same list; it is not a severity ranking.
pub fn all_checks() []Check {
	return [
		Check{ code: code_container, run: check_container },
		Check{ code: code_required_tables, run: check_required_tables },
		Check{ code: code_outline_version, run: check_outline_version },
		Check{ code: code_directory_checksums, run: check_directory_checksums },
		Check{ code: code_whole_file_checksum, run: check_whole_file_checksum },
		Check{ code: code_units_per_em, run: check_units_per_em },
		Check{ code: code_hmetrics_count, run: check_hmetrics_count },
		Check{ code: code_loca_length, run: check_loca_length },
		Check{ code: code_cmap_formats, run: check_cmap_formats },
		Check{ code: code_name_identity, run: check_name_identity },
		Check{ code: code_mac_style, run: check_mac_style },
	]
}

// run_check runs one registered check by code, or answers none for an unknown
// code. It exists so a caller can reproduce one finding without reading a
// whole report.
pub fn run_check(code string, data []u8) ?Result {
	ctx := new_context(data)
	for check in all_checks() {
		if check.code == code {
			return check.run(&ctx)
		}
	}
	return none
}

// validate runs every registered check against one font's bytes.
pub fn validate(data []u8) Summary {
	ctx := new_context(data)
	mut results := []Result{cap: all_checks().len}
	for check in all_checks() {
		results << check.run(&ctx)
	}
	return summarize(results)
}

// summarize counts a result list by severity. It is public so a caller that
// adds its own checks outside the registry can still build a Summary with the
// same counting rules.
pub fn summarize(results []Result) Summary {
	mut passes := 0
	mut warnings := 0
	mut failures := 0
	for res in results {
		if res.severity == severity_pass {
			passes++
		} else if res.severity == severity_warn {
			warnings++
		} else {
			failures++
		}
	}
	return Summary{
		results:  results
		passes:   passes
		warnings: warnings
		failures: failures
	}
}

// validate_file is the file-path convenience wrapper.
pub fn validate_file(path string) !Summary {
	data := os.read_bytes(path) or { return err }
	return validate(data)
}

// has_failures reports whether any check failed: the suite's red answer,
// distinct from warnings a caller may accept.
pub fn (s &Summary) has_failures() bool {
	return s.failures > 0
}

// has_warnings reports whether any check warned: worth reading, but not
// a failure.
pub fn (s &Summary) has_warnings() bool {
	return s.warnings > 0
}

// text renders a report. The counts come first so a reader can see the verdict
// without scanning every line.
pub fn (s &Summary) text() string {
	mut lines := []string{cap: s.results.len + 1}
	lines << '${s.failures} failure(s), ${s.warnings} warning(s), ${s.passes} pass(es)'
	for res in s.results {
		lines << '[${res.severity}] ${res.code}: ${res.message}'
	}
	return lines.join('\n')
}

// finding builds a Result. Kept here so every check uses the same field order
// and no check can forget the code that names it.
fn finding(code string, severity string, message string) Result {
	return Result{
		code:     code
		severity: severity
		message:  message
	}
}

// unavailable is what a check returns when the directory itself could not be
// parsed. The code stays the check's own code: a caller gating on that code
// still sees a failure, and the message says why nothing could be proved.
fn unavailable(code string, ctx &Context) Result {
	return finding(code, severity_fail, 'cannot check: ${ctx.error}')
}
