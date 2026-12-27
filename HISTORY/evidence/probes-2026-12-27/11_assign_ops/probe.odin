package probe

/* @Verif
ensures result == 3
*/
both :: proc() -> (result: int) {
	x := 7
	x &= 3
	result = x
	return
}

/* @Verif
ensures result == 6
*/
toggle :: proc() -> (result: int) {
	x := 7
	x ~= 1
	result = x
	return
}
