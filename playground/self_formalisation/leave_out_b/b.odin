package p
/* @Verif
requires len(without) <= len(all)
ensures true
*/
f :: proc(all, without: []int, is_same: bool) -> (tried: int, next: []int) {
	kept: [dynamic]int
	for x in without { append(&kept, x) }
	return tried, kept[:]
}
