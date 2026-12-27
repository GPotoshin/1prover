package p
/* @Verif
requires is_disjoint(s, prefix)
ensures result == (len(s) >= len(prefix) && forall k in 0..<len(prefix) :: s[k] == prefix[k])
*/
has_prefix :: proc(s, prefix: []byte) -> bool {
	return len(s) >= len(prefix) && string(s[0:len(prefix)]) == string(prefix)
}
