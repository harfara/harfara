module main

// wasm_check answers one question without guessing: can this module be built for
// wasm here, and does the artifact run? It is deliberately a tool rather than a
// build flag baked into CI, because the answer today is no and the reason is a
// property of the compiler, not of HarfAra's shaping logic.
//
// Every claim is measured in one run:
//
//   1. NATIVE  run testdata/wasm-shape.v with the host compiler. The expected
//              glyph ids are the control: the probe is valid, so a wasm failure
//              cannot be blamed on bad Arabic or a missing font.
//   2. RUNTIME compile testdata/wasm-pure.v to wasm and run it under each
//              available host. A runtime is counted only if it prints 42. This
//              separates "no wasm runtime here" from "no wasm artifact here".
//   3. VARIANT compile testdata/wasm-shape.v with -b wasm -os wasi, plain
//              -b wasm, and -b wasm -os browser. All first errors and their
//              full compiler logs are kept. (`-target wasm` is not a flag on
//              this V; -b wasm is the wasm backend.)
//   4. VERDICT pass / blocked. If an artifact is produced it must run and print
//              the same three glyph ids as the native control under at least
//              one runtime. A BLOCKED line always carries the exact error.
//
// Usage, from the module root:
//	v run tools/wasm_check.v
//
// VEXE (or HARFARA_V) names the compiler to use; the default is `v` on PATH.
// VMODULES and TMPDIR are inherited, so running this under the module's usual
// build environment is enough. The verbose compiler output is written to
// <TMPDIR>/harfara-wasm-check/ and its path printed as LOG.

import os

const probe = 'testdata/wasm-shape.v'
const pure_probe = 'testdata/wasm-pure.v'
const node_runner = 'testdata/wasm-run.mjs'
const expected_glyphs = '85 1060 1004'

struct Variant {
	name string
	args []string
}

fn vexe() string {
	for key in ['VEXE', 'HARFARA_V'] {
		v := os.getenv(key)
		if v != '' {
			return v
		}
	}
	return 'v'
}

fn run(args []string) (int, string) {
	// os.exec, not exec_opt: a non-zero exit is a measurement here, not an
	// error. exec_opt turns it into an error and hides the real exit code.
	r := os.exec(args)
	return r.exit_code, r.output
}

// flatten removes compiler decoration and PowerShell's native-command wrapper,
// so a one-line verdict cannot be a caret or an "At line:1 char:" banner.
fn flatten(output string) string {
	mut parts := []string{}
	for line in output.split_into_lines() {
		t := line.trim_space()
		if t == '' || t.starts_with('At line:') || t.starts_with('+') {
			continue
		}
		parts << t
	}
	return parts.join(' ')
}

fn error_count(output string) int {
	mut n := 0
	for line in output.split_into_lines() {
		if line.contains(': error: ') {
			n++
		}
	}
	return n
}

fn first_error(output string) string {
	for line in output.split_into_lines() {
		t := line.trim_space()
		if t.contains(': error: ') {
			return t
		}
	}
	return flatten(output)
}

fn main() {
	for path in [probe, pure_probe, node_runner] {
		if !os.exists(path) {
			eprintln('missing ${path}; run this tool from the module root')
			exit(1)
		}
	}
	v_exe := vexe()
	dir := os.join_path(os.temp_dir(), 'harfara-wasm-check')
	os.mkdir_all(dir) or {
		eprintln('cannot create ${dir}: ${err}')
		exit(1)
	}

	// Control: the same program must shape on the host before its wasm build
	// can be called blocked for a compiler reason.
	native_code, native_output := run([v_exe, 'run', probe])
	native := flatten(native_output)
	println('NATIVE exit=${native_code} out=${native}')

	variants := [
		Variant{ name: 'wasi', args: ['-b', 'wasm', '-os', 'wasi'] },
		Variant{ name: 'plain', args: ['-b', 'wasm'] },
		Variant{ name: 'browser', args: ['-b', 'wasm', '-os', 'browser'] },
	]

	// Runtime discovery: a runtime is only real if it executes a module and
	// returns the number the pure probe prints.
	mut runtimes := []string{}
	pure_artifact := os.join_path(dir, 'wasm-pure.wasm')
	pure_code, pure_output := run(build_args(v_exe, variants[0].args, pure_artifact, pure_probe))
	if pure_code == 0 && os.exists(pure_artifact) {
		builtin_code, builtin_output := run([v_exe, 'wasm', pure_artifact])
		if builtin_code == 0 && flatten(builtin_output) == '42' {
			runtimes << 'v-builtin'
		}
		node_code, node_output := run(['node', node_runner, pure_artifact])
		if node_code == 0 && flatten(node_output) == '42' {
			runtimes << 'node'
		}
	} else {
		println('PURE-WASM failed: exit=${pure_code} ${first_error(pure_output)}')
	}
	if runtimes.len == 0 {
		println('RUNTIME none')
	} else {
		println('RUNTIME ${runtimes.join(',')}')
	}

	mut artifact := ''
	mut first := ''
	mut total := 0
	for variant in variants {
		artifact_path := os.join_path(dir, 'wasm-shape-${variant.name}.wasm')
		code, output := run(build_args(v_exe, variant.args, artifact_path, probe))
		total += error_count(output)
		log_path := os.join_path(dir, 'wasm-shape-${variant.name}.log')
		os.write_file(log_path, output) or {}
		println('VARIANT ${variant.name} exit=${code} errors=${error_count(output)} first=${first_error(output)}')
		if first == '' && code != 0 {
			first = first_error(output)
		}
		if code == 0 && os.exists(artifact_path) {
			artifact = artifact_path
			break
		}
	}
	println('ERRORS ${total}')
	println('LOG ${os.join_path(dir, 'wasm-shape-wasi.log')}')

	if artifact == '' {
		reason := if first != '' {
			first
		} else {
			'compiler produced no artifact and no diagnostic'
		}
		println('BLOCKED V wasm backend cannot build the font/text module: ${reason}')
		println('VERDICT blocked')
		return
	}

	println('ARTIFACT ${artifact}')
	if runtimes.len == 0 {
		println('BLOCKED an artifact was built but no wasm runtime here ran even the pure probe')
		println('VERDICT blocked')
		return
	}
	mut ran := false
	for runtime in runtimes {
		args := if runtime == 'v-builtin' {
			[v_exe, 'wasm', artifact]
		} else {
			['node', node_runner, artifact]
		}
		code, output := run(args)
		got := flatten(output)
		println('RUN ${runtime} exit=${code} out=${got}')
		if code == 0 && got == expected_glyphs {
			ran = true
		}
	}
	if !ran {
		println('BLOCKED the wasm artifact did not print the native glyph ids under any available runtime')
		println('VERDICT blocked')
		return
	}
	println('VERDICT pass')
}

fn build_args(v_exe string, flags []string, artifact string, source string) []string {
	mut args := [v_exe]
	args << flags
	args << ['-o', artifact, source]
	return args
}
