package kleene_algebra

import "core:fmt"

/*
The closure of a few small relations. Why3's RelAlgebra is over an abstract set and cannot be run;
here a relation is a matrix, so the values of the algebra can be looked at:

	- a chain 0 -> 1 -> 2 -> 3, whose closure is 0 <= 1 <= 2 <= 3 with every vertex on itself
	- a cycle 0 -> 1 -> 2 -> 0, whose closure is everything
	- the empty relation on two vertices, whose closure is the diagonal

and each is compared with the other routes to the same relation that the source has: the loop of
`star`, the sum of the powers of `sum_pow`, and `power` one at a time.
*/

// The same entries, for comparing two relations of the same dimension.
same :: proc(s1, s2: []bool) -> bool {
	if len(s1) != len(s2) do return false
	for entry, i in s1 do if entry != s2[i] do return false
	return true
}

// odin run test/toccata/kleene_algebra
main :: proc() {
	// A chain: 0 -> 1 -> 2 -> 3.
	n := 4
	chain := make([]bool, n * n)
	chain[0 * n + 1] = true
	chain[1 * n + 2] = true
	chain[2 * n + 3] = true

	reach := star(chain, n)
	fmt.println("chain:      row of 0 is", post(reach, n, 0))
	assert(reach[0 * n + 3], "0 reaches 3 through the chain")
	assert(!reach[3 * n + 0], "the chain goes one way only")
	for i in 0..<n do assert(reach[i * n + i], "the closure is reflexive, which is Star_0")
	assert(reach[0 * n + 1], "1 is one step from 0")

	// one + x + x^2 + x^3 is what sum_pow gives, and the source's `sum_pow x 0 (n + 1)`.
	sum := sum_pow(chain, n, 0, n + 1)
	assert(same(sum, reach), "sum_pow x 0 (n + 1) is the closure")

	// `star_star` and `star_mul_star` of module KleeneAlgebra: the closure of the closure is itself.
	twice := star(reach, n)
	assert(same(twice, reach), "the closure is idempotent")
	product := mul(reach, reach, n)
	assert(same(product, reach), "and !x * !x = !x")

	// `x ^ 0` is one, `x ^ 1` is x, and a chain of three edges has nothing in `x ^ 4`.
	p0 := power(chain, n, 0)
	p1 := power(chain, n, 1)
	p4 := power(chain, n, 4)
	assert(same(p0, one(n)), "x ^ 0 is the diagonal")
	assert(same(p1, chain), "x ^ 1 is x")
	assert(same(p4, zero(n)), "a chain of three edges has no walk of four")

	// `pre` is the column of a vertex: what reaches 3.
	fmt.println("chain:      reaching 3 is", pre(reach, n, 3))
	assert(pre(reach, n, 3)[0] && pre(reach, n, 3)[2], "0 and 2 reach 3")

	// A cycle: 0 -> 1 -> 2 -> 0 makes every vertex reach every other.
	n = 3
	cycle := make([]bool, n * n)
	cycle[0 * n + 1] = true
	cycle[1 * n + 2] = true
	cycle[2 * n + 0] = true
	round := star(cycle, n)
	fmt.println("cycle:      row of 0 is", post(round, n, 0))
	for i in 0..<n do for j in 0..<n do assert(round[i * n + j], "on a cycle everything reaches everything")
	// `Star_unfold_left` of module KleeneAlgebra, which for a closure of three vertices is
	// `one + x + x^2 = !x`: on a cycle the powers alternate, and both of them are there.
	unfolded := add(one(n), add(cycle, power(cycle, n, 2), n), n)
	assert(same(unfolded, round), "one + x + x * x is !x")
	// `Idem` of module Dioid
	assert(same(add(round, round, n), round), "x + x = x")
	assert(same(mul(zero(n), cycle, n), zero(n)), "zero * x = zero, which is Mul_zero_l")

	// Nothing at all on two vertices: only the diagonal is left in the closure.
	n = 2
	nothing := zero(n)
	quiet := star(nothing, n)
	fmt.println("empty:      the closure is", quiet)
	assert(same(quiet, one(n)), "the empty relation closes to the diagonal")
	assert(same(sum_pow(nothing, n, 0, n + 1), one(n)), "and sum_pow of nothing is one as well")

	fmt.println("kleene_algebra: all assertions hold")
}
