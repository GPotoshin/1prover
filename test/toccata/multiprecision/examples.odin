package multiprecision

import "core:fmt"

// Whole numbers of any size as slices of u64, the smallest limb first. The run adds, subtracts,
// multiplies and divides numbers of two limbs, and checks every answer against the same number
// written out as a u128.
// odin run test/toccata/multiprecision
main :: proc() {
	// what the limbs stand for, which is what the clauses call value(a, len(a))
	as_u128 :: proc(a: []u64) -> u128 {
		number: u128
		#reverse for x in a do number = number << 64 | u128(x)
		return number
	}

	a := []u64{5, 1} // 2^64 + 5
	b := []u64{3, 0} // 3
	assert(as_u128(a) == (u128(1) << 64) + 5)

	// adding, and what doesn't fit in the number of limbs goes into the carry
	sum := make([]u64, 2)
	assert(add(sum, a, b) == 0 && as_u128(sum) == as_u128(a) + as_u128(b))
	fmt.println("a + b =", sum, "=", as_u128(sum))
	all_ones := []u64{max(u64), max(u64)}
	one := []u64{1, 0}
	assert(add(sum, all_ones, one) == 1 && sum[0] == 0 && sum[1] == 0) // 2^128 back to 0

	// subtracting, and the borrow out of the top
	difference := make([]u64, 2)
	assert(sub(difference, a, b) == 0 && as_u128(difference) == as_u128(a) - as_u128(b))
	fmt.println("a - b =", difference, "=", as_u128(difference))
	assert(sub(difference, b, a) == 1) // 3 - (2^64 + 5) doesn't fit, so there is a borrow

	// multiplying: the answer needs as many limbs as both of them together
	product := make([]u64, 4)
	mul(product, a, b)
	fmt.println("a * b =", product, "=", as_u128(product))
	assert(as_u128(product) == as_u128(a) * as_u128(b))
	largest := make([]u64, 2)
	mul(largest, []u64{max(u64)}, []u64{max(u64)})
	assert(as_u128(largest) == u128(max(u64)) * u128(max(u64)))

	// dividing by one limb, and the rest of it
	quotient := make([]u64, 2)
	rest := div_limb(quotient, a, 3)
	fmt.println("a / 3 =", quotient, "rest", rest)
	assert(as_u128(quotient) == as_u128(a) / 3 && u128(rest) == as_u128(a) % 3)

	// how much of a slice is a number, whether there is one at all, and which is larger
	assert(needed_limbs([]u64{0, 0, 4, 0}) == 3 && needed_limbs([]u64{0, 0}) == 0)
	assert(is_not_zero([]u64{0, 7}) != 0 && is_not_zero([]u64{0, 0}) == 0)
	assert(compare(a, b) > 0 && compare(b, a) < 0 && compare(a, a) == 0)
}
