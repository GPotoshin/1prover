package algo63

import "core:fmt"
import "core:math/rand"
import "core:slice"

// odin run test/toccata/algo63
// The runtime checks of the clauses of partition, which are not part of the verified contract, and the Why3 main: the
// seed is fixed, so the run is the same every time.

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

// Check one run of partition against its whole contract.
check_partition :: proc(a: []int, m, n: int) {
	old_a := slice.clone(a)
	defer delete(old_a)
	i, j := partition(a, m, n)
	assert(m <= j && j < i && i <= n)
	assert(permut_sub_holds(old_a, a, m, n))
	// The ensures clause: nothing before i is greater than anything after j.
	for r in m..<i do for s in j + 1..=n do assert(a[r] <= a[s])
	// The Why3 postcondition with the pivot x, which the clause above says the same as.
	if j + 1 < i {
		x := a[j + 1]
		for r in m..=j do assert(a[r] <= x)
		for r in j + 1..<i do assert(a[r] == x)
		for r in i..=n do assert(x <= a[r])
	} else {
		// The middle is empty: some x between the two parts must exist.
		largest_left := a[m]
		for r in m..=j do largest_left = max(largest_left, a[r])
		smallest_right := a[i]
		for r in i..=n do smallest_right = min(smallest_right, a[r])
		assert(largest_left <= smallest_right)
	}
}

main :: proc() {
	rand.reset_u64(0xA163)

	// random stays in [m, n], also for m == n and negative bounds.
	assert(random(3, 3) == 3)
	// The largest n the contract allows: n + 1 must not overflow. n = max(int) itself is excluded.
	assert(random(max(int) - 1, max(int) - 1) == max(int) - 1)
	for _ in 0..<1000 {
		lo := rand.int_range(-50, 50)
		hi := lo + rand.int_range(0, 50)
		r := random(lo, hi)
		assert(lo <= r && r <= hi)
	}

	// exchange swaps exactly the two elements and nothing else.
	{
		a := []int{1, 2, 3, 4}
		exchange(a, 0, 3)
		assert(slice.equal(a, []int{4, 2, 3, 1}))
		exchange(a, 1, 1)
		assert(slice.equal(a, []int{4, 2, 3, 1}))
	}

	// Concrete examples and edge cases.
	check_partition([]int{1, 2}, 0, 1)
	check_partition([]int{2, 1}, 0, 1)
	check_partition([]int{5, 5, 5, 5}, 0, 3)
	check_partition([]int{3, 1, 2}, 0, 2)
	check_partition([]int{1, 2, 3, 4, 5}, 0, 4)
	check_partition([]int{5, 4, 3, 2, 1}, 0, 4)
	check_partition([]int{4, 2, 4, 2, 4}, 0, 4)
	check_partition([]int{-3, 5, -1, 0, -7}, 0, 4)
	check_partition([]int{9, 3, 1, 2, 8}, 1, 3) // a part in the middle, the rest must not move
	check_partition([]int{7, 6, 2, 1}, 2, 3)    // a part at the end

	// Random arrays and random parts.
	for _ in 0..<2000 {
		length := rand.int_range(2, 13)
		b := make([]int, length)
		defer delete(b)
		for &v in b do v = rand.int_range(-20, 21)
		lo := rand.int_range(0, length - 1)
		hi := rand.int_range(lo + 1, length)
		check_partition(b, lo, hi)
	}

	fmt.println("ok")
}
