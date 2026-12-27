package all_distinct

// Are all of them different? They are known to be less than m, so it's enough to look at each of them once.
/* @Verif
requires m >= 0 && forall i in 0..<len(a) :: 0 <= a[i] && a[i] < m
ensures result == (forall i in 0..<len(a), j in 0..<i :: a[i] != a[j])
*/
all_distinct :: proc(a: []int, m: int) -> bool {
	seen := make([]bool, m)
	// @Verif invariant forall x in 0..<m :: seen[x] == (exists i in 0..<k :: a[i] == x)
	for x, k in a {
		if seen[x] do return false
		seen[x] = true
	}
	return true
}
