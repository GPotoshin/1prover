package operators

// Swapping the arguments must preserve the type of the result, too.
// @Verif requires x == 255
// @Verif ensures result == 256
max_literal_wrong :: proc(x: u8) -> int {
	y := max(1, x)
	return int(y + 1)
}

// @Verif requires x == 255
// @Verif ensures result == 256
max_typed_wrong :: proc(x: u8) -> int {
	y := max(x, 1)
	return int(y + 1)
}

// @Verif requires x == 255
// @Verif ensures result == 256
min_literal_wrong :: proc(x: u8) -> int {
	y := min(255, x)
	return int(y + 1)
}

// @Verif requires x == 255
// @Verif ensures result == 0
max_wrapped :: proc(x: u8) -> int {
	y := max(1, x)
	return int(y + 1)
}

// @Verif requires x == 255
// @Verif ensures result == 256
max_widened :: proc(x: u8) -> int {
	y := max(1, x)
	return int(y) + 1
}

// The return is trivial. Each operation still needs a nonzero divisor.
// @Verif ensures result == 0
floor_wrong :: proc(x: int) -> int { a := 7 %% x; return a - a }

// @Verif ensures result == 0
remainder_wrong :: proc(x: int) -> int { a := 7 % x; return a - a }

// @Verif ensures result == 0
literal_wrong :: proc(x: i32) -> i32 { a := 7 % x; return a - a }

// @Verif ensures result == 0
typed_wrong :: proc(x: i32) -> i32 { a := i32(7) % x; return a - a }

// @Verif requires x != 0
// @Verif ensures result == 0
guarded :: proc(x: int) -> int { a := 7 %% x; return a - a }

main :: proc() {
	// Exercise all bytes in the original code, including inputs outside the proof's narrow requires.
	for i in 0..<256 {
		x := u8(i)
		assert(max_literal_wrong(x) == max_typed_wrong(x))
		assert(max_wrapped(x) == (max(1, i) + 1) % 256)
		assert(max_widened(x) == max(1, i) + 1)
		assert(min_literal_wrong(x) == (i + 1) % 256)
	}
	assert(max_literal_wrong(255) == 0 && min_literal_wrong(255) == 0)
	// Leave zero to odin-prover's instrumented runner. Never divide by zero in this program.
	for i in -128..=127 {
		if i == 0 do continue
		assert(floor_wrong(i) == 0 && remainder_wrong(i) == 0 && guarded(i) == 0)
		assert(literal_wrong(i32(i)) == 0 && typed_wrong(i32(i)) == 0)
	}
}
