package probe

/* @Verif
requires is_disjoint(c, c2) && len(c) == len(c2) && 0 <= i && i < len(c)
ensures true
*/
fill_one :: proc(c: []int, i: int, c2: []int) {
	c[i] = c2[i]
}

/* @Verif
trusted
requires len(c1) == n && len(c2) == n
ensures len(result) == n
*/
product :: proc(n: int, c1, c2: []int) -> (result: []int) {
	c := make([]int, n)
	copy(c, c1)
	fill_one(c, 0, c2)
	return c
}
