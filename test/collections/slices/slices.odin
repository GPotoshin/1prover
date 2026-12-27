package slices

import "base:intrinsics"
import "base:builtin"

// The passing subset of core:slice's generic procedures from playground/collections/slice_real.
// reverse and binary_search_by are omitted: the first needs a stored invariant, the second uses
// '<==>', which this verifier does not parse. Nothing is weakened to make the subset pass.

/* @Verif
ensures found ==> 0 <= index && index < len(array) && array[index] == key
ensures found ==> forall k in 0..<index :: array[k] != key
ensures !found ==> index == -1 && forall k in 0..<len(array) :: array[k] != key
*/
linear_search :: proc "contextless" (array: $A/[]$T, key: T) -> (index: int, found: bool)
	where intrinsics.type_is_comparable(T) {
	for x, i in array {
		if x == key {
			return i, true
		}
	}
	return -1, false
}

/* @Verif
ensures result == (exists k in 0..<len(array) :: array[k] == value)
*/
contains :: proc "contextless" (array: $T/[]$E, value: E) -> bool where intrinsics.type_is_comparable(E) {
	_, found := linear_search(array, value)
	return found
}

/* @Verif
ensures 0 <= n && n <= len(a) && n <= len(b)
ensures forall k in 0..<n :: a[k] == b[k]
ensures n == len(a) || n == len(b) || a[n] != b[n]
*/
prefix_length :: proc "contextless" (a, b: $T/[]$E) -> (n: int) where intrinsics.type_is_comparable(E) {
	_len := builtin.min(len(a), len(b))
	#no_bounds_check for n < _len && a[n] == b[n] {
		n += 1
	}
	return
}

/* @Verif
ensures 0 <= n && n <= len(a) && n <= len(b)
ensures forall k in 1..=n :: a[len(a) - k] == b[len(b) - k]
ensures n == len(a) || n == len(b) || a[len(a) - n - 1] != b[len(b) - n - 1]
*/
suffix_length :: proc "contextless" (a, b: $T/[]$E) -> (n: int) where intrinsics.type_is_comparable(E) {
	len_a, len_b := len(a), len(b)
	_len := builtin.min(len_a, len_b)
	#no_bounds_check for i := 1; i <= _len && a[len_a - i] == b[len_b - i]; i += 1 {
		n += 1
	}
	return
}

/* @Verif
ensures forall k in 0..<len(array) :: array[k] == value
*/
fill :: proc "contextless" (array: $T/[]$E, value: E) #no_bounds_check {
	if len(array) <= 0 {
		return
	}
	array[0] = value
	for i := 1; i < len(array); i *= 2 {
		copy(array[i:], array[:i])
	}
}

main :: proc() {
	values := []int{4, 7, 1, 7, 9}
	index, found := linear_search(values, 7)
	assert(index == 1 && found)
	index, found = linear_search(values, 3)
	assert(index == -1 && !found)
	assert(contains(values, 9))
	assert(!contains(values, 2))

	a := []int{1, 2, 3, 4}
	b := []int{1, 2, 9, 4}
	c := []int{1, 2}
	assert(prefix_length(a, b) == 2)
	assert(prefix_length(a, c) == 2)
	assert(suffix_length(a, b) == 1)
	assert(suffix_length(a, c) == 0)

	filled := []int{0, 0, 0, 0, 0}
	fill(filled, 7)
	assert(filled[0] == 7 && filled[4] == 7)

	empty: []int
	fill(empty, 7)
	assert(len(empty) == 0)
}
