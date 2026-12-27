package main

import "core:testing"

@(test)
test_repeated_attempts :: proc(t: ^testing.T) {
	l := new(Learned)
	defer free(l)
	records := []Recorded{
		{theorem = "first", tries = {
			{kind = 0, milliseconds = 1000},
			{kind = 1, milliseconds = 15, is_proved = true},
			{kind = 0, milliseconds = 18, before = 2, is_proved = true},
		}},
		{theorem = "second", tries = {{kind = 0, milliseconds = 10, is_proved = true}}},
	}
	make_table(l, records)
	testing.expect(t, l.cases[0][0] == -1000 && l.cases[0][1] == 15)
	testing.expect(t, l.cases[1][0] == 20 && l.cases[1][1] == 0)
	testing.expect(t, l.cases[2][0] == 10 && l.weights[2] == 1)
	testing.expect(t, l.usual[0][0] == f32(2) / 3)

	paused, once := Outlook{model = l, weights = l.weights}, Outlook{model = l, weights = l.weights}
	for ms in ([]u32{15, 15, 30, 60, 30}) do note_failure(&paused, 0, ms)
	note_failure(&once, 0, 60)
	testing.expect(t, paused.weights == once.weights)
	testing.expect(t, paused.weights[0] == 1 && paused.weights[1] == SOFT && paused.weights[2] == SOFT)
	note_failure(&paused, 1, 15)
	testing.expect(t, paused.weights[0] == SOFT && paused.weights[1] == SOFT)
}

@(test)
test_replay_without_a_proof :: proc(t: ^testing.T) {
	l := new(Learned)
	defer free(l)
	one := Recorded{tries = {{kind = 0, milliseconds = 12, is_proved = true}}}
	o := Outlook{model = l}
	elapsed, proved := time_until_proof(one, &o)
	testing.expect(t, !proved && elapsed == 0) // no attempt has a positive rate
	make_table(l, {one})
	o = Outlook{model = l, weights = l.weights}
	o.likely[0][0] = 1
	elapsed, proved = time_until_proof(one, &o)
	testing.expect(t, proved && elapsed == 12 + A_PROCESS)
	one.tries[0].is_proved = false
	elapsed, proved = time_until_proof(one, &o)
	testing.expect(t, !proved && elapsed == 12 + A_PROCESS)
}
