package cf455a

/* @Verif
opt_boredom :: pred(cnt: []int, n: int) -> Zahl {
	0 if n <= 1 else (
		Zahl(cnt[1]) if n == 2 else (
			opt_boredom(cnt, n - 2) + Zahl(n - 1) * Zahl(cnt[n - 1])
			if opt_boredom(cnt, n - 2) + Zahl(n - 1) * Zahl(cnt[n - 1]) >= opt_boredom(cnt, n - 1)
			else opt_boredom(cnt, n - 1)
		)
	)
}
*/

/* @Verif
requires 1 <= len(cnt) && len(cnt) <= 100_001
requires forall k in 0..<len(cnt) :: 0 <= cnt[k] && cnt[k] <= 100_000
ensures Zahl(result) == opt_boredom(cnt, len(cnt))
*/
boredom_dp :: proc(cnt: []int) -> int {
	if len(cnt) == 1 {
		return 0
	}
	prev2 := 0
	prev1 := cnt[1]
	/* @Verif
	invariant 2 <= i && i <= len(cnt)
	invariant Zahl(prev2) == opt_boredom(cnt, i - 1)
	invariant Zahl(prev1) == opt_boredom(cnt, i)
	invariant 0 <= prev2 && Zahl(prev2) <= Zahl(i - 1) * Zahl(i - 1) * 100_000
	invariant 0 <= prev1 && Zahl(prev1) <= Zahl(i) * Zahl(i) * 100_000
	decreases len(cnt) - i
	*/
	for i in 2..<len(cnt) {
		take := prev2 + i * cnt[i]
		cur := take if take >= prev1 else prev1
		prev2 = prev1
		prev1 = cur
	}
	return prev1
}
