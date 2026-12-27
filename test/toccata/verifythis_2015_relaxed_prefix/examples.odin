package verifythis_2015_relaxed_prefix

import "core:fmt"

// odin run test/toccata/verifythis_2015_relaxed_prefix
// The three examples from the problem statement: pat = {1,3} and pat = {1,2,3} are relaxed prefixes of a = {1,3,2,3},
// pat = {1,2,4} is not.
main :: proc() {
	pat1 := [?]int{1, 3}
	pat2 := [?]int{1, 2, 3}
	pat3 := [?]int{1, 2, 4}
	a := [?]int{1, 3, 2, 3}

	assert(is_relaxed_prefix(pat1[:], a[:]))
	fmt.println("{1,3}   relaxed prefix of {1,3,2,3}:", is_relaxed_prefix(pat1[:], a[:]))
	assert(is_relaxed_prefix(pat2[:], a[:]))
	fmt.println("{1,2,3} relaxed prefix of {1,3,2,3}:", is_relaxed_prefix(pat2[:], a[:]))
	assert(!is_relaxed_prefix(pat3[:], a[:]))
	fmt.println("{1,2,4} relaxed prefix of {1,3,2,3}:", is_relaxed_prefix(pat3[:], a[:]))

	// nothing smaller than a prefix, and the empty pattern is one too: the first clause of the original
	short := [?]int{1}
	empty := [?]int{}
	assert(is_relaxed_prefix(short[:], a[:]))
	assert(is_relaxed_prefix(empty[:], a[:]))

	// a pattern one longer than the array can still be one: drop its last element and it is a itself
	long := [?]int{1, 3, 2, 3, 5}
	assert(is_relaxed_prefix(long[:], a[:]))

}
