package sums

// a + 1 is what Odin calculates. Where it meets a Zahl it has to fit into its type, so that both ways to read it are the same. Zahl(a) + 1 always does.

/* @Verif
twice :: func(n: Zahl) -> Zahl { 2 * n }
one_more :: lemma(k: int) { requires k < 1000 ensures twice(k + 1) == twice(k) + 2 }
one_more_exact :: lemma(k: int) { ensures twice(Zahl(k) + 1) == twice(k) + 2 }
as_zahl :: lemma(k: Zahl) { ensures twice(k + 1) == twice(k) + 2 }
*/

// @Verif requires a == 255 ensures a + 1 == 0
as_odin :: proc(a: u8) {}

// @Verif requires a == 255 ensures Zahl(a) + 1 == 256
before_exact :: proc(a: u8) {}

// @Verif requires a == 255 ensures Zahl(a + 1) == 0
after_it :: proc(a: u8) {}

// @Verif requires a < 100 ensures a + 1 <= Zahl(100)
small :: proc(a: u8) {}

// @Verif requires Zahl(a) + b <= max(int) && a >= 0 && b >= 0 ensures Zahl(result) == Zahl(a) + b
sum :: proc(a, b: int) -> int { return a + b }

// @Verif requires n >= 0 && n < 100 ensures result == twice(n + 1)
call :: proc(n: int) -> int { return 2 * (n + 1) }

// @Verif ensures n < max(int) ==> n + 1 > Zahl(n)
guarded :: proc(n: int) {}
