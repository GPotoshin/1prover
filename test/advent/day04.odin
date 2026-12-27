package advent

// The first number whose hash together with a key begins with enough zeros. The hash is only known as a procedure.

// @Verif requires exists n in 1..=limit :: is_coin(n)
// @Verif ensures 1 <= result && is_coin(result) && forall n in 1..<result :: !is_coin(n)
first_coin :: proc(is_coin: proc(n: int) -> bool, limit: int) -> int {
	n := 1
	// @Verif decreases limit - n
	for !is_coin(n) do n += 1
	return n
}

// The first 5 digits of the hash are zeros
// @Verif ensures result == forall digit in 0..<5 :: digit_of(hash, digit) == 0
begins_with_zeros :: proc(hash: [16]u8) -> bool {
	return hash[0] == 0 && hash[1] == 0 && hash[2] < 16
}

// Two digits are one byte, and the first one counts more.
// @Verif requires 0 <= i && i < 32
// @Verif ensures result < 16 && exists other in 0..<16 :: int(hash[i / 2]) == (16 * int(result) + other if i % 2 == 0 else 16 * other + int(result))
digit_of :: proc(hash: [16]u8, i: int) -> u8 {
	return hash[i / 2] / 16 if i % 2 == 0 else hash[i / 2] % 16
}
