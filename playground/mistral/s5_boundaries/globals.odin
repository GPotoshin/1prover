package s5_boundaries

// Isolating examples for the wall behind answers_of (choices.odin), asked for
// in C-041: iteration over an arbitrary fixed global, with LIMITS kept mutable.
// C-041 warns that the initial values cannot justify a claim about what the
// loop reads later, so the mutable global stays mutable and bump() changes it.

// The mutable global fixed array: the shape of choices.LIMITS.
LIMITS := [3]int{30, 170, 1000}

// An immutable constant, for contrast.
CONST_LIMITS :: [3]int{30, 170, 1000}

// A read-only table, for contrast with the proven `middle` guard.
@(rodata) RO_LIMITS := [3]int{30, 170, 1000}

// Iterating the mutable global: the shape of answers_of's `for limit, i in LIMITS`.
// The clause states what the initial values would justify; the global is mutable,
// so the claim is only sound if the prover refuses to fold those values.
// @Verif ensures result == 1200
sum_mutable :: proc() -> (result: int) {
	for limit in LIMITS do result += limit
	return
}

// @Verif ensures result == 1200
sum_constant :: proc() -> (result: int) {
	for limit in CONST_LIMITS do result += limit
	return
}

// @Verif ensures result == 1200
sum_rodata :: proc() -> (result: int) {
	for limit in RO_LIMITS do result += limit
	return
}

// @Verif ensures result == 3
len_mutable :: proc() -> (result: int) { result = len(LIMITS); return }

// @Verif ensures result == 30
first_mutable :: proc() -> (result: int) { result = LIMITS[0]; return }

// Someone else changes the global between a claim and a read.
bump :: proc() { LIMITS[0] = 999 }

main :: proc() {
	// recursive.odin, executed in real Odin.
	leaf := Node{value = 7}
	tree := Node{value = 1, children = {Node{value = 2}, Node{value = 3, children = {leaf}}}}
	assert(sum_children(tree) == 2 + 3)
	assert(sum_children(Node{value = 1}) == 0)
	assert(count_all(tree) == 4)
	link := &Link{value = 1, inside = &Link{value = 2}}
	assert(depth(link) == 2)

	// globals.odin, executed in real Odin.
	assert(sum_mutable() == 1200)
	assert(sum_constant() == 1200)
	assert(sum_rodata() == 1200)
	assert(len_mutable() == 3)
	assert(first_mutable() == 30)
	bump()
	// After the mutation the initial values justify nothing: the reads change.
	assert(first_mutable() == 999)
	assert(sum_mutable() == 999 + 170 + 1000)
}
