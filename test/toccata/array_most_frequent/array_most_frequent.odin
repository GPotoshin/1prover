package array_most_frequent

// The value that occurs most often in a sorted array: runs of equal values are counted as they come.

/* @Verif
requires len(a) > 0
requires is_sorted(a)
ensures count_equal(a, result, 0, len(a)) > 0
ensures forall x: Zahl :: count_equal(a, x, 0, len(a)) <= count_equal(a, result, 0, len(a))
*/
most_frequent :: proc(a: []int) -> (result: int) {
	r, c, m := a[0], 1, 1
	/* @Verif
	invariant 1 <= c && c <= m && m <= i
	invariant r <= a[i - 1]
	invariant forall x: Zahl :: a[i - 1] < x ==> count_equal(a, x, 0, i) == 0
	invariant c == count_equal(a, a[i - 1], 0, i)
	invariant m == count_equal(a, r, 0, i)
	invariant forall x: Zahl :: count_equal(a, x, 0, i) <= m
	*/
	for i := 1; i < len(a); i += 1 {
		if a[i] == a[i - 1] {
			c += 1
			if c > m {
				m = c
				r = a[i]
			}
		} else {
			c = 1
		}
	}
	return r
}
