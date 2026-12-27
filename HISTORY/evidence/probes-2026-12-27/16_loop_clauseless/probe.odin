package probe

counter :: proc(n: int) -> int {
	a := 0
	for i := 0; i < n; i += 1 {
		a += 1
	}
	return a
}

/* @Verif
requires n >= 0
ensures result >= 0
*/
use_it :: proc(n: int) -> (result: int) {
	result = counter(n)
	return
}
