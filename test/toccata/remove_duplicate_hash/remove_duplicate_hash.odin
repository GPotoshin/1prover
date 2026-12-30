package remove_duplicate_hash

// Removing duplicate elements in an array, using a mutable set (Why3 gallery, examples/remove_duplicate_hash.mlw). The
// original fills a `set.SetImp` with the values of the array, sizes the result from `cardinal`, then fills the result from
// the set. Here a map tracks the filled prefix of a single output buffer in first-occurrence order.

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
	// Append a value at its first occurrence, then expose only the filled prefix.
	seen := make(map[int]bool)
	defer delete(seen)
	r := make([]int, n)
	j := 0
	/* @Verif
	invariant 0 <= j && j <= i
	invariant nodup(r, j)
	invariant forall v: int :: (v in seen) == appears(v, r, j)
	invariant forall v: int :: appears(v, r, j) == appears(v, a, i)
	*/
	for i in 0..<n {
		if !(a[i] in seen) {
			// @Verif assert !appears(a[i], r, j)
			seen[a[i]] = true
			r[j] = a[i]
			j += 1
		}
	}
	return r[:j]
}
