package main

import "core:testing"

@(test)
test_partial_answers :: proc(t: ^testing.T) {
	checks := [2]int{1, 2}
	attempt := Attempt{checks = checks[:]}
	defer delete(attempt.received)
	width :: size_of(Answer)
	testing.expect(t, width == 18)
	for n in 0..=2*width+1 {
		payload := after_answers(attempt)
		testing.expect(t, len(payload) == max(0, n - 2*width))
		if len(payload) > 0 do testing.expect(t, payload[0] == 3)
		for index in ([]int{min(int), -1, 0, 1, 2, max(int)}) {
			answer, ok := answer_for(attempt, index)
			testing.expect(t, ok == (index >= 0 && index < n/width))
			if ok do testing.expect(t, answer.kind == byte(index+1))
			else do testing.expect(t, answer.kind == UNKNOWN)
		}
		append(&attempt.received, byte(n/width+1) if n%width == 0 else 0)
	}
}
