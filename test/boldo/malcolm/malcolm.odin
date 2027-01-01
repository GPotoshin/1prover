package malcolm

// Malcolm's algorithm to find the radix: double precision gives 2. The loop that gives it is 'while (A != A + 1) A *= 2',
// which only ends because 2^53 + 1 is 2^53 in double precision. The clause means what Odin does, so it is true. But the proof would
// need an invariant that says that A is a power of two, and nobody has found one that Z3 can keep with the bits.

/* @Verif
ensures result == 2
*/
malcolm1 :: proc() -> f64 {
	A := 2.0
	for A != A + 1 {
		A *= 2.0
	}
	B := 1.0
	for (A + B) - A != B {
		B += 1
	}
	return B
}
