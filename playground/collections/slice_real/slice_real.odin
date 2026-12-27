package slice_real

import "base:intrinsics"
import "base:builtin"

Ordering :: enum {
	Less    = -1,
	Equal   =  0,
	Greater = +1,
}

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

/* @Verif
ensures forall k in 0..<len(array) :: array[k] == old(array[len(array) - 1 - k])
*/
reverse :: proc(array: $T/[]$E) {
	n := len(array)/2
	for i in 0..<n {
		array[i], array[len(array)-i-1] = array[len(array)-i-1], array[i]
	}
}

/* @Verif
ensures 0 <= index && index <= len(array)
ensures found <==> (index < len(array) && f(array[index], key) == .Equal)
*/
binary_search_by :: proc(array: $A/[]$T, key: $K, f: proc(T, K) -> Ordering) -> (index: int, found: bool) #no_bounds_check {
	n := len(array)
	left, right := 0, n
	for left < right {
		mid := int(uint(left+right) >> 1)
		if f(array[mid], key) == .Less {
			left = mid+1
		} else {
			right = mid
		}
	}
	return left, left < n && f(array[left], key) == .Equal
}
