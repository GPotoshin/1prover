package bytes

// The contracts are modelled on core:bytes. The bodies are standalone byte-slice versions so the
// file is self-contained; they are not copies of the library implementation.
/* @Verif
ensures result == (len(s) >= len(prefix) && forall k in 0..<len(prefix) :: s[k] == prefix[k])
*/
has_prefix :: proc(s, prefix: []byte) -> bool {
	return len(s) >= len(prefix) && string(s[0:len(prefix)]) == string(prefix)
}

/* @Verif
ensures result == (len(s) >= len(suffix) && forall k in 0..<len(suffix) :: s[len(s) - len(suffix) + k] == suffix[k])
*/
has_suffix :: proc(s, suffix: []byte) -> bool {
	return len(s) >= len(suffix) && string(s[len(s)-len(suffix):]) == string(suffix)
}

/* @Verif
ensures result == (len(a) == len(b) && forall k in 0..<len(a) :: a[k] == b[k])
*/
equal_loop :: proc(a, b: []byte) -> bool {
	if len(a) != len(b) {
		return false
	}
	for i in 0..<len(a) {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}

/* @Verif
ensures result == -1 ==> forall k in 0..<len(s) :: s[k] != c
ensures result >= 0 ==> result < len(s) && s[result] == c && forall k in 0..<result :: s[k] != c
*/
index_byte_simple :: proc(s: []byte, c: byte) -> int {
	for b, i in s {
		if b == c {
			return i
		}
	}
	return -1
}

/* @Verif
ensures result == -1 ==> forall k in 0..<len(s) :: s[k] != c
ensures result >= 0 ==> result < len(s) && s[result] == c && forall k in result+1..<len(s) :: s[k] != c
*/
last_index_byte_simple :: proc(s: []byte, c: byte) -> int {
	#reverse for b, i in s {
		if b == c {
			return i
		}
	}
	return -1
}


main :: proc() {
	a := []byte{'a', 'b', 'c'}
	b := []byte{'a', 'b', 'c'}
	c := []byte{'a', 'x', 'c'}
	empty := []byte{}

	assert(has_prefix(a, []byte{'a', 'b'}))
	assert(!has_prefix(a, []byte{'b'}))
	assert(has_prefix(a, empty))
	assert(!has_prefix(empty, a))

	assert(has_suffix(a, []byte{'b', 'c'}))
	assert(!has_suffix(a, []byte{'b'}))
	assert(has_suffix(a, empty))
	assert(!has_suffix(empty, a))

	assert(equal_loop(a, b))
	assert(!equal_loop(a, c))
	assert(equal_loop(empty, []byte{}))
	assert(!equal_loop(a, empty))

	repeated := []byte{'x', 'a', 'x', 'a', 'x'}
	assert(index_byte_simple(repeated, 'a') == 1)
	assert(last_index_byte_simple(repeated, 'a') == 3)
	assert(index_byte_simple(repeated, 'z') == -1)
	assert(last_index_byte_simple(repeated, 'z') == -1)
	assert(index_byte_simple(empty, 'a') == -1)
	assert(last_index_byte_simple(empty, 'a') == -1)
}
