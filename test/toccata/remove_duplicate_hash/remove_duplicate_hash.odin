package remove_duplicate_hash

// Removing duplicate elements in an array, using a mutable set (Why3 gallery, examples/remove_duplicate_hash.mlw). The
// original fills a `set.SetImp` with the values of the array, sizes the result from `cardinal`, then fills the result from
// the set. Odin has no set type, so the set is a `map[int]bool` and its cardinal is counted as it is filled.

/* @Verif
appears :: pred(v: int, a: []int, s: int) -> bool { exists i in 0..<s :: a[i] == v }
nodup :: pred(a: []int, s: int) -> bool { forall i in 0..<s, j in 0..<i :: a[i] != a[j] }
*/

/* @Verif
requires 1 <= len(a)
ensures len(result) <= len(a)
ensures nodup(result, len(result))
ensures forall x: int :: appears(x, result, len(result)) == appears(x, a, len(a))
*/
remove_duplicate :: proc(a: []int) -> []int {
	n := len(a)
	// first pass: the set of the values of a, and how many there are
	seen := make(map[int]bool)
	card := 0
	/* @Verif
	invariant 0 <= card && card <= i
	*/
	for i := 0; i < n; i += 1 {
		if !(a[i] in seen) {
			seen[a[i]] = true
			card += 1
		}
	}

	// second pass: the values of the set, in the order they first show up in a. The original clears its set and fills it
	// again; a second map says the same.
	r := make([]int, card)
	seen2 := make(map[int]bool)
	j := 0
	/* @Verif
	invariant 0 <= j && j <= card
	invariant j <= i
	invariant nodup(r, j)
	*/
	for i := 0; i < n; i += 1 {
		if !(a[i] in seen2) {
			seen2[a[i]] = true
			r[j] = a[i]
			j += 1
		}
	}
	return r
}
