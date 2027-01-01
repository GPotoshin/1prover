package wrong

// What a pred calculates has the type of its result, so with '-> int' it can overflow.

/* @Verif
wrapped_sum :: func(a: []int, n: int) -> int { 0 if n <= 0 else wrapped_sum(a, n - 1) + a[n - 1] }
exact_sum :: func(a: []int, n: int) -> Zahl { 0 if n <= 0 else exact_sum(a, n - 1) + a[n - 1] }

// 9223372036854775807 and 1
sum_of_naturals_wrong :: lemma(a: []int, n: int) { requires n <= len(a) && forall i in 0..<n :: a[i] >= 0 ensures wrapped_sum(a, n) >= 0 }
the_same_sum_wrong :: lemma(a: []int) { ensures wrapped_sum(a, len(a)) == exact_sum(a, len(a)) }
exact_sum_fits_wrong :: lemma(a: []int, n: int) { ensures exact_sum(a, n) <= 9223372036854775807 }

next_int :: func(x: int) -> int { x + 1 }
next_is_larger_wrong :: lemma(x: int) { ensures next_int(x) > x }
as_int_again :: func(x: Zahl) -> int { x }
fits_again_wrong :: lemma(x: Zahl) { ensures as_int_again(x) == x }
as_byte :: func(x: int) -> u8 { x }
fits_in_byte_wrong :: lemma(x: int) { requires x >= 0 ensures as_byte(x) == x }
byte_plus_one :: func(x: u8) -> u8 { x + 1 }
byte_grows_wrong :: lemma(x: u8) { ensures byte_plus_one(x) > x }
half_as_int :: func(x: Zahl) -> int { x / 2 }
twice_half_wrong :: lemma(x: Zahl) { requires x % 2 == 0 ensures half_as_int(x) * 2 == x }
*/

// @Verif ensures result == exact_sum(a, len(a))
overflowing_sum_wrong :: proc(a: []int) -> int {
	result := 0
	for x in a do result += x
	return result
}

// @Verif ensures result == wrapped_sum(a, len(a)) && result >= 0
positive_sum_wrong :: proc(a: []int) -> int {
	result := 0
	for x in a do result += x if x > 0 else 0
	return result
}
