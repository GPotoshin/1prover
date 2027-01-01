package mex

// The minimum excludant of an array: the smallest non-negative number that is not in it.

/* @Verif
mem :: pred(x: int, a: []int) -> bool { exists i in 0..<len(a) :: a[i] == x }

// How many values are already at their own index.
placed_count :: func(a: []int, n: Zahl) -> Nat {
	0 if n <= 0 else (1 if a[n - 1] == n - 1 else 0) + placed_count(a, n - 1)
}

placed_bound :: lemma(a: []int, n: Zahl) {
	requires 0 <= n && n <= len(a)
	ensures placed_count(a, n) <= n
	decreases n
}
place :: lemma(a, b: []int, i, x, n: Zahl) {
	requires 0 <= i && i < len(a) && 0 <= x && x < len(a) && a[i] == x && a[x] != x
	requires 0 <= n && n <= len(a) && is_swapped(a, b, i, x)
	decreases n
	ensures placed_count(b, n) == placed_count(a, n) + (1 if x < n else 0) + (1 if i < n && a[x] == i else 0)
}
marked :: lemma(a: []bool, n: Zahl, b: bool) {
	requires 0 <= n && n <= len(a)
	requires forall i in 0..<n :: a[i] == b
	decreases n
	ensures count_equal(a, true, 0, n) == (n if b else 0)
}
*/

// Marking what is there, in an array indexed by the values. Why3 keeps the position of each marked value in a ghost
// function; here it is an array of its own, so that the invariants can speak about it.

/* @Verif
ensures 0 <= result && result <= len(a)
ensures !mem(result, a)
ensures forall x in 0..<result :: mem(x, a)
*/
mex :: proc(a: []int) -> int {
	n := len(a)
	used := make([]bool, n)
	defer delete(used)
	idx := make([]int, n)
	defer delete(idx)
	// @Verif use marked(used, n, false)
	/* @Verif
	invariant count_equal(used, true, 0, n) <= i
	invariant count_equal(used, true, 0, n) == i ==> forall j in 0..<i :: a[j] != n
	invariant forall x in 0..<n :: used[x] ==> mem(x, a) && 0 <= idx[x] && idx[x] < n && a[idx[x]] == x
	invariant forall j in 0..<i :: 0 <= a[j] && a[j] < n ==> used[a[j]] && 0 <= idx[a[j]] && idx[a[j]] < n
	*/
	for i in 0..<n {
		x := a[i]
		if 0 <= x && x < n {
			used[x] = true
			idx[x] = i
		}
	}
	r := 0
	// @Verif invariant 0 <= r && r <= n
	// @Verif invariant forall j in 0..<r :: used[j]
	for r < n && used[r] {
		r += 1
	}
	if r == n {
		// @Verif use marked(used, n, true)
		return n
	}
	return r
}

// The same, moving the values to their own place in the array itself, then taking the first place whose value is not the
// index.

/* @Verif
ensures 0 <= result && result <= len(a)
ensures !mem(result, old(a))
ensures forall x in 0..<result :: mem(x, old(a))
ensures is_permutation(old(a), a)
*/
mex_in_place :: proc(a: []int) -> int {
	n := len(a)
	i := 0
	/* @Verif
	invariant 0 <= i && i <= n
	invariant is_permutation(old(a), a)
	invariant forall j in 0..<i :: 0 <= a[j] && a[j] < n ==> a[a[j]] == a[j]
	decreases n - i + n - placed_count(a, n)
	*/
	for i < n {
		// @Verif use placed_bound(a, n)
		// @Verif label Before
		x := a[i]
		if x < 0 || x >= n || a[x] == x {
			i += 1
		} else if x < i {
			a[i], a[x] = a[x], a[i]
			// @Verif use place(at(a, Before), a, i, x, n)
			i += 1
		} else {
			a[i], a[x] = a[x], a[i]
			// @Verif use place(at(a, Before), a, i, x, n)
		}
	}
	/* @Verif
	invariant forall j in 0..<i :: a[j] == j
	*/
	for i in 0..<n {
		if a[i] != i do return i
	}
	return n
}
