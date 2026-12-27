package probe

/* @Verif
ensures len(result) == 0
*/
empty :: proc() -> (result: [dynamic]int) {
	result = make([dynamic]int, 0)
	return
}

/* @Verif
ensures len(result) == 0
ensures cap(result) >= 8
*/
sized :: proc() -> (result: [dynamic]int) {
	result = make([dynamic]int, 0, 8)
	return
}
