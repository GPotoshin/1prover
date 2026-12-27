package quicksort

// Quicksort, four ways: Bentley's partition, the three-way partition, both of them after a shuffle, and the traditional
// two-pointer partition.
//
// Why3's `permut_sub a b l r` is odin-prover's `is_permutation(a, b, l, r)` and `sorted_sub a l r` is `is_sorted(a, l, r)`.
// Why3 also names the array at a label (`a at L`) and asserts that the permutation is still the same one after each swap;
// odin-prover has no labels, so those asserts stay as comments and the permutation clause is the one of the whole procedure.

/* @Verif
// What is true of the array after the partition: the same elements in l..r, smaller ones before m, bigger ones after it,
// and the pivot at m.
qs_partition :: pred(before, now: []int, l, m, r: int, v: int) -> bool {
	is_permutation(before, now, l, r) &&
	forall j in l..<m :: now[j] < v &&
	forall j in m + 1..<r :: v <= now[j] &&
	now[m] == v
}
*/

// @Verif requires 0 <= l && l <= r && r <= len(a)
// @Verif ensures is_sorted(a, l, r) && is_permutation(old(a), a, l, r)
// @Verif decreases r - l
quick_rec :: proc(a: []int, l, r: int) {
	if l + 1 < r {
		v := a[l]
		m := l
		/* @Verif
		invariant a[l] == v && l <= m && m < i
		invariant forall j in l + 1..<m + 1 :: a[j] < v
		invariant forall j in m + 1..<i :: a[j] >= v
		invariant is_permutation(old(a), a, l, r)
		*/
		for i := l + 1; i < r; i += 1 {
			if a[i] < v {
				m += 1
				a[i], a[m] = a[m], a[i]
			}
		}
		a[l], a[m] = a[m], a[l]
		quick_rec(a, l, m)
		quick_rec(a, m + 1, r)
	}
}

// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
quicksort :: proc(a: []int) {
	quick_rec(a, 0, len(a))
}

/* @Verif
// The three-way partition: smaller than the pivot, equal to it, bigger than it.
qs_partition3 :: pred(before, now: []int, l, ml, mr, r: int, v: int) -> bool {
	is_permutation(before, now, l, r) &&
	forall j in l..<ml :: now[j] < v &&
	forall j in ml..<mr :: now[j] == v &&
	forall j in mr..<r :: now[j] > v
}
*/

// @Verif requires 0 <= l && l <= r && r <= len(a)
// @Verif ensures is_sorted(a, l, r) && is_permutation(old(a), a, l, r)
// @Verif decreases r - l
quick_rec3 :: proc(a: []int, l, r: int) {
	if l + 1 < r {
		v := a[l]
		ml, mr, i := l, r, l + 1
		/* @Verif
		invariant l <= ml && ml < i && i <= mr && mr <= r
		invariant forall j in l..<ml :: a[j] < v
		invariant forall j in ml..<i :: a[j] == v
		invariant forall j in mr..<r :: a[j] > v
		invariant is_permutation(old(a), a, l, r)
		decreases mr - i
		*/
		for i < mr {
			if a[i] < v {
				a[ml], a[i] = a[i], a[ml]
				ml += 1
				i += 1
			} else if a[i] > v {
				mr -= 1
				a[i], a[mr] = a[mr], a[i]
			} else {
				i += 1
			}
		}
		quick_rec3(a, l, ml)
		quick_rec3(a, mr, r)
	}
}

// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
quicksort3 :: proc(a: []int) {
	quick_rec3(a, 0, len(a))
}

// Why3 shuffles with random.Random, a module of ghost state; here the same walk takes a seed and gives the next one, and
// the swap is with a bunch of the seed taken modulo the prefix that is done, as random_int (i + 1) says.

/* @Verif
ensures is_permutation(old(a), a)
*/
shuffle :: proc(a: []int, seed: int) -> (next: int) {
	r := seed
	/* @Verif
	invariant is_permutation(old(a), a)
	*/
	for i := 1; i < len(a); i += 1 {
		r = ((r % 1000003 + 1000003) % 1000003 * 1103 + 12345) % 1000003
		a[i], a[r % (i + 1)] = a[r % (i + 1)], a[i]
	}
	return r
}

// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
qs :: proc(a: []int, seed: int) -> (next: int) {
	next = shuffle(a, seed)
	quicksort(a)
	return
}

// The traditional partition: two pointers walk towards each other, one over what is below the pivot and one over what is
// above it.

// @Verif requires 0 <= l && l <= r && r <= len(a)
// @Verif ensures is_sorted(a, l, r) && is_permutation(old(a), a, l, r)
// @Verif decreases r - l
quick_rec_traditional :: proc(a: []int, l, r: int) {
	if l + 1 >= r do return
	v := a[l]
	i, j := l, r
	/* @Verif
	invariant l <= i && i < r - 1 && l < j && j <= r
	invariant forall k in l..<i + 1 :: a[k] <= v
	invariant forall k in j..<r :: a[k] >= v
	invariant a[l] == v
	invariant is_permutation(old(a), a, l, r)
	decreases j - i
	*/
	for i < j {
		i += 1
		// while (a[++i] < v) { if (i == r-1) break; }
		for a[i] < v && i < r - 1 {
			i += 1
		}
		j -= 1
		// while (v < a[--j]) { if (j == l) break; }
		for a[j] > v && j > l {
			j -= 1
		}
		if i >= j do break
		a[i], a[j] = a[j], a[i]
	}
	a[l], a[j] = a[j], a[l]
	quick_rec_traditional(a, l, j)
	quick_rec_traditional(a, j + 1, r)
}

// @Verif ensures is_sorted(a) && is_permutation(old(a), a)
quicksort_traditional :: proc(a: []int) {
	quick_rec_traditional(a, 0, len(a))
}
