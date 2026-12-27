package slice_mono

/* @Verif
ensures found ==> 0 <= index && index < len(array) && array[index] == key
ensures found ==> forall k in 0..<index :: array[k] != key
ensures !found ==> index == -1 && forall k in 0..<len(array) :: array[k] != key
*/
linear_search_int :: proc "contextless" (array: []int, key: int) -> (index: int, found: bool) {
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
contains_int :: proc "contextless" (array: []int, value: int) -> bool {
	_, found := linear_search_int(array, value)
	return found
}

/* @Verif
ensures 0 <= n && n <= len(a) && n <= len(b)
ensures forall k in 0..<n :: a[k] == b[k]
ensures n == len(a) || n == len(b) || a[n] != b[n]
*/
prefix_length_int :: proc "contextless" (a, b: []int) -> (n: int) {
	_len := min(len(a), len(b))
	for n < _len && a[n] == b[n] {
		n += 1
	}
	return
}

/* @Verif
ensures 0 <= n && n <= len(a) && n <= len(b)
ensures forall k in 1..=n :: a[len(a) - k] == b[len(b) - k]
ensures n == len(a) || n == len(b) || a[len(a) - n - 1] != b[len(b) - n - 1]
*/
suffix_length_int :: proc "contextless" (a, b: []int) -> (n: int) {
	len_a, len_b := len(a), len(b)
	_len := min(len_a, len(b))
	for i := 1; i <= _len && a[len_a - i] == b[len_b - i]; i += 1 {
		n += 1
	}
	return
}

/* @Verif
ensures forall k in 0..<len(array) :: array[k] == value
*/
fill_int :: proc "contextless" (array: []int, value: int) {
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
reverse_int :: proc(array: []int) {
	n := len(array)/2
	for i in 0..<n {
		array[i], array[len(array)-i-1] = array[len(array)-i-1], array[i]
	}
}

/* @Verif
ensures forall k in 0..<len(array) :: array[k] == old(array[len(array) - 1 - k])
*/
reverse_int_inv :: proc(array: []int) {
	n := len(array)/2
	/* @Verif
	invariant 0 <= i && i <= n
	invariant forall k in 0..<i :: array[k] == old(array[len(array) - 1 - k]) && array[len(array) - 1 - k] == old(array[k])
	invariant forall k in i..<(len(array) - i) :: array[k] == old(array[k])
	*/
	for i in 0..<n {
		array[i], array[len(array)-i-1] = array[len(array)-i-1], array[i]
	}
}

/* @Verif
ensures forall k in 0..<len(array) :: array[k] == value
*/
fill_int_inv :: proc "contextless" (array: []int, value: int) {
	if len(array) <= 0 {
		return
	}
	array[0] = value
	/* @Verif
	invariant 1 <= i && i < 2 * len(array)
	invariant forall k in 0..<min(i, len(array)) :: array[k] == value
	decreases len(array) - i if i < len(array) else 0
	*/
	for i := 1; i < len(array); i *= 2 {
		copy(array[i:], array[:i])
	}
}
