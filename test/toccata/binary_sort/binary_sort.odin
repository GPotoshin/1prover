package binary_sort

// Insertion sort that looks for the place of every element with a binary search

/* @Verif
ensures is_sorted(a) && is_permutation(a, old(a))
*/
binary_sort :: proc(a: []int) {
	for k in 1..<len(a) {
		v := a[k]
		left, right := 0, k
		for left < right {
			middle := left + (right - left) / 2
			if v < a[middle] do right = middle
			else do left = middle + 1
		}
		copy(a[left + 1:k + 1], a[left:k])
		a[left] = v
	}
}
