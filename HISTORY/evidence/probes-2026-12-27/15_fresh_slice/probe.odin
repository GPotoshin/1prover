package probe

/* @Verif
requires len(c1) == n && len(c2) == n
ensures len(result) == n
*/
product :: proc(n: int, c1, c2: []int) -> (result: []int) {
	c := make([]int, n)
	copy(c, c1)
	for i in 0..<n {
		c[i] = c2[i]
	}
	return c
}
