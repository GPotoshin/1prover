package main

// @Verif ensures result > 0
high_bit_wrong :: proc() -> int {
	x: int = 1
	return x << 63
}

// @Verif ensures result > 0
past_high_wrong :: proc() -> int {
	x: int = 1
	return x << 64
}
