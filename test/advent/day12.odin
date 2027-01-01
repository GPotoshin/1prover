package advent

// The sum of all numbers in a text like [1,{"a":-20}].

LARGE :: 1_000_000_000_000

/* @Verif
is_digit :: pred(c: u8) { '0' <= c && c <= '9' }

// the number that ends before n, and its sign
digits_before :: func(text: string, n: int) -> Zahl { 0 if n <= 0 || !is_digit(text[n - 1]) else digits_before(text, n - 1) * 10 + Zahl(text[n - 1] - '0') }
is_negative :: pred(text: string, n: int) { n > 0 && (text[n - 1] == '-' || is_digit(text[n - 1]) && is_negative(text, n - 1)) }
number_before :: func(text: string, n: int) -> Zahl { -digits_before(text, n) if is_negative(text, n) else digits_before(text, n) }

sum_before :: func(text: string, n: int) -> Zahl {
	0 if n <= 0 else sum_before(text, n - 1) + (0 if is_digit(text[n - 1]) else number_before(text, n - 1))
}
*/

/* @Verif requires forall n in 0..=len(text) :: digits_before(text, n) <= LARGE && -LARGE <= sum_before(text, n) && sum_before(text, n) <= LARGE */
// @Verif ensures sum == sum_before(text, len(text)) + number_before(text, len(text))
sum_of_numbers :: proc(text: string) -> (sum: int) {
	n, is_minus := 0, false
	for c in transmute([]u8)text {
		if '0' <= c && c <= '9' {
			n = n * 10 + int(c - '0')
			continue
		}
		sum += -n if is_minus else n
		n, is_minus = 0, c == '-'
	}
	return sum + (-n if is_minus else n)
}
