package edit_distance

/* @Verif
// a becomes b with n insertions and deletions.
is_distance :: pred(a, b: string, n: Zahl) -> bool {
	a == "" && b == "" && n == 0 ||
	a != "" && is_distance(a[1:], b, n - 1) ||
	b != "" && is_distance(a, b[1:], n - 1) ||
	a != "" && b != "" && a[0] == b[0] && is_distance(a[1:], b[1:], n)
}

least :: func(a, b: string) -> Nat {
	len(b) if a == "" else len(a) if b == "" else
	least(a[1:], b[1:]) if a[0] == b[0] else
	min(least(a[1:], b), least(a, b[1:])) + 1
}

// One letter more or less changes it by one at most.
one_more :: lemma(a, b: string) {
	ensures a != "" ==> abs(least(a, b) - least(a[1:], b)) <= 1
	ensures b != "" ==> abs(least(a, b) - least(a, b[1:])) <= 1
}
is_there :: lemma(a, b: string) { ensures is_distance(a, b, least(a, b)) }
none_is_less :: lemma(a, b: string, n: Zahl) { requires is_distance(a, b, n) ensures least(a, b) <= n }
is_small :: lemma(a, b: string) { ensures least(a, b) <= len(a) + len(b) }
*/

// @Verif requires len(a) + len(b) < max(int)
// @Verif ensures result == least(a, b)
distance :: proc(a, b: string) -> int {
	row := make([]int, len(b) + 1)
	for &x, j in row do x = len(b) - j
	// @Verif invariant forall j in 0..=len(b) :: row[j] == least(a[i + 1:], b[j:])
	for i := len(a) - 1; i >= 0; i -= 1 {
		diagonal := row[len(b)]
		row[len(b)] += 1
		// @Verif invariant forall k in j + 1..=len(b) :: row[k] == least(a[i:], b[k:])
		// @Verif invariant forall k in 0..=j :: row[k] == least(a[i + 1:], b[k:])
		// @Verif invariant diagonal == least(a[i + 1:], b[j + 1:])
		for j := len(b) - 1; j >= 0; j -= 1 {
			below := row[j]
			row[j] = diagonal if a[i] == b[j] else min(row[j], row[j + 1]) + 1
			diagonal = below
		}
	}
	return row[0]
}
