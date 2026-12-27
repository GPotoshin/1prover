package cf_zero_inv

/* @Verif
range_sum :: pred(a: []int, l: int, r: int) -> Zahl {
	0 if l >= r else Zahl(a[r - 1]) + range_sum(a, l, r - 1)
}

opt_boredom :: pred(cnt: []int, n: int) -> Zahl {
	0 if n <= 1 else (
		Zahl(cnt[1]) if n == 2 else (
			opt_boredom(cnt, n - 2) + Zahl(n - 1) * Zahl(cnt[n - 1])
			if opt_boredom(cnt, n - 2) + Zahl(n - 1) * Zahl(cnt[n - 1]) >= opt_boredom(cnt, n - 1)
			else opt_boredom(cnt, n - 1)
		)
	)
}

paths_d :: pred(n: int) -> int {
	decreases n
	1 if n <= 0 else (3 * paths_abc(n - 1)) % 1_000_000_007
}

paths_abc :: pred(n: int) -> int {
	decreases n
	0 if n <= 0 else (paths_d(n - 1) + 2 * paths_abc(n - 1)) % 1_000_000_007
}
*/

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

/* @Verif
requires len(v) <= 100_000
requires forall k in 0..<len(v) :: 1 <= v[k] && v[k] <= 1_000_000_000
ensures len(result) == len(v) + 1
ensures result[0] == 0
ensures forall i in 0..=len(v) :: Zahl(result[i]) == range_sum(v, 0, i)
*/
build_prefix_sums :: proc(v: []int) -> []int {
	pref := make([]int, len(v) + 1)
	pref[0] = 0
	for i in 0..<len(v) {
		pref[i + 1] = pref[i] + v[i]
	}
	return pref
}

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
	for i in 2..<len(cnt) {
		take := prev2 + i * cnt[i]
		cur := take if take >= prev1 else prev1
		prev2 = prev1
		prev1 = cur
	}
	return prev1
}

/* @Verif
requires 0 <= n && n <= 10_000_000
ensures result == paths_d(n)
ensures 0 <= result && result < 1_000_000_007
*/
tetrahedron :: proc(n: int) -> int {
	d := 1
	abc := 0
	for i in 0..<n {
		next_d := (3 * abc) % 1_000_000_007
		next_abc := (d + 2 * abc) % 1_000_000_007
		d = next_d
		abc = next_abc
	}
	return d
}

/* @Verif
requires len(a) <= 100 && len(b) <= 100
requires is_sorted(a) && is_sorted(b)
requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 100
requires forall k in 0..<len(b) :: 1 <= b[k] && b[k] <= 100
ensures 0 <= result && result <= len(a) && result <= len(b)
*/
bersu_ball :: proc(a, b: []int) -> int {
	i := 0
	j := 0
	pairs := 0
	for i < len(a) && j < len(b) {
		diff := a[i] - b[j]
		if -1 <= diff && diff <= 1 {
			pairs += 1
			i += 1
			j += 1
		} else if a[i] < b[j] {
			i += 1
		} else {
			j += 1
		}
	}
	return pairs
}
