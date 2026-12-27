package probe

/* @Verif
requires len(c2) > 0
ensures c2[0] == 1
*/
w :: proc(c2: []int) {
	assert(len(c2) > 0)
	c2[0] = 1
}
