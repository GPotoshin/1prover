package probe

/* @Verif
decreases n
ensures result >= 0
*/
count_down :: proc(n: u64) -> (result: u64) {
	if n == 0 {
		return 0
	}
	return 1 + count_down(n - 1)
}
