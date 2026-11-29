// Minimal WASI preview1 host for the wasm artifacts produced by tools/wasm_check.v.
// V's -b wasm modules import fd_write and proc_exit when they print or exit.
// Usage: node testdata/wasm-run.mjs <file.wasm> [args...]

import fs from 'node:fs'

const bytes = fs.readFileSync(process.argv[2])
const module = await WebAssembly.compile(bytes)
let instance
const wasi = {
	wasi_snapshot_preview1: {
		fd_write(fd, iovs, count, written) {
			const view = new DataView(instance.exports.memory.buffer)
			const mem = new Uint8Array(instance.exports.memory.buffer)
			let out = ''
			for (let i = 0; i < count; i++) {
				const offset = view.getUint32(iovs + i * 4, true)
				const len = view.getUint32(iovs + i * 4 + 4, true)
				out += new TextDecoder().decode(mem.subarray(offset, offset + len))
			}
			process.stdout.write(out)
			view.setUint32(written, out.length, true)
			return 0
		},
		proc_exit(code) {
			process.exit(code)
		},
	},
}
instance = await WebAssembly.instantiate(module, wasi)
instance.exports._start()
