package remove_duplicate

// Remove duplicate elements in an array, in-place (Why3 gallery, examples/remove_duplicate.mlw). The original walks the
// array, asks whether the value already stands in the part written so far, and copies it to the front when it does not. The
// look-up is the recursive `test_appears` of the original, written as a loop here.

/* @Verif
appears :: pred(v: int, a: []int, s: int) -> bool { exists i in 0..<s :: a[i] == v }
nodup :: pred(a: []int, s: int) -> bool { forall i in 0..<s, j in 0..<i :: a[i] != a[j] }
*/

/* @Verif
requires 0 <= s && s <= len(a)
ensures result == appears(v, a, s)
*/
appears_at :: proc(v: int, a: []int, s: int) -> bool {
	/* @Verif
	invariant forall j in 0..<i :: a[j] != v
	*/
	for i := 0; i < s; i += 1 {
		if a[i] == v do return true
	}
	return false
}

/* @Verif
ensures 0 <= result && result <= len(a)
ensures nodup(a, result)
ensures forall v: int :: appears(v, a, result) == appears(v, old(a), len(old(a)))
ensures forall j in result..<len(a) :: a[j] == old(a)[j]
*/
remove_duplicate :: proc(a: []int) -> int {
	n := len(a)
	r := 0
	/* @Verif
	invariant 0 <= r && r <= i
	invariant nodup(a, r)
	invariant forall v: int :: appears(v, a, r) ==> appears(v, old(a), n)
	invariant forall v: int :: appears(v, old(a), i) ==> appears(v, a, r)
	invariant forall j in i..<n :: a[j] == old(a)[j]
	*/
	for i := 0; i < n; i += 1 {
		if !appears_at(a[i], a, r) {
			a[r] = a[i]
			r += 1
		}
	}
	return r
}
