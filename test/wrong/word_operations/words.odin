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
// @Verif ensures result == (x >> k) & mask
unequal_shifts_wrong :: proc(x, mask: u8, k: uint) -> u8 { return (x & (mask << (k+1))) >> k }

// @Verif ensures result == (x >> k) & mask
signed_shift_wrong :: proc(x, mask: i8, k: uint) -> i8 { return (x & (mask << k)) >> k }

// @Verif requires y != 0 && z != 0
// @Verif ensures result < z
other_divisor_wrong :: proc(x, y, z: u128) -> u128 { return x % y }

// @Verif ensures result < 254
product_high_wrong :: proc(x, y: u8) -> u8 { return u8((u16(x) * u16(y)) >> 8) }

// @Verif requires x == max(u128)
// @Verif ensures result == u128(x)
signed_middle_wrong :: proc(x: u128) -> u128 { return u128(u64(int(x))) }

// @Verif ensures result == (i16(x) * i16(y) <= -128 || i16(x) * i16(y) > 127)
signed_product_overflows_wrong :: proc(x, y: i8) -> bool {
	_, overflow := intrinsics.overflow_mul(x, y)
	return overflow
}

// @Verif ensures result == (u16(x) * u16(y) >= 255)
unsigned_product_overflows_wrong :: proc(x, y: u8) -> bool {
	_, overflow := intrinsics.overflow_mul(x, y)
	return overflow
}

main :: proc() {
	assert(!signed_product_overflows_wrong(-128, 1))
	assert(!unsigned_product_overflows_wrong(15, 17))
	assert(product_high_wrong(255, 255) == 254)
	assert(signed_middle_wrong(max(u128)) == u128(max(u64)))
	assert(unequal_shifts_wrong(1, 1, 0) != 1)
	assert(signed_shift_wrong(-128, 64, 1) != 64)
	assert(other_divisor_wrong(6, 7, 5) >= 5)
	assert(cast_shift_wrong(64) == 1 << 64 && returned_shift_wrong(64) == 1 << 64 && cast_mask_wrong(64) == 1 << 64)
	assert(unsigned_wrap_wrong(max(u128)) == 0 && mask_wrong(64) == max(u64))
	assert(shadow_wrong(nil) == 0 && global_wrong() == 3)
	assert(negative_overflow_wrong(min(i128)) && subtract_min_wrong(0))
	assert(narrow_wrong(max(i128)) == 255 && carry_wrong(max(u64)))
}
