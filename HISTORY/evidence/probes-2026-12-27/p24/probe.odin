package probe

write_one :: proc(c: []int, i: int) {
	c[i] = 0
}

/* @Verif
trusted
requires len(a) == len(b) && len(c3) == len(a)
ensures true
*/
caller :: proc(a, b, c3: []int) {
	write_one(a, 0)
	c3[0] = b[0]
}
