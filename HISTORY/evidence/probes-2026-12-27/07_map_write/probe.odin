package probe

/* @Verif
requires len(m) == 0
ensures len(m) == 1
*/
put :: proc(m: map[int]int) {
	m[0] = 1
}
