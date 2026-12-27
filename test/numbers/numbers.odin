/*
What the numbers in clauses are. An int is the one of Odin, so what a pred with '-> int' calculates overflows too. A Nat and a Zahl never do.
So the code is compared with an int, and a theorem about numbers is better off with a Nat or a Zahl.
*/
package numbers

/* @Verif
sum :: pred(a: []int, n: int) -> int { 0 if n <= 0 else sum(a, n - 1) + a[n - 1] }
total :: pred(a: []int, n: int) -> Zahl { 0 if n <= 0 else total(a, n - 1) + a[n - 1] }
*/

// Both of them overflow, and in the same way.
// @Verif ensures result == sum(a, len(a))
sum_of :: proc(a: []int) -> int {
	result := 0
	for x in a do result += x
	return result
}

// This one only has the exact sum if that fits.
// @Verif requires len(a) <= 1000 && forall i in 0..<len(a) :: -1_000_000 <= a[i] && a[i] <= 1_000_000
// @Verif ensures result == total(a, len(a))
total_of :: proc(a: []int) -> int {
	result := 0
	// @Verif invariant result == total(a, i) && -1_000_000 * i <= result && result <= 1_000_000 * i
	for i in 0..<len(a) do result += a[i]
	return result
}

/* @Verif
total_of_naturals :: lemma(a: []int, n: int) { requires forall i in 0..<n :: a[i] >= 0 ensures total(a, n) >= 0 }

next :: pred(x: int) -> int { x + 1 }
next_wraps :: lemma() { ensures next(9223372036854775807) == -9223372036854775808 }
after :: pred(x: Zahl) -> Zahl { x + 1 }
after_is_larger :: lemma(x: int) { ensures after(x) > x }

// A result has the type that is written there, whatever is calculated with inside.
last_byte :: pred(x: int) -> u8 { x }
last_byte_of_300 :: lemma() { ensures last_byte(300) == 44 }
digit :: pred(c: u8) -> Zahl { c - '0' if c <= '9' else c - 'A' + 10 }
hex_is_exact :: lemma(a, b, c: u8) { requires a == 'F' && b == 'F' && c == 'F' ensures digit(a) * 256 + digit(b) * 16 + digit(c) == 4095 }

count :: pred(a: []int, x, n: int) -> Nat { 0 if n <= 0 else count(a, x, n - 1) + (1 if a[n - 1] == x else 0) }
count_is_small :: lemma(a: []int, x: int, n: Nat) { requires n <= len(a) ensures count(a, x, n) <= n }
*/

main :: proc() {
	assert(sum_of({max(int), 1}) == min(int))
	assert(total_of({3, -1, 2}) == 4)
}
