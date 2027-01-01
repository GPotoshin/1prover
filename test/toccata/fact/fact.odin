package fact

// Various programs computing the factorial (Why3 gallery, examples/fact.mlw): FactRecursive and FactImperative.
// The original uses `fact` from int.Fact; here it is the recursion that library function is defined by.

/* @Verif
fact :: func(n: Zahl) -> Nat { 1 if n <= 0 else n * fact(n - 1) }
*/

// FactRecursive: `let rec fact_rec (x:int) : int requires { x >= 0 } variant { x } ensures { result = fact x }`
// Why3's `int` is unbounded, Odin's `int` is 64 bits, so the original's `test42` needs 20! to fit: the bound is the port's.
// @Verif requires 0 <= x && x <= 20
// @Verif ensures result == fact(x)
// @Verif decreases x
fact_rec :: proc(x: int) -> int {
	if x == 0 {
		return 1
	}
	return x * fact_rec(x - 1)
}

// FactImperative: the why3 loop counts up in `y` and keeps `r = fact !y`.
// @Verif requires 0 <= x && x <= 20
// @Verif ensures result == fact(x)
fact_imp :: proc(x: int) -> int {
	y, r := 0, 1
	/* @Verif
	invariant 0 <= y && y <= x
	invariant r == fact(y)
	decreases x - y
	*/
	for y < x {
		y += 1
		r *= y
	}
	return r
}
