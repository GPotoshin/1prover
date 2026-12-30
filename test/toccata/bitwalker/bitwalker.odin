package bitwalker

// The BitWalker, Why3 version (Why3 gallery, examples/bitwalker.mlw).
//
// Bits are numbered from the left in the Why3 file: bit 'left' of a byte is bit 7 - left of it, and bit 'left' of a
// 64-bit word is bit 63 - left. A stream of bits is read out of an array of bytes, byte by byte.
//
// Why3 proves every procedure with the bitvector library (nth, eq_sub, to_int). The clauses here say the same with a
// predicate for one bit and one for a bit of the stream. The parameter that Why3 calls 'len' is 'width' here, because
// 'len' is the length operator.

/* @Verif
bit :: pred(x: u64, i: uint) -> bool { x >> i & 1 == 1 }
byte_bit :: pred(x: u8, i: uint) -> bool { x >> i & 1 == 1 }

// nth8_stream: bit 'pos' of the stream of bytes, counting from the left
nth8_stream :: pred(stream: []u8, pos: Zahl) -> bool { byte_bit(stream[pos / 8], uint(7 - pos % 8)) }

// The bits from 'from' to 'to' are as they were
same_between :: pred(a, b: []u8, from, to: Zahl) -> bool {
	forall i in from..<to :: nth8_stream(a, i) == nth8_stream(b, i)
}
*/

// poke_64bit: the bit 'left' from the left of a word gets 'flag'
/* @Verif
requires left < 64
ensures forall i: uint :: i < 64 && i != 63 - left ==> bit(result, i) == bit(value, i)
ensures bit(result, 63 - left) == flag
*/
poke_64bit :: proc(value: u64, left: uint, flag: bool) -> u64 {
	mask := u64(1) << (63 - left)
	if flag do return value | mask
	return value &~ mask
}

// peek_64bit: the bit 'left' from the left of a word
// @Verif requires left < 64
// @Verif ensures result == bit(value, 63 - left)
peek_64bit :: proc(value: u64, left: uint) -> bool {
	return value >> (63 - left) & 1 == 1
}

// peek_8bit: the bit 'left' from the left of a byte
// @Verif requires left < 8
// @Verif ensures result == byte_bit(byte, 7 - left)
peek_8bit :: proc(byte: u8, left: uint) -> bool {
	return byte >> (7 - left) & 1 == 1
}

// poke_8bit: the same for writing
/* @Verif
requires left < 8
ensures forall i: uint :: i < 8 && i != 7 - left ==> byte_bit(result, i) == byte_bit(byte, i)
ensures byte_bit(result, 7 - left) == flag
*/
poke_8bit :: proc(byte: u8, left: uint, flag: bool) -> u8 {
	mask := u8(1) << (7 - left)
	if flag do return byte | mask
	return byte &~ mask
}

// peek_8bit_array: the bit at 'pos' of the stream of an array of bytes
/* @Verif
requires len(addr) > 0 && 0 <= pos && pos < 8 * len(addr)
ensures result == nth8_stream(addr, pos)
*/
peek_8bit_array :: proc(addr: []u8, pos: int) -> bool {
	return peek_8bit(addr[pos / 8], uint(pos % 8))
}

// poke_8bit_array: writing that bit
/* @Verif
requires len(addr) > 0 && 0 <= pos && pos < 8 * len(addr)
ensures nth8_stream(addr, pos) == flag
ensures forall i in 0..<8 * len(addr) :: i != pos ==> nth8_stream(addr, i) == old(nth8_stream(addr, i))
*/
poke_8bit_array :: proc(addr: []u8, pos: int, flag: bool) {
	byte := pos / 8
	left := uint(pos % 8)
	addr[byte] = poke_8bit(addr[byte], left, flag)
	// @Verif assert forall i in 0..<8 * len(addr) :: i / 8 != byte ==> addr[i / 8] == old(addr[i / 8])
	// @Verif assert forall i in 0..<8 * len(addr) :: i != pos && i / 8 == byte ==> i % 8 != pos % 8
}

// peek: the 'width' bits from 'start' on, in the low bits of the word, the last of them the lowest
/* @Verif
requires 0 <= start && start < 1 << 20 && 0 <= width && width <= 64 && 8 * len(addr) < 1 << 32
ensures start + width > 8 * len(addr) ==> result == 0
ensures start + width <= 8 * len(addr) ==> forall i in 0..<width :: bit(result, uint(i)) == nth8_stream(addr, start + width - i - 1)
*/
peek :: proc(start, width: int, addr: []u8) -> u64 {
	if start + width > 8 * len(addr) {
		return 0
	}
	retval: u64 = 0
	lstart := 64 - width
	i := 0
	// @Verif invariant 0 <= i && i <= width
	// @Verif invariant forall j in 0..<i :: bit(retval, uint(width - j - 1)) == nth8_stream(addr, start + j)
	for i < width {
		flag := peek_8bit_array(addr, start + i)
		retval = poke_64bit(retval, uint(lstart + i), flag)
		i += 1
	}
	return retval
}

// poke: writing those bits, with the answer codes of the Why3 program (-1 past the end, -2 the value is too big)
/* @Verif
requires 0 <= start && start < 1 << 20 && 0 <= width && width <= 64 && 8 * len(addr) < 1 << 32
ensures -2 <= result && result <= 0
ensures (result == -1) == (start + width > 8 * len(addr))
ensures (result == -2) == (width < 64 && value >> uint(width) != 0 && start + width <= 8 * len(addr))
ensures (result == 0) == ((width == 64 || value >> uint(width) == 0) && start + width <= 8 * len(addr))
ensures result == 0 ==> forall i in 0..<start :: nth8_stream(addr, i) == old(nth8_stream(addr, i))
ensures result == 0 ==> forall i in start..<start + width :: nth8_stream(addr, i) == bit(value, uint(width - i - 1 + start))
*/
poke :: proc(start, width: int, addr: []u8, value: u64) -> int {
	if start + width > 8 * len(addr) {
		return -1
	}
	if width < 64 && value >> uint(width) != 0 {
		return -2
	}
	// @Verif invariant forall i in 0..<start :: nth8_stream(addr, i) == old(nth8_stream(addr, i))
	// @Verif invariant forall i in start..<start + j :: nth8_stream(addr, i) == bit(value, uint(width - i - 1 + start))
	for j in 0..<width {
		poke_8bit_array(addr, start + j, value >> uint(width - j - 1) & 1 == 1)
	}
	return 0
}

// peekthenpoke: read the bits and write them back, and nothing changes
/* @Verif
requires 0 <= start && start < 1 << 20 && 0 <= width && width <= 64 && start + width <= 8 * len(addr) && 8 * len(addr) < 1 << 32
ensures peek(start, width, addr) == peek(start, width, old(addr))
*/
peekthenpoke :: proc(start, width: int, addr: []u8) {
	code := poke(start, width, addr, peek(start, width, addr))
	_ = code
}

// pokethenpeek: write the value, read it back, and it is the value
/* @Verif
requires 0 <= start && start < 1 << 20 && 0 <= width && width <= 64 && start + width <= 8 * len(addr) && 8 * len(addr) < 1 << 32
ensures width < 64 && value >> uint(width) != 0 ==> result == 0
ensures (width == 64 || value >> uint(width) == 0) ==> result == value
*/
pokethenpeek :: proc(start, width: int, addr: []u8, value: u64) -> u64 {
	code := poke(start, width, addr, value)
	if code != 0 do return 0
	return peek(start, width, addr)
}
