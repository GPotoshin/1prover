package lc069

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
