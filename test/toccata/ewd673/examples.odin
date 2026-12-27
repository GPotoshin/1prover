package ewd673

import "core:fmt"

/*
Dijkstra's EWD 673, "On weak and strong termination". The procedure has no result at all: the whole
of what the Why3 example says is that the loop ends, although nothing can say how many rounds it
has, because y gets any number at all each time x gets smaller.
odin run test/toccata/ewd673
*/
main :: proc() {
	// only calls with x at 0 finish: when x is above 0 the loop gives y a number up to max(int) and
	// then counts it down one at a time, so it comes back only after about 2^62 rounds.
	rounds := 0
	s(0, 0) // nothing to do at all
	rounds += 1
	s(0, 3) // y counts down from 3
	rounds += 1
	s(0, 1000) // y counts down from 1000
	rounds += 1
	fmt.println(rounds, "calls came back")
	// each count above comes after its call, so this says that all three of them ended
	assert(rounds == 3)
}
