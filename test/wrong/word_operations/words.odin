package wrong_words

import "base:intrinsics"

limits := [?]u32{30, 170, 1000}

// @Verif ensures result == 3
shadow_wrong :: proc(limits: []int) -> int { return len(limits) }

// @Verif ensures result == 2
global_wrong :: proc() -> int { return len(limits) }

// @Verif requires x == min(i128)
// @Verif ensures !result
negative_overflow_wrong :: proc(x: i128) -> bool {
	_, overflow := intrinsics.overflow_add(x, -1)
	return overflow
}

// @Verif requires x == 0
// @Verif ensures !result
subtract_min_wrong :: proc(x: i128) -> bool {
	_, overflow := intrinsics.overflow_sub(x, min(i128))
	return overflow
}

// @Verif requires x == max(i128)
// @Verif ensures result == 0
narrow_wrong :: proc(x: i128) -> u8 { return u8(x) }

// @Verif requires x == max(u64)
// @Verif ensures !result
carry_wrong :: proc(x: u64) -> bool {
	_, carry := intrinsics.overflow_add(x, 1)
	return carry
}

// @Verif requires x == max(u128)
// @Verif ensures result > x
unsigned_wrap_wrong :: proc(x: u128) -> u128 { return x + 1 }

// @Verif requires n == 64
// @Verif ensures result == 0
mask_wrong :: proc(n: uint) -> u64 { return u64(1 << n - 1) }


// @Verif requires n == 64
// @Verif ensures result == 0
cast_shift_wrong :: proc(n: uint) -> u128 { return u128(1 << n) }
// @Verif requires n == 64
// @Verif ensures result == 0
returned_shift_wrong :: proc(n: uint) -> u128 { return 1 << n }
// @Verif requires n == 64
// @Verif ensures result == 0
cast_mask_wrong :: proc(n: uint) -> u128 { return u128(1 << n - 1) + 1 }
main :: proc() {
	assert(cast_shift_wrong(64) == 1 << 64 && returned_shift_wrong(64) == 1 << 64 && cast_mask_wrong(64) == 1 << 64)
	assert(unsigned_wrap_wrong(max(u128)) == 0 && mask_wrong(64) == max(u64))
	assert(shadow_wrong(nil) == 0 && global_wrong() == 3)
	assert(negative_overflow_wrong(min(i128)) && subtract_min_wrong(0))
	assert(narrow_wrong(max(i128)) == 255 && carry_wrong(max(u64)))
}
