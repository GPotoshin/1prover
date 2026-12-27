package cf001a

/* @Verif
requires 1 <= n && n <= 1_000_000_000
requires 1 <= m && m <= 1_000_000_000
requires 1 <= a && a <= 1_000_000_000
ensures result >= 1
ensures exists r in 1..=n, c in 1..=m :: Zahl(r) * Zahl(a) >= Zahl(n) && Zahl(r - 1) * Zahl(a) < Zahl(n) && Zahl(c) * Zahl(a) >= Zahl(m) && Zahl(c - 1) * Zahl(a) < Zahl(m) && Zahl(result) == Zahl(r) * Zahl(c)
*/
theatre_square :: proc(n, m, a: int) -> int {
	rows := (n + a - 1) / a
	cols := (m + a - 1) / a
	return rows * cols
}
