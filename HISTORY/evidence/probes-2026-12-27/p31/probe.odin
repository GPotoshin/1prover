package probe

/* @Verif
requires len(c) > 0
ensures result >= 0
*/
read_at :: proc(c: []int, i: int) -> (result: int) {
	result = c[i]
	return
}

/* @Verif
requires len(c1) > 1 && len(c2) > 0 && 0 <= i && i < len(c1)
ensures c2[0] >= 0
*/
caller :: proc(c1, c2: []int, i: int) {
	x := read_at(c1, i)
	c2[0] = x
}
