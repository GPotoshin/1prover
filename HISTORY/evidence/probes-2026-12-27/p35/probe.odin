package probe

/* @Verif
requires len(c2) > 0
requires is_disjoint(c1, c2)
ensures c2[0] == 1
*/
w :: proc(c1, c2: []int) {
	c2[0] = 1
}
