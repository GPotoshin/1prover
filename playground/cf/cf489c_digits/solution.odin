package cf489c

/* @Verif
digit_sum_prefix :: pred(a: []int, n: int) -> int {
	decreases n
	0 if n <= 0 else a[n - 1] + digit_sum_prefix(a, n - 1)
}

digit_sum_suffix :: pred(a: []int, l: int, r: int) -> int {
	decreases r - l
	0 if l >= r else a[l] + digit_sum_suffix(a, l + 1, r)
}
*/

/* @Verif
requires 1 <= m && m <= 100
requires 1 <= s && s <= 9 * m
ensures len(result) == m
ensures forall i in 0..<m :: 0 <= result[i] && result[i] <= 9
ensures result[0] >= 1
ensures digit_sum_prefix(result, m) == s
*/
largest_digits :: proc(m, s: int) -> []int {
	lg := make([]int, m)
	rem := s
	/* @Verif
	invariant 0 <= i && i <= m
	invariant 0 <= rem && rem <= 9 * (m - i)
	invariant digit_sum_prefix(lg, i) + rem == s
	invariant forall k in 0..<i :: 0 <= lg[k] && lg[k] <= 9
	invariant i == 0 || lg[0] >= 1
	decreases m - i
	*/
	for i in 0..<m {
		d := 9 if rem >= 9 else rem
		lg[i] = d
		rem -= d
	}
	return lg
}

/* @Verif
requires 1 <= m && m <= 100
requires 1 <= s && s <= 9 * m
ensures len(result) == m
ensures forall i in 0..<m :: 0 <= result[i] && result[i] <= 9
ensures result[0] >= 1
ensures digit_sum_suffix(result, 0, m) == s
*/
smallest_digits :: proc(m, s: int) -> []int {
	sm := make([]int, m)
	rem := s - 1
	/* @Verif
	invariant 0 <= i && i < m
	invariant 0 <= rem && rem <= 8 + 9 * i
	invariant digit_sum_suffix(sm, i + 1, m) + rem == s - 1
	invariant forall k in (i + 1)..<m :: 0 <= sm[k] && sm[k] <= 9
	decreases i
	*/
	for i := m - 1; i >= 1; i -= 1 {
		d := 9 if rem >= 9 else rem
		sm[i] = d
		rem -= d
	}
	sm[0] = 1 + rem
	return sm
}
