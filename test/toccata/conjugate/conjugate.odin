package conjugate

/*
7 = 3 + 2 + 2 + 1 is a partition of 7. Read by columns it is another one, 4 + 3 + 1:

	    4 3 1
	3   * * *
	2   * *
	2   * *
	1   *
*/

/* @Verif
is_partition :: pred(a: []int) -> bool { len(a) > 0 && is_sorted_down(a) && a[len(a) - 1] == 0 }
// So many of them are greater than v.
are_greater :: pred(a: []int, n, v: int) -> bool { 0 <= n && n < len(a) && (forall j in 0..<n :: a[j] > v) && a[n] <= v }
*/

// @Verif requires is_partition(a) && a[0] < max(int)
// @Verif ensures len(result) == a[0] + 1 && forall j in 0..<len(result) :: are_greater(a, result[j], j)
conjugate :: proc(a: []int) -> []int {
	b := make([]int, a[0] + 1)
	n := 0
	// @Verif invariant forall j in a[n]..<len(b) :: are_greater(a, b[j], j)
	for a[n] != 0 {
		edge := a[n]
		n += 1
		for a[n] == edge do n += 1
		for i in a[n]..<edge do b[i] = n
	}
	return b
}
