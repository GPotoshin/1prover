package algo65

import "core:fmt"
import "core:math/rand"
import "core:slice"

// odin run test/toccata/algo65
// The runtime checks of the clauses of find, which are not part of the verified contract, and the Why3 main: the seed is
// fixed, so the run is the same every time.

// true when a and b hold the same elements with the same counts
same_elements :: proc(a, b: []int) -> bool {
	if len(a) != len(b) do return false
	ca := slice.clone(a)
	defer delete(ca)
	cb := slice.clone(b)
	defer delete(cb)
	slice.sort(ca)
	slice.sort(cb)
	return slice.equal(ca, cb)
}

// The is_permutation(old(a), a, m, n + 1) clause, checked at runtime: the part [m, n] has the same
// elements as before, and nothing outside of it moved.
permut_sub_holds :: proc(old_a, a: []int, m, n: int) -> bool {
	if !same_elements(old_a[m:n + 1], a[m:n + 1]) do return false
	for k in 0..<m do if a[k] != old_a[k] do return false
	for k in n + 1..<len(a) do if a[k] != old_a[k] do return false
	return true
}

// Check one run of find against its contract and against sorting the part.
check_find :: proc(a: []int, m, n, k: int) {
	old_a := slice.clone(a)
	defer delete(old_a)
	find(a, m, n, k)
	assert(permut_sub_holds(old_a, a, m, n))
	for r in m..=k do assert(a[r] <= a[k])
	for r in k..=n do assert(a[k] <= a[r])
	// The intent: a[k] is exactly what sorting the part would put at k.
	sorted := slice.clone(old_a[m:n + 1])
	defer delete(sorted)
	slice.sort(sorted)
	assert(a[k] == sorted[k - m])
}

main :: proc() {
	rand.reset_u64(0xA165)

	// The largest n the random contract allows: n + 1 must not overflow. n = max(int) itself is excluded.
	assert(random(max(int) - 1, max(int) - 1) == max(int) - 1)

	// Concrete examples and edge cases.
	check_find([]int{1}, 0, 0, 0)        // one element, m == n == k
	check_find([]int{2, 1}, 0, 1, 0)     // k == m
	check_find([]int{2, 1}, 0, 1, 1)     // k == n
	check_find([]int{5, 5, 5}, 0, 2, 1)  // all equal
	check_find([]int{3, 1, 2}, 0, 2, 0)
	check_find([]int{3, 1, 2}, 0, 2, 1)
	check_find([]int{3, 1, 2}, 0, 2, 2)
	check_find([]int{1, 2, 3, 4, 5}, 0, 4, 2)
	check_find([]int{5, 4, 3, 2, 1}, 0, 4, 2)
	check_find([]int{4, 2, 4, 2, 4}, 0, 4, 3)
	check_find([]int{-3, 5, -1, 0, -7}, 0, 4, 4)
	check_find([]int{9, 3, 1, 2, 8}, 1, 3, 2) // a part in the middle, the rest must not move

	// Random arrays, every k of random parts.
	for _ in 0..<300 {
		length := rand.int_range(1, 13)
		b := make([]int, length)
		defer delete(b)
		for &v in b do v = rand.int_range(-20, 21)
		lo := rand.int_range(0, length)
		hi := rand.int_range(lo, length)
		for k in lo..=hi {
			c := slice.clone(b)
			check_find(c, lo, hi, k)
			delete(c)
		}
	}

	fmt.println("ok")
}
