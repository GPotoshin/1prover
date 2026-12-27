package wrong

// Found by Astra: max(1, x) took the type of the 1, and 7 %% x or 7 % x could divide by zero without a word.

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

// For constants Odin gives 10 here, and at run time 5.
// @Verif ensures result == 5
clamp_wrong :: proc() -> int { return clamp(0, 10, 5) }

// @Verif requires low == 10 && high == 5
clamp2_wrong :: proc(x, low, high: int) -> int { return clamp(x, low, high) }

// @Verif requires x == min(i32)
smallest_wrong :: proc(x, y: i32) -> i32 { return x / y if y != 0 else 0 }

// @Verif requires y != 0
// @Verif ensures result != 77
in_place_wrong :: proc(x, y: i8) -> i8 { z := x; z %%= y; return z }
