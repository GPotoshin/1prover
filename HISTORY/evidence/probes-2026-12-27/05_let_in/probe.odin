package probe

/* @Verif
double :: pred(x: int) -> int { let y = x * 2 in y }

requires double(x) >= 0
ensures result == double(x)
*/
twice :: proc(x: int) -> (result: int) {
	result = x * 2
	return
}
