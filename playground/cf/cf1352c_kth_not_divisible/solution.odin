package cf1352c

/* @Verif
requires 2 <= n && n <= 1_000_000_000
requires 1 <= k && k <= 1_000_000_000
ensures result >= 1
ensures result % n != 0
ensures result - result / n == k
*/
kth_not_divisible_math :: proc(n, k: int) -> int {
	return k + (k - 1) / (n - 1)
}

/* @Verif
requires 2 <= n && n <= 1_000_000_000
requires 1 <= k && k <= 1_000_000_000
ensures result >= 1
ensures result % n != 0
ensures result - result / n == k
*/
kth_not_divisible_bsearch :: proc(n, k: int) -> int {
	lo := 1
	hi := 2 * k
	/* @Verif
	invariant 1 <= lo && lo <= hi
	invariant lo - 1 - (lo - 1) / n < k
	invariant hi - hi / n >= k
	decreases hi - lo
	*/
	for lo < hi {
		mid := lo + (hi - lo) / 2
		cnt := mid - mid / n
		if cnt >= k {
			hi = mid
		} else {
			lo = mid + 1
		}
	}
	return lo
}
