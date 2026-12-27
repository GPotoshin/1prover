package sf

import "core:fmt"

// odin run test/toccata/sf

// A list of the numbers from 1 to n, for the two walks.
upto :: proc(n: int) -> ^List(int) {
	result: ^List(int)
	for i := n; i >= 1; i -= 1 do result = new_clone(List(int){i, result})
	return result
}

main :: proc() {
	for x in 0..=10 {
		for z in -5..=5 {
			x2, z2 := slow_subtraction(x, z)
			assert(x2 == 0 && z2 == z - x)
			ax, az := slow_addition(x, z)
			assert(ax == 0 && az == z + x)
		}
		assert(reduce_to_zero(x) == 0)
		px, py := parity(x)
		assert(px == 0 && (py == 0) == (x % 2 == 0))
		r := sqrt(x)
		assert(r * r <= x && x < (r + 1) * (r + 1))
	}

	// 12! = 479001600, the biggest factorial that stays in an int here.
	y, z := factorial(12)
	assert(y == 479001600 && z == 0)
	fy, fz := factorial(0)
	assert(fy == 1 && fz == 0)

	assert(list_sum(upto(10)) == 55)
	assert(list_sum(nil) == 0)
	assert(list_member(upto(10), 7) == 1 && list_member(upto(10), 11) == 0)

	px, py := parity(7)
	fmt.println(y, list_sum(upto(100)), px, py, sqrt(101))
	assert(px == 7 - 7 && py == 1 && sqrt(101) == 10)
}
