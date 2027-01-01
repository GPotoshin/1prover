package main

// @Verif ensures result == -9223372036854775807 - 1
high_bit :: proc() -> int {
	x: int = 1
	return x << 63
}

// @Verif ensures result == 0
past_high :: proc() -> int {
	x: int = 1
	return x << 64
}

// @Verif requires x == -7
// @Verif ensures result == -3
divide :: proc(x: int) -> int { return x / 2 }

// @Verif requires x == -7
// @Verif ensures result == -1
remainder :: proc(x: int) -> int { return x % 2 }

// @Verif requires x == -7
// @Verif ensures result == 1
modulo :: proc(x: int) -> int { return x %% 2 }

// @Verif requires x == -9223372036854775807 - 1
// @Verif ensures result == x
negate :: proc(x: int) -> int { return -x }

// @Verif requires x == -9223372036854775807 - 1
// @Verif ensures result == x
absolute :: proc(x: int) -> int { return abs(x) }

// @Verif requires x == -1
// @Verif ensures result == -1
unsigned :: proc(x: i64) -> int { return int(u64(x)) }

// @Verif requires x == -1
// @Verif ensures result == -1
signed :: proc(x: int) -> i64 { return i64(u64(x)) }

main :: proc() {
	assert(high_bit() == min(int))
	assert(past_high() == 0)
	assert(divide(-7) == -3)
	assert(remainder(-7) == -1)
	assert(modulo(-7) == 1)
	assert(negate(min(int)) == min(int))
	assert(absolute(min(int)) == min(int))
	assert(unsigned(-1) == -1)
	assert(signed(-1) == -1)
}
