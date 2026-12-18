# module validate


## Contents
- [Constants](#Constants)
- [all_checks](#all_checks)
- [new_context](#new_context)
- [run_check](#run_check)
- [summarize](#summarize)
- [validate](#validate)
- [validate_file](#validate_file)
- [CheckFn](#CheckFn)
- [Check](#Check)
- [Context](#Context)
- [Result](#Result)
- [Summary](#Summary)
  - [has_failures](#has_failures)
  - [has_warnings](#has_warnings)
  - [text](#text)

## Constants
```v
const severity_pass = 'pass'
```

[[Return to contents]](#Contents)

```v
const severity_warn = 'warn'
```

[[Return to contents]](#Contents)

```v
const severity_fail = 'fail'
```

[[Return to contents]](#Contents)

```v
const code_container = 'container.sfnt'
```

Check codes. Stable identifiers: rename only with a deliberate API change.

[[Return to contents]](#Contents)

```v
const code_required_tables = 'tables.required'
```

[[Return to contents]](#Contents)

```v
const code_outline_version = 'sfnt.outline_version'
```

[[Return to contents]](#Contents)

```v
const code_directory_checksums = 'checksums.tables'
```

[[Return to contents]](#Contents)

```v
const code_whole_file_checksum = 'checksums.whole_file'
```

[[Return to contents]](#Contents)

```v
const code_units_per_em = 'head.units_per_em'
```

[[Return to contents]](#Contents)

```v
const code_hmetrics_count = 'hhea.number_of_h_metrics'
```

[[Return to contents]](#Contents)

```v
const code_loca_length = 'loca.length'
```

[[Return to contents]](#Contents)

```v
const code_cmap_formats = 'cmap.formats'
```

[[Return to contents]](#Contents)

```v
const code_name_identity = 'name.family_style'
```

[[Return to contents]](#Contents)

```v
const code_mac_style = 'os2.fs_selection_mac_style'
```

[[Return to contents]](#Contents)

## all_checks
```v
fn all_checks() []Check
```

all_checks is the registry. Order is the report order and is fixed here so two callers see the same list; it is not a severity ranking.

[[Return to contents]](#Contents)

## new_context
```v
fn new_context(data []u8) Context
```

new_context parses the directory once for all checks. A failure is carried as text rather than returned as an error: each check then reports that it could not prove its claim, which is more useful than one silent abort.

[[Return to contents]](#Contents)

## run_check
```v
fn run_check(code string, data []u8) ?Result
```

run_check runs one registered check by code, or answers none for an unknown code. It exists so a caller can reproduce one finding without reading a whole report.

[[Return to contents]](#Contents)

## summarize
```v
fn summarize(results []Result) Summary
```

summarize counts a result list by severity. It is public so a caller that adds its own checks outside the registry can still build a Summary with the same counting rules.

[[Return to contents]](#Contents)

## validate
```v
fn validate(data []u8) Summary
```

validate runs every registered check against one font's bytes.

[[Return to contents]](#Contents)

## validate_file
```v
fn validate_file(path string) !Summary
```

validate_file is the file-path convenience wrapper.

[[Return to contents]](#Contents)

## CheckFn
```v
type CheckFn = fn (ctx &Context) Result
```

[[Return to contents]](#Contents)

## Check
```v
struct Check {
pub:
	code string
	run  CheckFn
}
```

Check is one entry in the registry: a code and the function that proves it.

[[Return to contents]](#Contents)

## Context
```v
struct Context {
pub:
	data       []u8
	sfnt       font.Sfnt
	num_tables int
	unwrapped  string
	error      string
}
```

Context is the parsed directory shared by one run of every check. The original bytes are kept because checksums are about the file, not about a decoded face; a WOFF container is unwrapped once up front so the same checks apply to its reconstructed sfnt.

[[Return to contents]](#Contents)

## Result
```v
struct Result {
pub:
	code     string
	severity string
	message  string
}
```

Result is one check's claim about one font.

[[Return to contents]](#Contents)

## Summary
```v
struct Summary {
pub:
	results  []Result
	passes   int
	warnings int
	failures int
}
```

Summary aggregates a run. The counts are stored rather than recomputed by callers so there is one place that decides what a failure is.

[[Return to contents]](#Contents)

## has_failures
```v
fn (s &Summary) has_failures() bool
```

has_failures reports whether any check failed: the suite's red answer, distinct from warnings a caller may accept.

[[Return to contents]](#Contents)

## has_warnings
```v
fn (s &Summary) has_warnings() bool
```

has_warnings reports whether any check warned: worth reading, but not a failure.

[[Return to contents]](#Contents)

## text
```v
fn (s &Summary) text() string
```

text renders a report. The counts come first so a reader can see the verdict without scanning every line.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:43
