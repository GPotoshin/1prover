package buggy_cf

/* @Verif
requires 1 <= w && w <= 100
ensures result == (exists a in 1..<w, b in 1..<w :: a + b == w && a % 2 == 0 && b % 2 == 0)
*/
buggy_watermelon :: proc(w: int) -> bool {
	return w % 2 == 0
}

/* @Verif
requires 1 <= n && n <= 1_000_000_000
requires 1 <= m && m <= 1_000_000_000
requires 1 <= a && a <= 1_000_000_000
ensures result >= 1
ensures exists r in 1..=n, c in 1..=m :: Zahl(r) * Zahl(a) >= Zahl(n) && Zahl(r - 1) * Zahl(a) < Zahl(n) && Zahl(c) * Zahl(a) >= Zahl(m) && Zahl(c - 1) * Zahl(a) < Zahl(m) && Zahl(result) == Zahl(r) * Zahl(c)
*/
buggy_theatre_square_i32 :: proc(n, m, a: int) -> i32 {
	rows := i32((n + a - 1) / a)
	cols := i32((m + a - 1) / a)
	return rows * cols
}

/* @Verif
requires 2 <= n && n <= 1_000_000_000
requires 1 <= k && k <= 1_000_000_000
ensures result >= 1
ensures result % n != 0
ensures result - result / n == k
*/
buggy_kth_not_divisible :: proc(n, k: int) -> int {
	return k + k / (n - 1)
}

/* @Verif
range_sum :: pred(a: []int, l: int, r: int) -> Zahl {
	0 if l >= r else Zahl(a[r - 1]) + range_sum(a, l, r - 1)
}
*/

/* @Verif
requires len(a) <= 100_000
requires 1 <= t && t <= 1_000_000_000
requires forall k in 0..<len(a) :: 1 <= a[k] && a[k] <= 10_000
ensures 0 <= result && result <= len(a)
ensures exists l in 0..=len(a), r in l..=len(a) :: r - l == result && range_sum(a, l, r) <= Zahl(t)
ensures forall l in 0..=len(a), r in l..=len(a) :: range_sum(a, l, r) <= Zahl(t) ==> r - l <= result
*/
buggy_books_if_not_for :: proc(a: []int, t: int) -> int {
	l := 0
	sum := 0
	best := 0
	for r in 0..<len(a) {
		sum += a[r]
		if sum > t {
			sum -= a[l]
			l += 1
		}
		if r - l + 1 > best {
			best = r - l + 1
		}
	}
	return best
}

/* @Verif
requires 1 <= m && m <= 100
requires 0 <= s && s <= 900
ensures result == ((s == 0 && m == 1) || (1 <= s && s <= 9 * m))
*/
buggy_digits_possible :: proc(m, s: int) -> bool {
	return 1 <= s && s <= 9 * m
}

/* @Verif
requires len(v) <= 100_000
requires forall k in 0..<len(v) :: 1 <= v[k] && v[k] <= 1_000_000_000
ensures len(result) == len(v) + 1
ensures forall i in 0..=len(v) :: Zahl(result[i]) == range_sum(v, 0, i)
*/
buggy_prefix_sum_i32 :: proc(v: []int) -> []i32 {
	pref := make([]i32, len(v) + 1)
	pref[0] = 0
	for i in 0..<len(v) {
		pref[i + 1] = pref[i] + i32(v[i])
	}
	return pref
}
