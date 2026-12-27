package combinators

import "core:fmt"

// odin run test/toccata/combinators
main :: proc() {
	S, K := new_clone(Term{kind = .S}), new_clone(Term{kind = .K})
	is_same :: proc(a, b: ^Term) -> bool {
		if a == nil || b == nil do return a == b
		return a.kind == b.kind && is_same(a.f, b.f) && is_same(a.x, b.x)
	}
	assert(is_same(value_of(apply(apply(K, S), K)), S))
	assert(is_same(value_of(apply(apply(apply(S, K), K), S)), S)) // S K K is the identity
	// a row of n + 1 Ks that begins on the left becomes K, or K K if n is odd
	row := K
	for n in 1..=9 {
		row = apply(row, K)
		assert(is_same(value_of_Ks(row), K if n % 2 == 0 else apply(K, K)))
	}
	fmt.println("ok")
}
