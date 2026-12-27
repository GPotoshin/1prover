package probe

/* @Verif
trusted
requires len(a) == len(b)
ensures true
*/
overwrite :: proc(a, b: []int) {
	for i in 0..<len(a) {
		a[i] = b[i]
	}
}
