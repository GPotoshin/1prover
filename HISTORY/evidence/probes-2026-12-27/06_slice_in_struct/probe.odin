package probe

Buffer :: struct {
	data: []int,
	used: int,
}

/* @Verif
requires b != nil && len(b.data) > 0
ensures b.used == old(b.used) + 1
*/
count_one :: proc(b: ^Buffer) {
	b.used += 1
}
