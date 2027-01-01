package own_names

// They are in built_in.1prover too, and what is defined here is what counts.

List :: struct { value: int, next: ^List }

/* @Verif
sum :: func(l: ^List) -> Zahl { 0 if l == nil else l.value + sum(l.next) }
own_sum :: lemma(l: ^List) { requires l != nil && l.next == nil ensures sum(l) == l.value }
unchanged :: lemma(n: Nat) { ensures n >= 0 }
used :: lemma(n: Nat) { use unchanged(n) ensures n + 1 > 0 }
*/

// @Verif requires l != nil && l.next == nil && fits(int, sum(l))
// @Verif ensures result == sum(l)
only_one :: proc(l: ^List) -> int { return l.value }
