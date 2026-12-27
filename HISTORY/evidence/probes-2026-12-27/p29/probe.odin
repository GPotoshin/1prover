package probe

/* @Verif
requires len(c) > 0
ensures result >= 0
*/
first_of :: proc(c: []int) -> (result: int) {
	result = c[0]
	return
}

/* @Verif
requires len(c1) > 0 && len(c2) > 0
ensures first_of(c2) >= 0
*/
caller :: proc(c1, c2: []int) {
	x := first_of(c1)
	c2[0] = x
}
