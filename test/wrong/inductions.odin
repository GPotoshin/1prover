// Two inductions in one proof can go in a circle. Until 26 December 2026 odin-prover let them: what is to be proved for (x, y) needed (y, x), because that has a
// smaller first number, and that needed (x, y), because that has a smaller second one.
package wrong

/* @Verif
circle_wrong :: lemma(x, y: Nat, c: bool) { ensures x + y == 1 ==> c }
circle2_wrong :: lemma(x, y: Nat, c: Zahl) { ensures x + y == 1 ==> c > 5 }
three_wrong :: lemma(x, y, z: Nat, c: bool) { ensures x + y + z == 1 ==> c }

// In two parts: one needs the first induction, the other one the second.
sum_to :: pred(n: Nat) -> Nat { 0 if n == 0 else n + sum_to(n - 1) }
halves_wrong :: lemma(x, y: Nat, c: bool) { ensures (x == 1 && y == 0 ==> c) && (x == 0 && y == 1 ==> c) }
halves2_wrong :: lemma(x, y: Nat, c: bool) { ensures x == 1 && y == 0 ==> c ensures x == 0 && y == 1 ==> c }
with_pred_wrong :: lemma(x, y: Nat, c: bool) { ensures sum_to(x) + sum_to(y) == 1 ==> c }

Chain :: struct { next: ^Chain }
size :: pred(a: ^Chain) -> Nat { 0 if a == nil else 1 + size(a.next) }
chains_wrong :: lemma(a, b: ^Chain, c: bool) { ensures size(a) + size(b) == 1 ==> c }
chain_and_number_wrong :: lemma(a: ^Chain, n: Nat, c: bool) { ensures size(a) + sum_to(n) == 1 ==> c }

// The example is far away, or it would be found before the proof.
swapped2_wrong :: lemma(a, b: []int, i, j: int) { requires is_swapped(a, b, i, j) && 0 <= i && i < len(a) && 0 <= j && j < len(a) && len(a) > 100_000 ensures a[i] == b[i] }
swapped3_wrong :: lemma(a, b: []int, i, j: int) { requires is_swapped(a, b, i, j) && 0 <= i && i < len(a) && 0 <= j && j < len(a) && a[7] == 123_456_789 && len(a) > 100_000 ensures a[i] == b[i] }
at_both :: pred(a: []int, x, y: int) -> bool { a[x] == 123_456_789 && a[y] == 123_456_789 }
at_both_wrong :: lemma(a: []int, x, y: Nat, c: bool) { requires x != y && x < len(a) && y < len(a) ensures at_both(a, x, y) ==> c }
sum_of :: pred(a: []int, n: Nat) -> Zahl { 0 if n == 0 else a[n - 1] + sum_of(a, n - 1) }
sums_wrong :: lemma(a: []int, x, y: Nat, c: bool) { requires x != y && x <= len(a) && y <= len(a) ensures sum_of(a, x) == 123_456_789 && sum_of(a, y) == 123_456_789 ==> c }
sums2_wrong :: lemma(a: []int, x, y: Nat) { requires x != y && x <= len(a) && y <= len(a) ensures sum_of(a, x) != 123_456_789 || sum_of(a, y) != 123_456_789 }
*/
