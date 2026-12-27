package algo64

import "core:fmt"
import "core:math/rand"
import "core:slice"

// odin run test/toccata/algo64
// The runtime checks of the clauses of quicksort and qs, which are not part of the verified contract, and the Why3 main:
// the seed is fixed, so the run is the same every time.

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

// Check one run of quicksort on the part [m, n] against its contract.
check_quicksort :: proc(a: []int, m, n: int) {
	old_a := slice.clone(a)
	defer delete(old_a)
	quicksort(a, m, n)
	assert(permut_sub_holds(old_a, a, m, n))
	assert(slice.is_sorted(a[m:n + 1]))
}

// Check one run of qs against its contract and against sorting a copy.
check_qs :: proc(a: []int) {
	old_a := slice.clone(a)
	defer delete(old_a)
	qs(a)
	assert(slice.is_sorted(a))
	assert(same_elements(old_a, a))
	sorted := slice.clone(old_a)
	defer delete(sorted)
	slice.sort(sorted)
	assert(slice.equal(a, sorted))
}

main :: proc() {
	rand.reset_u64(0xA164)

	// The largest n the random contract allows: n + 1 must not overflow. n = max(int) itself is excluded.
	assert(random(max(int) - 1, max(int) - 1) == max(int) - 1)

	// Concrete examples and edge cases for the whole slice.
	check_qs([]int{})
	check_qs([]int{1})
	check_qs([]int{2, 1})
	check_qs([]int{1, 2})
	check_qs([]int{5, 5, 5, 5})
	check_qs([]int{3, 1, 2})
	check_qs([]int{1, 2, 3, 4, 5})
	check_qs([]int{5, 4, 3, 2, 1})
	check_qs([]int{4, 2, 4, 2, 4})
	check_qs([]int{-3, 5, -1, 0, -7})

	// Parts, including a single element (m == n) and parts that touch the ends.
	check_quicksort([]int{9, 3, 1, 2, 8}, 1, 3)
	check_quicksort([]int{9, 3, 1, 2, 8}, 2, 2)
	check_quicksort([]int{9, 3, 1, 2, 8}, 0, 0)
	check_quicksort([]int{9, 3, 1, 2, 8}, 4, 4)
	check_quicksort([]int{7, 6, 2, 1}, 2, 3)

	// Random arrays, whole.
	for _ in 0..<500 {
		length := rand.int_range(0, 13)
		b := make([]int, length)
		defer delete(b)
		for &v in b do v = rand.int_range(-20, 21)
		check_qs(b)
	}

	// Random arrays, random parts.
	for _ in 0..<500 {
		length := rand.int_range(1, 13)
		b := make([]int, length)
		defer delete(b)
		for &v in b do v = rand.int_range(-20, 21)
		lo := rand.int_range(0, length)
		hi := rand.int_range(lo, length)
		check_quicksort(b, lo, hi)
	}

	fmt.println("ok")
}
