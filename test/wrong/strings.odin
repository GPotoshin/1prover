// Like wrong.odin, but about strings. '1 == 2' was proved here in two ways: a[1:] of an empty string had the length -1, so a claim about everything
// shorter could be used for it. And a[0:0][0] was a[0], although a[0:0] is the same string as a[1:1].
package wrong

/* @Verif
steps :: func(a: string) -> Nat { 0 if a == "" else 1 + steps(a[1:]) }
// Nothing smaller has a zero length, so with the claim for a[1:] of an empty string it would be proved.
descent_wrong :: lemma(a: string) { ensures len(a) == 7 || steps(a) == 7 }
descent2_wrong :: lemma(a, b: string) { ensures 1 == 2 assert steps(a[1:]) >= 0 assert steps(b[1:]) >= 0 }
first :: func(s: string) -> u8 { s[0] }
first_is :: lemma(s: string) { ensures first(s) == s[0] }
empty_wrong :: lemma(a: string) { requires len(a) > 3 ensures a[0] == a[1] use first_is(a[0:0]) use first_is(a[1:1]) }
empty2_wrong :: lemma(a: string) { requires len(a) > 3 ensures a[0] == a[1] use first_is(a[2:0]) use first_is(a[3:1]) }
beyond_wrong :: lemma(a: string) { requires len(a) > 3 ensures a[2] == a[3] use first_is(a[2:1]) use first_is(a[3:1]) }
length_wrong :: lemma(a: string) { ensures a != "" assert len(a[1:]) != 9 || a != "" }
negative_wrong :: lemma(a: string, i: int) { ensures i <= len(a) assert steps(a[i:]) != len(a) - Zahl(i) || i <= len(a) }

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
is_there_wrong :: lemma(a, b: string) { ensures 1 == 2 ensures is_distance(a, b, least(a, b)) }
none_is_less_wrong :: lemma(a, b: string, n: Zahl) { requires is_distance(a, b, n) ensures 1 == 2 ensures least(a, b) <= n }
is_small_wrong :: lemma(a, b: string) { ensures 1 == 2 ensures least(a, b) <= len(a) + len(b) }
*/
