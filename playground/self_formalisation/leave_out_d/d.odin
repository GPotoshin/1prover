package p
/* @Verif
ensures true
*/
f :: proc(all, without: []int) -> []int {
	kept: [dynamic]int
	append(&kept, ..without)
	return kept[:]
}
