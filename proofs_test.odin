package main

import "core:testing"

@(test)
test_reachable_candidates :: proc(t: ^testing.T) {
	context.allocator = context.temp_allocator
	// Candidate 3 needs 2 and 1 through separate checks. 2 needs 3
	// again. Candidate 4 only helps a goal that has already closed.
	checks := []Check{{candidate = 2}, {candidate = 3}, {candidate = 3}, {candidate = 4}, {}, {}}
	guards := [][]int{{3}, {2}, {1}, {4}, {3}, {4}}
	needed := reachable_candidates(guards, []int{4}, checks, 5)
	testing.expect(t, !needed[0] && needed[1] && needed[2] && needed[3] && !needed[4])
	all := reachable_candidates(guards, []int{4, 5}, checks, 5)
	testing.expect(t, all[1] && all[2] && all[3] && all[4])
	none := reachable_candidates(guards, nil, checks, 5)
	for flag in none do testing.expect(t, !flag)
}
