package i_cant_believe_it_can_sort

// "I can't believe it can sort" (Why3 gallery, examples/i_cant_believe_it_can_sort.mlw). For every i, compare a[i] with
// every a[j] and swap when a[i] < a[j]: after the round at i, a[i] is the maximum of the whole array, and the part before
// i is sorted. The Why3 version is written for any ordered type ('elt' with 'le'); here it is ints.
//
// The Why3 predicates max_array and sorted_sub are kept under the names they have there.

/* @Verif
// Every element is at most a[i].
max_in :: pred(a: []int, i: Zahl) -> bool { forall k in 0..<len(a) :: a[k] <= a[i] }
*/

/* @Verif
ensures is_permutation(old(a), a) && is_sorted(a)
*/
i_cant_believe_it_can_sort :: proc(a: []int) {
	n := len(a)
	/* @Verif
	invariant is_permutation(old(a), a)
	invariant is_sorted(a, 0, i - 1)
	invariant i == 0 || max_in(a, i - 1)
	*/
	for i in 0..<n {
		/* @Verif
		invariant is_permutation(old(a), a)
		invariant forall k in 0..<j :: a[k] <= a[i]
		invariant i == 0 || (max_in(a, i - 1) if j < i else max_in(a, i))
		invariant is_sorted(a, 0, i - 1) if j < i else is_sorted(a, 0, i)
		*/
		for j in 0..<n {
			if a[i] < a[j] {
				a[i], a[j] = a[j], a[i]
			}
		}
	}
}
