package main

/* @Verif
natural :: lemma(n: Nat) { ensures n >= 0 }
nat_from_int_wrong :: lemma(x: int) { ensures x >= 0 use natural(x) }
nat_difference_wrong :: lemma(x: Nat) { ensures x - 1 >= 0 use natural(x - 1) }

zahl_larger :: lemma(x: Zahl) { ensures x + 1 > x }
int_from_zahl_wrong :: lemma(x: int) { ensures x + 1 > x use zahl_larger(x) }

nat_pred :: pred(n: Nat) -> bool { n >= 0 }
nat_pred_difference_wrong :: lemma(x: Nat) { ensures nat_pred(x - 1) }

Nat_Box :: struct { value: Nat }
box_value :: pred(b: Nat_Box) -> Nat { b.value }
box_from_int :: lemma(x: int) { requires x >= 0 ensures box_value(Nat_Box{x}) == x }
box_from_int_wrong :: lemma(x: int) { ensures box_value(Nat_Box{x}) == x }
box_negative_wrong :: lemma(b: Nat_Box) { ensures box_value(b) < 0 }

nat_list_head :: pred(xs: []Nat) -> Nat { xs[0] }
list_from_int :: lemma(x: int) { requires x >= 0 ensures nat_list_head({x}) == x }
list_from_int_wrong :: lemma(x: int) { ensures nat_list_head({x}) == x }
list_negative_wrong :: lemma(xs: []Nat) { requires len(xs) > 0 ensures nat_list_head(xs) < 0 }

u8_clause :: lemma(x: u8) { requires x == 200 ensures x + 100 == 44 }
u8_clause_wrong :: lemma(x: u8) { requires x == 200 ensures x + 100 == 300 }
*/

// @Verif requires x == 200
// @Verif ensures result == 44
u8_wrap :: proc(x: u8) -> int { return int(x + 100) }

// @Verif requires x == 200
// @Verif ensures result == 300
u8_wrap_wrong :: proc(x: u8) -> int { return int(x + 100) }

// @Verif requires x == 0.1
// @Verif ensures result != 0.1
f32_not_exact :: proc(x: f32) -> f64 { return f64(x) }

// @Verif requires x == 0.1
// @Verif ensures result == 0.1
f32_exact_wrong :: proc(x: f32) -> f64 { return f64(x) }

// @Verif requires x == 0xffff_ffff
// @Verif ensures result == -1
transmute_signed :: proc(x: u32) -> i32 { return transmute(i32)x }

// @Verif requires x == 0xffff_ffff
// @Verif ensures result == 1
transmute_signed_wrong :: proc(x: u32) -> i32 { return transmute(i32)x }

main :: proc() {
	x: u8 = 200
	assert(x + 100 == 44)
	assert(u8_wrap(x) == 44)
	f: f32 = 0.1
	assert(f64(f) != 0.1)
	assert(f32_not_exact(f) != 0.1)
	u: u32 = 0xffff_ffff
	assert(transmute(i32)u == -1)
	assert(transmute_signed(u) == -1)
}
