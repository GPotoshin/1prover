package probe

/* @Verif
requires is_disjoint(c, c2) && len(c) == len(c2)
*/
fill_from :: proc(c: []int, i: int, c2: []int) {
	if i >= len(c) do return
	c[i] = c2[i]
	fill_from(c, i + 1, c2)
}

/* @Verif
requires len(c1) == n && len(c2) == n
ensures len(result) == n
*/
product :: proc(n: int, c1, c2: []int) -> (result: []int) {
	c := make([]int, n)
	copy(c, c1)
	fill_from(c, 0, c2)
	return c
}
