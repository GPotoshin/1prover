package ff_old_both

// @Verif requires 0 < k && is_disjoint(a, c) && forall f in 0..<k :: c[f] == count_equal(old(a), f, 0, len(a))
// @Verif ensures forall f in 0..<k :: count_equal(a, f, 0, len(a)) == count_equal(old(a), f, 0, len(a))
touch :: proc(a, c: []int, k: int) {
	j := 0
	/* @Verif
	invariant j <= len(a)
	*/
	for i in 0..<len(a) {
		a[j] = 0
		j += 1
	}
	assert(j == len(a))
}
