package word_operations

import "base:intrinsics"
import "core:math/bits"

// The length is fixed even for a global whose elements can be overwritten.
limits := [?]u32{30, 170, 1000}
fixed: [5]int

// @Verif ensures result == len(limits) + len(fixed) && result == 8
slots :: proc() -> int { return len(limits) + len(fixed) }

// @Verif ensures result == len(limits)
local_length :: proc(limits: []int) -> int { return len(limits) }

// @Verif ensures result == (y > 0 && x > max(i128) - y || y < 0 && x < min(i128) - y)
addition_overflows :: proc(x, y: i128) -> bool {
	_, overflow := intrinsics.overflow_add(x, y)
	return overflow
}

// @Verif ensures result == (y < 0 && x > max(i128) + y || y > 0 && x < min(i128) + y)
subtraction_overflows :: proc(x, y: i128) -> bool {
	_, overflow := intrinsics.overflow_sub(x, y)
	return overflow
}

// @Verif ensures result == (x < 0)
preserve_sign :: proc(x: i8) -> bool { return i128(x) < 0 }

// @Verif requires x == max(i128)
// @Verif ensures result == 255
low_byte :: proc(x: i128) -> u8 { return u8(x) }

// @Verif ensures result == (x < y)
borrow :: proc(x, y: u8) -> bool {
	_, underflow := intrinsics.overflow_sub(x, y)
	return underflow
}

// @Verif ensures result == x
unsigned_halves :: proc(x: u128) -> u128 {
	hi, lo := u64(x >> 64), u64(x)
	return u128(hi) << 64 | u128(lo)
}

// @Verif ensures result == (x == max(u128))
unsigned_wraps :: proc(x: u128) -> bool { return x + 1 == 0 }

// @Verif ensures result == (u64(1) << distance - 1)
shift_mask :: proc(distance: uint) -> u64 { return u64(1 << distance - 1) }

// Compare the intrinsics with a sum and difference in a wider type.
// @Verif ensures result == u128(1) << distance
wide_shift :: proc(distance: uint) -> u128 { return 1 << distance }

// @Verif ensures result == (u128(1) << distance - 1)
wide_mask :: proc(distance: uint) -> u128 { return u128(1 << distance - 1) }

// @Verif ensures result == (x >> k) & mask
extract :: proc(x, mask: u8, k: uint) -> u8 { return (x & (mask << k)) >> k }

// @Verif requires y != 0
// @Verif ensures result < y
reduced :: proc(x, y: u128) -> u128 { return x % y }

// @Verif ensures result < max(u8)
product_high :: proc(x, y: u8) -> u8 { return u8((u16(x) * u16(y)) >> 8) }

// @Verif ensures result == u64(x)
word_roundtrip :: proc(x: u128) -> u64 { return u64(int(x)) }

// @Verif ensures overflow == (i16(x) * i16(y) < -128 || i16(x) * i16(y) > 127)
// @Verif ensures product == i8(i16(x) * i16(y))
signed_product :: proc(x, y: i8) -> (product: i8, overflow: bool) {
	product, overflow = intrinsics.overflow_mul(x, y)
	return
}

// @Verif ensures overflow == (u16(x) * u16(y) > 255)
// @Verif ensures product == u8(u16(x) * u16(y))
unsigned_product :: proc(x, y: u8) -> (product: u8, overflow: bool) {
	product, overflow = intrinsics.overflow_mul(x, y)
	return
}

main :: proc() {
	assert(word_roundtrip(max(u128)) == max(u64))
	for x in 0..<256 do for y in 0..<256 {
		product, overflow := unsigned_product(u8(x), u8(y))
		assert(product == u8(x*y) && overflow == (x*y > 255))
		assert(int(product_high(u8(x), u8(y))) == (x * y) / 256)
	}
	for x in 0..<256 do for mask in 0..<256 do for k in uint(0)..=9 {
		assert(extract(u8(x), u8(mask), k) == (u8(x) >> k) & u8(mask))
	}
	assert(reduced(max(u128), 7) == 3)
	for k in uint(0)..=130 {
		assert(wide_shift(k) == u128(1) << k)
		assert(wide_mask(k) == u128(1) << k - 1)
	}
	assert(unsigned_halves(max(u128)) == max(u128))
	assert(unsigned_wraps(max(u128)) && !unsigned_wraps(1 << 127))
	for k in uint(0)..=130 do assert(shift_mask(k) == u64(1) << k - 1)
	limits[0] = 0
	assert(slots() == 8 && local_length(nil) == 0)
	assert(addition_overflows(max(i128), 1))
	assert(addition_overflows(min(i128), -1))
	assert(!addition_overflows(min(i128), max(i128)))
	assert(subtraction_overflows(min(i128), 1))
	assert(subtraction_overflows(max(i128), -1))
	assert(!subtraction_overflows(min(i128), min(i128)))
	assert(low_byte(max(i128)) == 255 && preserve_sign(-1))
	for x in -128..=127 {
		for y in -128..=127 {
			product, overflow := signed_product(i8(x), i8(y))
			assert(product == i8(x*y) && overflow == (x*y < -128 || x*y > 127))
			a, ca := intrinsics.overflow_add(i8(x), i8(y))
			d, cd := intrinsics.overflow_sub(i8(x), i8(y))
			assert(ca == (x+y < -128 || x+y > 127) && a == i8(x+y))
			assert(cd == (x-y < -128 || x-y > 127) && d == i8(x-y))
			assert(borrow(u8(x), u8(y)) == (u8(x) < u8(y)))
		}
	}
	words := []u64{0, 1, 2, 1 << 63, max(u64)-1, max(u64)}
	for x in words do for y in words do for carry in 0..=1 {
		s, c := bits.add_u64(x, y, u64(carry))
		d, b := bits.sub_u64(x, y, u64(carry))
		assert(i128(s) + (i128(c) << 64) == i128(x) + i128(y) + i128(carry))
		assert(i128(d) - (i128(b) << 64) == i128(x) - i128(y) - i128(carry))
	}
}
