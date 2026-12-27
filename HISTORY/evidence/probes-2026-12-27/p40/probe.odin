package probe

/* @Verif
trusted
requires len(c2) > 0
ensures c2[0] == 1
*/
w :: proc(c2: []int) {
	c2[0] = 1
}
