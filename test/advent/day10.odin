package advent

// Reads a row of digits aloud: 1 1 1 2 becomes 3 1 1 2, three ones and one two.

/* @Verif
// The first n of said are the first m digits. Every pair is about as many equal digits as there are.
says :: pred(said: []int, n: int, digits: []int, m: int) -> bool {
	m == 0 if n <= 0 else n >= 2 && 0 < said[n - 2] && said[n - 2] <= m && (forall i in m - said[n - 2]..<m :: digits[i] == said[n - 1]) &&
		(m == said[n - 2] || digits[m - said[n - 2] - 1] != said[n - 1]) && says(said, n - 2, digits, m - said[n - 2])
}
*/

// @Verif requires is_disjoint(digits, said) && len(said) >= 2 * len(digits)
// @Verif ensures says(said, length, digits, len(digits)) && length <= 2 * len(digits)
look_and_say :: proc(digits, said: []int) -> (length: int) {
	count := 0
	// @Verif invariant 0 <= length && length <= 2 * (i - count) && says(said, length, digits, i - count)
	// @Verif invariant forall k in i - count..<i :: digits[k] == digits[i - 1]
	// @Verif invariant count == 0 if i == 0 || i == len(digits) else (count > 0) == (digits[i] == digits[i - 1])
	// @Verif invariant count == i || count > 0 && digits[i - count - 1] != digits[i - 1] || count == 0
	for digit, i in digits {
		count += 1
		if i + 1 == len(digits) || digits[i + 1] != digit {
			said[length], said[length + 1] = count, digit
			length += 2
			count = 0
		}
	}
	return
}
