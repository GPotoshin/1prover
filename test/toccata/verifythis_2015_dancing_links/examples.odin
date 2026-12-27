package verifythis_2015_dancing_links

import "core:fmt"

// odin run test/toccata/verifythis_2015_dancing_links
//
// The circle 0 -> 1 -> 2 -> 0 is prev = [2, 0, 1] and next = [1, 2, 0]: prev[i] and next[i] are the neighbours of i.
// Taking 1 out leaves 0 -> 2 -> 0, and putting it back gives the circle again, which is the whole point of the technique.
main :: proc() {
	prev := [?]int{2, 0, 1}
	next := [?]int{1, 2, 0}
	circle := [?]int{0, 1, 2}

	fmt.println("before      prev", prev, "next", next)
	assert(next[prev[0]] == 0 && prev[next[0]] == 0)
	assert(next[prev[1]] == 1 && prev[next[1]] == 1)

	// the ghost `s` of the original is the circle without i
	rest := [?]int{0, 2}
	remove(prev[:], next[:], 1, rest[:])
	fmt.println("after remove prev", prev, "next", next)
	assert(prev == [3]int{2, 0, 0} && next == [3]int{2, 2, 0})
	// the neighbours of 1 now point at each other, which is `valid_out`, and 1 is out of the list
	assert(next[prev[1]] == next[1] && prev[next[1]] == prev[1])
	assert(next[2] == 0 && prev[2] == 0)

	put_back(prev[:], next[:], 1, rest[:])
	fmt.println("after put    prev", prev, "next", next)
	assert(prev == [3]int{2, 0, 1} && next == [3]int{1, 2, 0})
	assert(next[prev[1]] == 1 && prev[next[1]] == 1)

	// the circle is a circle again: walking next three times from 0 comes back to 0
	at := 0
	for i in 0 ..< len(circle) do at = next[at]
	assert(at == 0)
}
