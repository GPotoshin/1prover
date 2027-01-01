package sums

// What is only right for one of the two ways to read a sum is refused.

/* @Verif
twice :: func(n: Zahl) -> Zahl { 2 * n }
one_more_wrong :: lemma(k: int) { ensures twice(k + 1) == twice(k) + 2 }
*/

// @Verif requires a == 255 ensures a + 1 == Zahl(256)
both_wrong :: proc(a: u8) {}

// @Verif requires a == 255 ensures Zahl(a + 1) == 256
after_wrong :: proc(a: u8) {}

// @Verif requires a + b <= Zahl(max(int)) ensures result == a + b
sum_wrong :: proc(a, b: int) -> int { return a + b }

// @Verif ensures n + 1 > Zahl(n)
unguarded_wrong :: proc(n: int) {}
