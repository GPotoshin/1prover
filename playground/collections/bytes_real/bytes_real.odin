package bytes_real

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
