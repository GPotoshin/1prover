package fibonacci

import "core:fmt"

// Fibonacci numbers four ways: by a loop, by a recursion that carries two of them, by a list of
// what is still to add, and by squaring (logarithm.odin). Then Zeckendorf's sums of Fibonacci
// numbers that are not next to each other (zeckendorf.odin).
// odin run test/toccata/fibonacci
main :: proc() {
	// the numbers the ways have to come to, worked out by adding two at a time
	expected := [13]int{0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144}
	for n in 0 ..= 12 {
		assert(by_loop(n) == expected[n])
		if n <= 7 do assert(by_recursion(n) == expected[n])
		if n <= 8 do assert(by_list(n) == expected[n])
	}
	fmt.println("loop, recursion and list agree on", expected)

	// fast(n) hands back two numbers: the one before n, and the one at n
	for n in 1 ..= 10 {
		before, this := fast(n)
		assert(before == expected[n - 1] && this == expected[n])
	}
	before, this := fast(11)
	fmt.println(before, this)
	assert(before == 55 && this == 89)

	// at 0 there is no before, and both the file and the run say so
	before_0, this_0 := fast(0)
	assert(before_0 == 1 && this_0 == 0)

	// the Fibonacci numbers around a number
	assert(smallest_above(0) == 1 && smallest_above(10) == 13 && smallest_above(144) == 233)
	k, number := greatest_below(100)
	fmt.println(100, k, number)
	assert(k == 11 && number == 89)

	// the sum of numbers that are not next to each other, in one go or a step at a time
	indices :: proc(l: ^List) -> []int {
		result: [dynamic]int
		for p := l; p != nil; p = p.next do append(&result, p.n)
		return result[:]
	}
	for n in ([]int{10, 11, 100}) {
		slow, quick := zeckendorf(n), zeckendorf_fast(n)
		fmt.println(n, indices(slow), indices(quick))
		for l in ([]^List{slow, quick}) {
			total := 0
			for p := l; p != nil; p = p.next {
				total += expected[p.n]
				if p.next != nil do assert(p.n + 2 <= p.next.n)
			}
			assert(total == n)
		}
	}
	assert(zeckendorf(0) == nil && zeckendorf_fast(0) == nil)
}
