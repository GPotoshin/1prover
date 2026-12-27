package wrong

// Procedures for any type in clauses, and an index that isn't limited: everything that ends in _wrong is wrong, and the rest is right.

/* @Verif
large_wrong :: lemma(a, b: []int) { requires forall i: Nat :: i < len(a) ==> a[i] == b[i] ensures len(a) <= len(b) }
first_wrong :: lemma(a: []int) { requires forall i: Nat :: i < len(a) ==> a[i] == 0 ensures a[0] == 0 }
long_wrong :: lemma(a: []int) { ensures len(a) < 1000000000000000 }
all_of_it :: lemma(a: []int, n: int) { requires (forall i: Nat :: i < len(a) ==> a[i] == 0) && 0 <= n && n < len(a) ensures a[n] == 0 }
*/

Pair :: struct($T: typeid) { a, b: T }

second_of :: proc(p: Pair($T)) -> T { return p.b }
is_first :: proc(p: Pair($T), x: T) -> bool { return p.a == x }

// @Verif ensures result == second_of(p)
other_wrong :: proc(p: Pair($T)) -> T { return p.a }

// @Verif ensures is_first(p, second_of(p))
same_wrong :: proc(p: Pair($T)) {}

// @Verif requires is_first(q, second_of(p)) ensures is_first(p, second_of(q))
crossed_wrong :: proc(p, q: Pair($T)) {}

// @Verif ensures second_of(result) == p.a && is_first(result, second_of(p))
turned :: proc(p: Pair($T)) -> Pair(T) { return {p.b, p.a} }

// @Verif ensures second_of(result) == second_of(p)
turned_wrong :: proc(p: Pair($T)) -> Pair(T) { return turned(p) }
