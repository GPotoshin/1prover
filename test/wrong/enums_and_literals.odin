package wrong

// The members of an enum can have numbers of their own, and 1e3 is an int in Odin, but 1.0e3 and 1e-3 are floats.

Kind_With_Numbers :: enum { A = 1, B = 3 }
Kind_From_Five :: enum { A = 5, B }

// @Verif ensures result == 0 || result == 1
number_of_kind_wrong :: proc(k: Kind_With_Numbers) -> int { return int(k) }

// @Verif ensures result == 0 || result == 1
number_from_five_wrong :: proc(k: Kind_From_Five) -> u8 { return u8(k) }

// @Verif ensures result == 0
number_of_member_wrong :: proc() -> int { return int(Kind_With_Numbers.A) }

// There is none with the number 2.
// @Verif requires 1 <= n && n <= 3
// @Verif ensures result == .A || result == .B
kind_with_number_wrong :: proc(n: int) -> Kind_With_Numbers { return Kind_With_Numbers(n) }

// @Verif ensures result
thousand_wrong :: proc() -> bool { x := 1e3; return x / 7 > 142 }

// @Verif ensures result
thousand_constant_wrong :: proc() -> bool { return 1e3 / 7 > 142 }

THOUSAND :: 1e3
// @Verif ensures result
named_thousand_wrong :: proc() -> bool { return THOUSAND / 7 > 142 }

// @Verif ensures result
halves_wrong :: proc() -> bool { return 3 / 2 * 1.0 > 1.2 }
