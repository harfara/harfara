module main

// wasm-pure proves a wasm runtime is present even when the font pipeline is not
// compilable to wasm. tools/wasm_check.v compiles this to wasm, runs it, and
// requires the exact output "42" before claiming any runtime is available.

fn main() {
	println(42)
}
