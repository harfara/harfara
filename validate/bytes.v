module validate

import harfara.font

// Byte-level helpers for the checksum checks. The sfnt checksum is defined on
// big-endian 32-bit words with the tail zero-padded, accumulated in 64 bits and
// cut to 32 bits at the end — not accumulated in u32 with wraparound, which is
// easy to get wrong under a checked-integer build.

// whole_file_target is the value the sum of all words in a valid sfnt must
// have once head.checkSumAdjustment is in place.
const whole_file_target = u32(0xB1B0AFBA)

fn word_at(data []u8, off int) u64 {
	mut word := u64(0)
	for k in 0 .. 4 {
		mut b := u8(0)
		if off + k >= 0 && off + k < data.len {
			b = data[off + k]
		}
		word = (word << 8) | u64(b)
	}
	return word
}

// checksum sums the words of data, padding the last partial word with zeros.
fn checksum(data []u8) u32 {
	mut sum := u64(0)
	mut off := 0
	for off < data.len {
		sum += word_at(data, off)
		off += 4
	}
	return u32(sum & 0xffffffff)
}

// table_checksum is the directory checksum of one table. head is special: the
// spec computes its checkSum with checkSumAdjustment zeroed, so the recorded
// value stays stable after the whole-file adjustment is stamped in.
fn table_checksum(tag string, data []u8) u32 {
	if tag != font.tag_head || data.len < 12 {
		return checksum(data)
	}
	mut zeroed := data.clone()
	zeroed[8] = 0
	zeroed[9] = 0
	zeroed[10] = 0
	zeroed[11] = 0
	return checksum(zeroed)
}
