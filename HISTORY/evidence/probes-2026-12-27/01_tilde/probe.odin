package probe

/* @Verif
requires x >= 1
ensures result == ~x
*/
bit_not :: proc(x: int) -> (result: int) {
	result = ~x
	return
}
