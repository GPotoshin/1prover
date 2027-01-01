package bignum

/*
Big numbers as lists of digits, the smallest one first, translated from the Why3 proof by Jean-Christophe Filliâtre and Claude Marché:
https://toccata.gitlabpages.inria.fr/toccata/gallery/bignum.en.html

All digits are below the base, and the last one isn't 0, so there is only one way to write a number. The original has one base for
everything that is only known to be more than 1. Here it is a parameter, and two digits and a carry have to fit into an int.
*/

Digits :: struct {
	first: int,
	next: ^Digits,
}

/* @Verif
value :: func(n: ^Digits, base: int) -> Zahl { 0 if n == nil else n.first + base * value(n.next, base) }

is_valid :: pred(n: ^Digits, base: int) {
	n == nil || 0 <= n.first && n.first < base && (n.next == nil ==> n.first > 0) && is_valid(n.next, base)
}

is_base :: pred(base: int) { 1 < base && base <= 1 << 62 }

never_negative :: lemma(n: ^Digits, base: int) {
	requires is_valid(n, base)
	ensures value(n, base) >= 0
	ensures value(n, base) == 0 ==> n == nil
}

same_digit :: lemma(d, e, v, w: Zahl, base: int) {
	requires 0 <= d && d < base && 0 <= e && e < base && d + base * v == e + base * w
	ensures d == e && v == w
}

has_same_digits :: pred(a, b: ^Digits) {
	a == nil && b == nil || a != nil && b != nil && a.first == b.first && has_same_digits(a.next, b.next)
}

// The original says this only in words
only_one_way :: lemma(a, b: ^Digits, base: int) {
	requires is_base(base) && is_valid(a, base) && is_valid(b, base) && value(a, base) == value(b, base)
	ensures has_same_digits(a, b)
}
*/

/* @Verif
requires is_base(base) && is_valid(n, base) && 0 <= digit && digit < base
ensures is_valid(result, base) && value(result, base) == value(n, base) + digit
*/
add_digit :: proc(n: ^Digits, digit, base: int) -> ^Digits {
	if n == nil do return nil if digit == 0 else new_clone(Digits{digit, nil})
	sum := n.first + digit
	if sum < base do return new_clone(Digits{sum, n.next})
	return new_clone(Digits{sum - base, add_digit(n.next, 1, base)})
}

/* @Verif
requires is_base(base) && is_valid(a, base) && is_valid(b, base) && 0 <= carry && carry <= 1
ensures is_valid(result, base) && value(result, base) == value(a, base) + value(b, base) + carry
*/
add_with_carry :: proc(a, b: ^Digits, carry, base: int) -> ^Digits {
	if a == nil do return add_digit(b, carry, base)
	if b == nil do return add_digit(a, carry, base)
	sum := carry + a.first + b.first
	if sum < base do return new_clone(Digits{sum, add_with_carry(a.next, b.next, 0, base)})
	return new_clone(Digits{sum - base, add_with_carry(a.next, b.next, 1, base)})
}

/* @Verif
requires is_base(base) && is_valid(a, base) && is_valid(b, base)
ensures is_valid(result, base) && value(result, base) == value(a, base) + value(b, base)
*/
add :: proc(a, b: ^Digits, base: int) -> ^Digits {
	return add_with_carry(a, b, 0, base)
}
