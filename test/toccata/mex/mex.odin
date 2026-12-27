package mex

// The minimum excludant of an array: the smallest non-negative number that is not in it.

/* @Verif
mem :: pred(x: int, a: []int) -> bool { exists i in 0..<len(a) :: a[i] == x }

// How many values are already at their own index.
placed_count :: pred(a: []int, n: Zahl) -> Nat {
	0 if n <= 0 else (1 if a[n - 1] == n - 1 else 0) + placed_count(a, n - 1)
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
	/* @Verif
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
	posn := -1
	/* @Verif
	invariant 0 <= r && r <= n
	invariant forall j in 0..<r :: used[j] && 0 <= idx[j] && idx[j] < n
	invariant (0 <= posn && posn < n && a[posn] == n) if posn >= 0 else forall j in 0..<r :: a[j] != n
	*/
	for r < n && used[r] {
		if a[r] == n do posn = r
		r += 1
	}
	// Why3 needs the pigeonhole principle here: r == n together with a value n at posn would put n + 1 values in n places.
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
		x := a[i]
		if x < 0 || x >= n || a[x] == x {
			i += 1
		} else if x < i {
			a[i], a[x] = a[x], a[i]
			i += 1
		} else {
			a[i], a[x] = a[x], a[i]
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
