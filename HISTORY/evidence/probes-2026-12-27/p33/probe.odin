package probe

/* @Verif
requires len(c1) > 0 && len(c2) > 0
requires is_disjoint(c1, c2)
ensures c2[0] >= 0
*/
caller :: proc(c1, c2: []int) {
	c2[0] = c1[0]
}
