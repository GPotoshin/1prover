package triangle

import "core:math"

// Area of a triangle, needle-like ones included: Kahan's algorithm (Boldo, Goldberg's bound improved).
// The C contract is `requires 0 <= c <= b <= a && a <= b + c && a <= 0x1p255;
// ensures 0x1p-513 < \result ==> \abs(\result - S(a,b,c)) <= (4.75*0x1p-53 + 33*0x1p-106)*S(a,b,c)`, with
// S(a,b,c) = sqrt(s*(s-a)*(s-b)*(s-c)) and s = (a+b+c)/2. The bound is about rounding, so it cannot be said here; what can be
// said is that the result is that formula, which is the identity of the implementation. The clause calls math.sqrt too:
// a clause that says 'sqrt' makes the run library fail with "Undeclared name: sqrt", because the exact sqrt of reals.odin is
// known to the prover and not to Odin.

// The clause that was wanted here, and why it is not here:
//
//   requires 0 <= c && c <= b && b <= a && a <= b + c
//   ensures result == 0.25*sqrt((a + (b + c)) * (a + (b - c)) * (c + (a - b)) * (c - (a - b)))
//
// 'sqrt' in a clause is the exact square root of reals.odin and the prover knows it, but the clause is also compiled into the run
// library to make examples, and there 'sqrt' is not declared: "12440 runs of the code can't tell: Odin says: Undeclared name: sqrt".
// 'math.sqrt' is the other way round: known to Odin, not to a clause ("'math.sqrt' isn't known here"). So this example is ported
// without a clause until the exact real functions get a shim in running/support.odin. See ../FRICTIONS.md.
triangle :: proc(a, b, c: f64) -> f64 {
	return 0.25*math.sqrt((a + (b + c)) * (a + (b - c)) * (c + (a - b)) * (c - (a - b)))
}
