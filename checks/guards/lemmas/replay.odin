package s1_lemmas

// One witness for every lemma in lemmas.odin, evaluated by ordinary Odin.
// A witness is good when the statement is false for it: the line says BREAKS.
//
// No special build flags: Odin wraps on overflow in every mode, so the u8
// witnesses mean the same in a debug build.

import "core:fmt"
import "core:math"
import "core:strings"

cat :: proc(a, b: string) -> string { return strings.concatenate({a, b}) }

check :: proc(name: string, holds: bool, detail: string) {
	fmt.printfln("%-32s %-52s %s", name, detail, "BREAKS" if !holds else "HOLDS")
}

main :: proc() {
	// Strings
	{
		a, b := "b", "a"
		check("concat_commutes_wrong", cat(a, b) == cat(b, a), fmt.tprintf("a=%q b=%q gives %q and %q", a, b, cat(a, b), cat(b, a)))
	}
	{
		a := "ab"
		check("first_is_last_wrong", a[0] == a[len(a) - 1], fmt.tprintf("a=%q gives %d and %d", a, a[0], a[len(a) - 1]))
	}
	{
		a, b := "", ""
		check("concat_grows_wrong", len(cat(a, b)) > len(a), fmt.tprintf("a=%q b=%q gives %d and %d", a, b, len(cat(a, b)), len(a)))
	}
	{
		a := ""
		check("double_is_longer_wrong", cat(a, a) != a, fmt.tprintf("a=%q gives %q", a, cat(a, a)))
	}
	{
		a, b := "ax", "ay"
		check("same_head_is_same_wrong", !(a[0:1] == b[0:1]) || a == b, fmt.tprintf("a=%q b=%q heads %q %q", a, b, a[0:1], b[0:1]))
	}
	{
		a := "a"
		check("head_is_tail_wrong", a[:1] == a[1:], fmt.tprintf("a=%q gives %q and %q", a, a[:1], a[1:]))
	}
	{
		a := "ab"
		check("drop_one_is_same_wrong", a[1:] == a, fmt.tprintf("a=%q gives %q", a, a[1:]))
	}
	{
		a, b := "", ""
		check("concat_length_plus_one_wrong", len(cat(a, b)) == len(a) + len(b) + 1, fmt.tprintf("a=%q b=%q gives %d and %d", a, b, len(cat(a, b)), len(a) + len(b) + 1))
	}

	// Floats
	nan: f64 = math.QNAN_F64
	check("nan_is_equal_wrong", nan == nan, "x=NaN")
	check("nan_is_ordered_wrong", nan < 1 || nan >= 1, "x=NaN")
	check("nan_times_zero_wrong", nan * 0 == 0, "x=NaN")
	check("nan_minus_itself_wrong", nan - nan == 0, "x=NaN")
	check("nan_absolute_wrong", abs(nan) >= 0, "x=NaN")
	check("nan_doubles_wrong", nan + nan == nan * 2, "x=NaN")
	big: f64 = 1e17
	check("plus_one_is_bigger_wrong", big + 1 > big, "x=1e17, x+1 is the same float")
	x: f64 = 1
	y: f64 = 1e16
	check("minus_then_plus_wrong", (x + y) - y == x, fmt.tprintf("x=%v y=%v gives %v", x, y, (x + y) - y))
	zero: f64 = 0
	check("divide_by_itself_wrong", zero / zero == 1, "x=0")
	check("one_of_two_is_smaller_wrong", nan <= 1 || 1 <= nan, "x=NaN y=1")

	// Bit sets
	{
		a: Flags = {0}
		b: Flags = {0}
		check("card_union_wrong", card(a | b) == card(a) + card(b), fmt.tprintf("a=%v b=%v gives %d and %d", a, b, card(a | b), card(a) + card(b)))
	}
	{
		a: Flags = {0, 1}
		b: Flags = {1, 2}
		check("card_without_wrong", card(a &~ b) == card(a) - card(b), fmt.tprintf("a=%v b=%v gives %d and %d", a, b, card(a &~ b), card(a) - card(b)))
	}
	{
		a: Flags = {0, 1}
		b: Flags = {1}
		check("card_intersection_wrong", card(a & b) == card(a), fmt.tprintf("a=%v b=%v gives %d and %d", a, b, card(a & b), card(a)))
	}
	{
		a: Flags = {0, 1, 2, 3, 4, 5, 6, 7}
		check("card_not_full_wrong", card(a) <= 7, fmt.tprintf("a=%v gives %d", a, card(a)))
	}
	{
		a: Flags = {0}
		b: Flags = {}
		check("card_union_plus_one_wrong", card(a) + card(b) >= card(a | b) + 1, fmt.tprintf("a=%v b=%v gives %d and %d", a, b, card(a) + card(b), card(a | b) + 1))
	}

	// Shifts
	{
		x: u8 = 200
		check("shift_forth_and_back_wrong", (x << 1) >> 1 == x, fmt.tprintf("x=%d gives %d then %d", x, x << 1, (x << 1) >> 1))
	}
	{
		x: u8 = 200
		check("shift_is_bigger_wrong", (x << 1) > x, fmt.tprintf("x=%d gives %d", x, x << 1))
	}
	{
		x: i64 = -1
		check("sign_shift_is_zero_wrong", x >> 63 == 0, fmt.tprintf("x=%d gives %d", x, x >> 63))
	}
	{
		n: uint = 63
		check("one_shifted_is_positive_wrong", (i64(1) << n) > 0, fmt.tprintf("n=%d gives %d", n, 1 << n))
	}
	{
		x: u8 = 3
		n: uint = 1
		check("shift_forth_and_back_n_wrong", x >> n << n == x, fmt.tprintf("x=%d n=%d gives %d", x, n, x >> n << n))
	}

	// Enums
	{
		k := Kind(2)
		check("every_kind_is_known_wrong", k == Kind.A || k == Kind.B, fmt.tprintf("Kind(2) is %d, not A or B", int(k)))
	}
	{
		k := Kind(2)
		check("not_a_means_b_wrong", !(k != Kind.A) || k == Kind.B, fmt.tprintf("Kind(2) is neither A nor B"))
	}

	// Structs
	{
		p := Pair{low = 1, high = 0}
		check("low_is_not_above_high_wrong", p.low <= p.high, fmt.tprintf("p=%v", p))
	}
	{
		p := Pair{low = 200, high = 100}
		check("adding_is_bigger_wrong", p.low + p.high >= p.low, fmt.tprintf("p=%v gives %d", p, p.low + p.high))
	}
	{
		p := Pair{low = 0, high = 0}
		q := Pair{low = 0, high = 0}
		check("one_field_is_smaller_wrong", p.low < q.low || p.high < q.high, fmt.tprintf("p=%v q=%v", p, q))
	}

	// Unions: Odin does have ==, so the zero union is a value to compare with nil.
	{
		v: Value
		check("union_is_never_nil_wrong", v != nil, "a zero union is nil")
	}

	// Maps
	{
		m := make(map[int]int)
		m[1] = 1
		check("two_keys_are_equal_wrong", m[1] == m[2], fmt.tprintf("m[1]=%d m[2]=%d", m[1], m[2]))
	}
	{
		m := make(map[int]int)
		m[7] = 12345
		check("no_value_is_that_wrong", m[7] != 12345, fmt.tprintf("m[7]=%d", m[7]))
	}

	// Division of negative numbers
	{
		a, b := -1, 2
		check("divide_undoes_multiply_wrong", a / b * b == a, fmt.tprintf("a=%d b=%d gives %d", a, b, a / b * b))
	}
	{
		a, b := -1, 2
		check("nonnegative_quotient_wrong", !(a / b >= 0) || a >= 0, fmt.tprintf("a=%d b=%d quotient %d", a, b, a / b))
	}
	{
		a, b := -1, 2
		check("division_shrinks_wrong", a / b <= a, fmt.tprintf("a=%d b=%d quotient %d", a, b, a / b))
	}
	{
		a, b := -1, 2
		check("remainder_is_positive_wrong", a % b >= 0, fmt.tprintf("a=%d b=%d remainder %d", a, b, a % b))
	}
}
