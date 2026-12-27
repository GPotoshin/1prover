package lc069_inv

/* @Verif
requires x >= 0
ensures result >= 0
ensures Zahl(result) * Zahl(result) <= Zahl(x)
ensures Zahl(x) < (Zahl(result) + 1) * (Zahl(result) + 1)
*/
my_sqrt :: proc(x: int) -> int {
	if x < 2 {
		return x
	}
	lo := 1
	hi := x / 2
	ans := 1
	/* @Verif
	invariant 1 <= lo && hi <= x / 2 && 1 <= ans && ans <= x / 2
	invariant Zahl(ans) * Zahl(ans) <= Zahl(x)
	invariant Zahl(lo - 1) * Zahl(lo - 1) <= Zahl(x)
	invariant Zahl(x) < (Zahl(hi) + 1) * (Zahl(hi) + 1)
	invariant ans == lo - 1 || (lo == 1 && ans == 1)
	decreases hi - lo + 1
	*/
	for lo <= hi {
		mid := lo + (hi - lo) / 2
		if mid <= x / mid {
			ans = mid
			lo = mid + 1
		} else {
			hi = mid - 1
		}
	}
	return ans
}
