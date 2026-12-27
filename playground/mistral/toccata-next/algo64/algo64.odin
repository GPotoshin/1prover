package algo64

import "core:fmt"
import "core:math/rand"
import "core:slice"

/*
Algorithm 64 by C. A. R. Hoare, Communications of the ACM, volume 4, issue 7 (July 1961), pages 321-322:
quicksort. From the Toccata gallery, algo64; Why3 source examples/algo64.mlw (module Algo64). The Why3
source takes partition as a val with its contract; here the partition of algorithm 63 stands in for it,
with the same contract.
*/

// Swap a[i] and a[j]. The Why3 original also takes ghost m, n to state permut_sub over [m, n]; that
// follows from the swap itself, so the ghost arguments are left out and the body is read directly.
exchange :: proc(a: []int, i, j: int) {
	a[i], a[j] = a[j], a[i]
}

// A random index in [m, n], like the val random of algorithm 63. The requires says what the
// implementation needs: m <= n so that the range is not empty, and n < max(int) so that n + 1 does
// not overflow (at n = max(int) the old contract was wrong, odin-prover found the counterexample).
/* @Verif
requires m <= n && n < max(int)
ensures m <= result && result <= n
*/
random :: proc(m, n: int) -> int {
	return rand.int_range(m, n + 1)
}

// Partition a[m..n] around the pivot x = a[f]; the same procedure and contract as in algo63. The last
// ensures says the same as the Why3 postcondition exists x :: (everything up to j <= x) && (everything
// between j and i == x) && (everything from i >= x).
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

// Quicksort on a[m..n]: partition, then sort both parts. The Why3 variant is n - m, which both calls
// make smaller (j < n and m < i), so no decreases clause is written.
/* @Verif
requires 0 <= m && m <= n && n < len(a)
ensures is_permutation(old(a), a, m, n + 1)
ensures is_sorted(a, m, n + 1)
*/
quicksort :: proc(a: []int, m, n: int) {
	if m >= n do return
	i, j := partition(a, m, n)
	quicksort(a, m, j)
	quicksort(a, i, n)
}

// Sort the whole slice, like the qs of the Why3 source.
/* @Verif
ensures is_permutation(old(a), a)
ensures is_sorted(a)
*/
qs :: proc(a: []int) {
	if len(a) > 0 do quicksort(a, 0, len(a) - 1)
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

// odin run playground/mistral/toccata-next/algo64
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
