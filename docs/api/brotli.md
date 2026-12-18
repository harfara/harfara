# module brotli


## Contents
- [compress](#compress)
- [decompress](#decompress)
- [decompress_with_callback](#decompress_with_callback)
- [DecompressCallback](#DecompressCallback)
- [CompressParams](#CompressParams)
- [DecompressParams](#DecompressParams)

## compress
```v
fn compress(data []u8, params CompressParams) ![]u8
```

compress encodes data as a brotli stream. This is the pure-V half of upstream `compress`: the native-C fast path and the system-encoder branch are deliberately absent, so the result always comes from the V bit writer.

[[Return to contents]](#Contents)

## decompress
```v
fn decompress(data []u8, params DecompressParams) ![]u8
```

decompress reverses compress() and decodes the RFC 7932 trivial stream layout. Empty input is invalid; an encoded empty stream decodes to an empty array. Malformed headers and non-zero alignment padding are rejected.

[[Return to contents]](#Contents)

## decompress_with_callback
```v
fn decompress_with_callback(data []u8, cb DecompressCallback, userdata voidptr) !int
```

decompress_with_callback decodes `data` with default DecompressParams and delivers the output in 32 KiB chunks, mirroring the native compress.brotli entry point. Returning a short count from `cb` stops decoding before the remaining input is validated and returns the bytes delivered so far without an error, so callers can enforce output limits the same way vlib/net/http does. The chunk slice is only valid for the duration of the callback; copy its contents if they must outlive the call. Callers that need concatenated streams, metadata comments, or custom dictionaries should use decompress() directly.

[[Return to contents]](#Contents)

## DecompressCallback
```v
type DecompressCallback = fn (chunk []u8, userdata voidptr) int
```

DecompressCallback receives decoded chunks and returns the chunk length to continue, or 0 to stop early. It matches compress.brotli.DecompressCallback and compress.deflate.ChunkCallback so callbacks written for those entry points can be reused here.

[[Return to contents]](#Contents)

## CompressParams
```v
@[params]
struct CompressParams {
	// quality selects the compression effort from 0 to 11.
pub:
	quality int = 5
	// window_size selects the RFC 7932 window size from 16 to 24.
	window_size int = 16
	// large_window selects the incompatible large-window format from 10 to 30.
	large_window int
	// comment embeds a metadata comment of at most 80 bytes.
	comment []u8
	// dictionary supplies a custom LZ77 dictionary.
	dictionary []u8
}
```

CompressParams controls Brotli compression.

[[Return to contents]](#Contents)

## DecompressParams
```v
@[params]
struct DecompressParams {
pub:
	// concatenated accepts multiple Brotli streams in one input buffer.
	concatenated bool
	// comment requires the stream metadata to match this comment.
	comment []u8
	// dictionary supplies a custom LZ77 dictionary for distance references.
	dictionary []u8
}
```

DecompressParams controls Brotli decompression.

[[Return to contents]](#Contents)

#### Powered by vdoc. Generated on: 12 Dec 2026 21:46:43
