module harfara

import os

// WASM support spike. This file does not claim wasm works: it measures it.
//
// tools/wasm_check.v does the work and prints a machine-readable transcript.
// The native control must shape the probe, so a BLOCKED verdict is a
// is a statement about the compiler's wasm backend rather than about the probe.
// When the verdict is BLOCKED the test prints the line and returns: a compiler
// limitation is not an assert failure, but it is never silent. When a compiler
// does build the module, the same test requires the artifact to run and print
// the native control's own glyph ids on that host, so the block cannot quietly
// become permanent.
//
// The blocked.txt entry needed for this file is reported by wasm_check.v's
// reason line; this file's ownership does not include testdata/blocked.txt.

fn wasm_vexe() string {
	for key in ['VEXE', 'HARFARA_V'] {
		v := os.getenv(key)
		if v != '' {
			return v
		}
	}
	return 'v'
}

fn wasm_line(output string, prefix string) string {
	for line in output.split_into_lines() {
		if line.starts_with(prefix) {
			return line.trim_space()
		}
	}
	return ''
}

fn wasm_lines(output string, prefix string) []string {
	mut found := []string{}
	for line in output.split_into_lines() {
		if line.starts_with(prefix) {
			found << line.trim_space()
		}
	}
	return found
}

// wasm_report says a line twice because `v test` hides stdout from passing tests.
// stderr reaches a human running the test directly; the skip log reaches
// tools/run_tests.v, the same way the font tests report a skipped case.
fn wasm_report(line string) {
	println(line)
	eprintln(line)
}

fn wasm_skip_log(line string) {
	path := os.getenv('HARFARA_SKIP_LOG')
	if path != '' {
		mut f := os.open_append(path) or { return }
		f.writeln(line) or { return }
		f.close()
	}
}

fn test_wasm_spike() {
	v_exe := wasm_vexe()
	r := os.exec_opt([v_exe, 'run', 'tools/wasm_check.v']) or {
		assert false, 'cannot run tools/wasm_check.v with ${v_exe}: ${err.msg()}'
		return
	}
	transcript := r.output

	// The control only has to shape something: the glyph ids come from the
	// host font and its shaper, so pinning the Windows numbers would fail on
	// Linux and macOS for a reason unrelated to wasm. A pass verdict still
	// requires an exact match against these native ids below.
	native := wasm_line(transcript, 'NATIVE ')
	assert native.contains('exit=0') && native.len > 'NATIVE exit=0 out='.len, 'native control did not shape the probe: ${native}'

	variants := wasm_lines(transcript, 'VARIANT ')
	assert variants.len == 3, 'expected three wasm build variants, got ${variants.len}'
	runtime := wasm_line(transcript, 'RUNTIME ')
	assert runtime != '', 'wasm_check.v did not report any runtime discovery'

	verdict := wasm_line(transcript, 'VERDICT ')
	assert verdict != '', 'wasm_check.v produced no verdict:\n${transcript}'

	if verdict == 'VERDICT pass' {
		artifact := wasm_line(transcript, 'ARTIFACT ')
		assert artifact.len > 'ARTIFACT '.len, 'verdict passed with no artifact'
		runs := wasm_lines(transcript, 'RUN ')
		assert runs.len > 0, 'verdict passed with no runtime run'
		mut matched := false
		for run in runs {
			if native.contains('out=') && run.contains(native.split(' out=')[1]) {
				matched = true
			}
		}
		assert matched, 'no runtime printed the native glyph ids:\n${runs.join('\n')}'
		return
	}

	// Blocked is a verdict, not a pass and not a failure. Say why, with the
	// compiler's own words, and keep every variant's first error in the log.
	blocked := wasm_line(transcript, 'BLOCKED ')
	assert blocked != '', 'verdict is ${verdict} but no BLOCKED reason was printed'
	for line in variants {
		wasm_report(line)
	}
	wasm_report(runtime)
	wasm_report(blocked)
	skip := 'SKIP wasm spike: ${blocked}'
	wasm_report(skip)
	wasm_skip_log(skip)
}
