package test

/* @Verif
requires 0 <= i && i < len(a)
requires 0 <= j && j < len(a)
ensures a[i] == old(a[j]) && a[j] == old(a[i])
ensures forall k in 0..<len(a) :: k != i && k != j ==> a[k] == old(a[k])
ensures is_permutation(old(a), a)
*/
swap :: proc(a: []int, i, j: int) {
	v := a[i]
	a[i] = a[j]
	a[j] = v
}

/* @Verif
ensures forall k1 in 0..<len(a), k2 in k1..<len(a) :: a[k1] <= a[k2]
ensures is_permutation(old(a), a)
*/
selection_sort :: proc(a: []int) {
	/* @Verif
	invariant forall k1 in 0..<i, k2 in i..<len(a) :: a[k1] <= a[k2]
	*/
	for i := 0; i < len(a); i += 1 {
		lowest := i

		/* @Verif
		invariant i <= lowest && lowest < j
		invariant forall k in i..<j :: a[lowest] <= a[k]
		*/
		for j := i + 1; j < len(a); j += 1 {
			if a[j] < a[lowest] {
				lowest = j
			}
		}

		if lowest != i {
			swap(a, lowest, i)
		}
	}
}
