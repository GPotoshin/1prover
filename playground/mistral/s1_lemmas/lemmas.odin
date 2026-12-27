package s1_lemmas

// S1: forty statements that sound right and are not. Every name ends in _wrong
// and every one has a witness in replay.odin, computed by ordinary Odin.
//
// A few cannot even be stated in the clause language today. They are kept
// because the fact is worth having and because the refusal is a finding.

Flags :: bit_set[0 ..< 8]
Kind :: enum {A = 1, B = 3}
Pair :: struct {low, high: u8}
Value :: union {int, string}

/* @Verif
// Strings
concat_commutes_wrong :: lemma(a, b: string) { ensures a + b == b + a }
first_is_last_wrong :: lemma(a: string) { requires a != "" ensures a[0] == a[len(a) - 1] }
concat_grows_wrong :: lemma(a, b: string) { ensures len(a + b) > len(a) }
double_is_longer_wrong :: lemma(a: string) { ensures a + a != a }
same_head_is_same_wrong :: lemma(a, b: string) { requires len(a) > 0 && len(b) > 0 ensures a[0:1] == b[0:1] ==> a == b }
head_is_tail_wrong :: lemma(a: string) { requires len(a) > 0 ensures a[:1] == a[1:] }
drop_one_is_same_wrong :: lemma(a: string) { requires len(a) > 1 ensures a[1:] == a }
concat_length_plus_one_wrong :: lemma(a, b: string) { ensures len(a + b) == len(a) + len(b) + 1 }

// Floats, where NaN is the witness for most of them
nan_is_equal_wrong :: lemma(x: f64) { ensures x == x }
nan_is_ordered_wrong :: lemma(x: f64) { ensures x < 1 || x >= 1 }
nan_times_zero_wrong :: lemma(x: f64) { ensures x * 0 == 0 }
nan_minus_itself_wrong :: lemma(x: f64) { ensures x - x == 0 }
nan_absolute_wrong :: lemma(x: f64) { ensures abs(x) >= 0 }
nan_doubles_wrong :: lemma(x: f64) { ensures x + x == x * 2 }
plus_one_is_bigger_wrong :: lemma(x: f64) { ensures x + 1 > x }
minus_then_plus_wrong :: lemma(x, y: f64) { ensures (x + y) - y == x }
divide_by_itself_wrong :: lemma(x: f64) { ensures x / x == 1 }
one_of_two_is_smaller_wrong :: lemma(x, y: f64) { ensures x <= y || y <= x }

// Bit sets
card_union_wrong :: lemma(a, b: Flags) { ensures card(a | b) == card(a) + card(b) }
card_without_wrong :: lemma(a, b: Flags) { ensures card(a &~ b) == card(a) - card(b) }
card_intersection_wrong :: lemma(a, b: Flags) { ensures card(a & b) == card(a) }
card_not_full_wrong :: lemma(a: Flags) { ensures card(a) <= 7 }
card_union_plus_one_wrong :: lemma(a, b: Flags) { ensures card(a) + card(b) >= card(a | b) + 1 }

// Shifts
shift_forth_and_back_wrong :: lemma(x: u8) { ensures (x << 1) >> 1 == x }
shift_is_bigger_wrong :: lemma(x: u8) { ensures x << 1 > x }
sign_shift_is_zero_wrong :: lemma(x: i64) { ensures x >> 63 == 0 }
one_shifted_is_positive_wrong :: lemma(n: int) { requires 0 <= n && n < 64 ensures 1 << n > 0 }
shift_forth_and_back_n_wrong :: lemma(x: u8, n: int) { requires 0 <= n && n < 8 ensures x >> n << n == x }

// Enums
every_kind_is_known_wrong :: lemma(k: Kind) { ensures k == Kind.A || k == Kind.B }
not_a_means_b_wrong :: lemma(k: Kind) { ensures k != Kind.A ==> k == Kind.B }

// Structs
low_is_not_above_high_wrong :: lemma(p: Pair) { ensures p.low <= p.high }
adding_is_bigger_wrong :: lemma(p: Pair) { ensures p.low + p.high >= p.low }
one_field_is_smaller_wrong :: lemma(p, q: Pair) { ensures p.low < q.low || p.high < q.high }

// Unions
union_is_never_nil_wrong :: lemma(v: Value) { ensures v != nil }

// Maps
two_keys_are_equal_wrong :: lemma(m: map[int]int) { ensures m[1] == m[2] }
no_value_is_that_wrong :: lemma(m: map[int]int, k: int) { ensures m[k] != 12345 }

// Division of negative numbers
divide_undoes_multiply_wrong :: lemma(a, b: int) { requires b != 0 ensures a / b * b == a }
nonnegative_quotient_wrong :: lemma(a, b: int) { requires b != 0 ensures a / b >= 0 ==> a >= 0 }
division_shrinks_wrong :: lemma(a, b: int) { requires b > 1 ensures a / b <= a }
remainder_is_positive_wrong :: lemma(a, b: int) { requires b > 0 ensures a % b >= 0 }
*/
