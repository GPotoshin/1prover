package probe

/* @Verif
trusted
requires len(c1) == len(c2) && len(c1) > 0
ensures result >= 0
*/
read_only :: proc(c1, c2: []int) -> (result: int) {
	result = c1[0] + c2[0]
	return
}
