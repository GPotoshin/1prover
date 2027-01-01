package scan

// @Verif ensures 0 <= result && result <= len(a)
// @Verif ensures forall k in 0..<result :: a[k] != key
// @Verif ensures result < len(a) ==> a[result] == key
first :: proc(a: []int, key: int) -> int {
	at := len(a)
	for x, i in a {
		if x == key {
			at = i
			break
		}
	}
	return at
}

// A back edge can bypass the test. The very same prefix guess must be discarded.
// @Verif ensures forall k in 0..<result :: a[k] != key
skip_wrong :: proc(a: []int, key: int) -> int {
	at := len(a)
	for x, i in a {
		if i == 0 do continue
		if x == key {
			at = i
			break
		}
	}
	return at
}

main :: proc() {
	a := []int{7, 7}
	assert(first(a, 7) == 0 && skip_wrong(a, 7) == 1)
	assert(first(a, 0) == len(a) && first(nil, 7) == 0)
}
