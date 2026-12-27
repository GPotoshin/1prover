package rightmostbittrick

// The rightmost bit trick (Why3 gallery, examples/rightmostbittrick.mlw), on a 64-bit word.
//
// 'x & -x' keeps only the lowest set bit of x. Why3 proves it with the bitvector library: eq_sub a zeros 0 n says the bits
// below n are zero, eq_sub result zeros (p+1) (63-p) says the bits above p are zero, and nth a p says bit p is set.
//
// A mask selects all bits below n. At n == 64 the shift yields zero,
// and subtracting one produces all ones. Shifting by n+1 drops the
// selected bit and all lower bits, leaving exactly those above it.

/* @Verif
bit :: pred(x: u64, i: Zahl) -> bool { x >> i & 1 == 1 }

// eq_sub x zeros 0 n: no bit below n is set
zeros_below :: pred(x: u64, n: Zahl) -> bool { x & (u64(1) << n - 1) == 0 }

// eq_sub x zeros (n+1) (63-n): no bit above n is set
zeros_above :: pred(x: u64, n: Zahl) -> bool { x >> (n + 1) == 0 }
*/

// rightmost_position_set: the first set bit of a, from the bottom
/* @Verif
requires a != 0
ensures 0 <= result && result < 64
ensures zeros_below(a, result)
ensures bit(a, result)
*/
rightmost_position_set :: proc(a: u64) -> int {
	i := 0
	/* @Verif
	invariant 0 <= i && i <= 64
	invariant zeros_below(a, i)
	decreases 64 - i
	*/
	for i < 64 && a >> uint(i) & 1 == 0 {
		i += 1
	}
	return i
}

// rightmost_bit_trick: x & -x, and the ghost p of the Why3 program is the second result here
/* @Verif
requires x != 0
ensures 0 <= p && p < 64
ensures zeros_below(x, p)
ensures bit(x, p)
ensures result != 0
ensures result & (result - 1) == 0
ensures result <= x
ensures zeros_above(result, p)
ensures bit(result, p)
*/
rightmost_bit_trick :: proc(x: u64) -> (result: u64, p: int) {
	p = rightmost_position_set(x)
	return x & (~x + 1), p
}
