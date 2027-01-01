package probe

/* @Verif
trusted
requires len(c1) > 0 && len(c2) > 0
ensures c2[0] == 1
*/
w :: proc(c1, c2: []int) {
	c2[0] = 1
}
