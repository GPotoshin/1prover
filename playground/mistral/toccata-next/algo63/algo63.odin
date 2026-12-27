package algo63

import "core:fmt"
import "core:math/rand"
import "core:slice"

/*
Algorithm 63 by C. A. R. Hoare, Communications of the ACM, volume 4, issue 7 (July 1961), pages 321-322.
Partition a[m..n] around a pivot x = a[f] with a random f in [m, n]: afterwards nothing before i is
greater than anything after j, so everything between j and i equals the pivot. From the Toccata gallery,
algo63; Why3 source examples/algo63.mlw (module Algo63).
*/

// Swap a[i] and a[j]. The Why3 original also takes ghost m, n to state permut_sub over [m, n]; that
// follows from the swap itself, so the ghost arguments are left out and the body is read directly.
exchange :: proc(a: []int, i, j: int) {
	a[i], a[j] = a[j], a[i]
}

// A random index in [m, n], like the val random of the Why3 source. The requires says what the
// implementation needs: m <= n so that the range is not empty, and n < max(int) so that n + 1 does
// not overflow (at n = max(int) the old contract was wrong, odin-prover found the counterexample).
/* @Verif
requires m <= n && n < max(int)
ensures m <= result && result <= n
*/
random :: proc(m, n: int) -> int {
	return rand.int_range(m, n + 1)
}

// Partition a[m..n] around the pivot x = a[f]. The Why3 source splits this into partition_ (the pivot
// as a ghost ref, i and j as refs, a recursive up_down) and partition (which hides the ghost); Odin has
// no ghost refs, so one procedure with named results does both, and the recursion of up_down is the
// for loop with break, which is the same iteration. The last ensures says the same as the Why3
// postcondition exists x :: (everything up to j <= x) && (everything between j and i == x) &&
// (everything from i >= x): with m <= j < i <= n, nothing before i being greater than nothing after j
// forces the middle to one value and bounds it by the two outer parts.
/* @Verif
requires 0 <= m && m < n && n < len(a)
ensures m <= j && j < i && i <= n
ensures is_permutation(old(a), a, m, n + 1)
ensures forall r in m..<i, s in j + 1..=n :: a[r] <= a[s]
*/
partition :: proc(a: []int, m, n: int) -> (i, j: int) {
	f := random(m, n)
	x := a[f]
	i, j = m, n
	for {
		for i < n && a[i] <= x do i += 1
		for m < j && a[j] >= x do j -= 1
		if i >= j do break
		exchange(a, i, j)
		i += 1
		j -= 1
	}
	// Put the pivot into the middle: the scans only swap elements > x with elements < x, so a[f] still
	// holds x and f lies outside the middle.
	if i < f {
		exchange(a, i, f)
		i += 1
	} else if f < j {
		exchange(a, f, j)
		j -= 1
	}
	return
}

// Below are runtime checks of the clauses above, not part of the verified contract.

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

// odin run playground/mistral/toccata-next/algo63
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
