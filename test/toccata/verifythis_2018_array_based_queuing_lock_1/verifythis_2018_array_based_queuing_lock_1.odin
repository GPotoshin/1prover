package verifythis_2018_array_based_queuing_lock_1

// VerifyThis 2018: array-based queuing lock, first solution (Why3 gallery,
// examples/verifythis_2018_array_based_queuing_lock_1.mlw).
//
// Every thread takes a ticket from `next` (mod n), waits until pass[ticket] is true, and on release passes the lock to
// the next ticket. Why3 models the threads as a state machine (AcqFetched, Granted, RelSet, Released) over arrays of
// state and ticket, with a scheduler that picks the thread of each step; here the state is an int in that order and the
// scheduler's choice is a parameter of step, so the example can drive it.
//
// Why3's `bounded_int` wraps at k * n and its `ticket` is a value in 0..<n; both are ints here, with the same modulus.

// The two counters of the original: `next` (the ticket to hand out) and `current` (the one that holds the lock).
Lock :: struct {
	next:    int,
	current: int,
}

/* @Verif
// state codes of the original: 0 AcqFetched, 1 Granted, 2 RelSet, 3 Released, all with a ticket.
acq_fetched :: pred(st: int) -> bool { st == 0 }
granted :: pred(st: int) -> bool { st == 1 }
rel_set :: pred(st: int) -> bool { st == 2 }
released :: pred(st: int) -> bool { st == 3 }

// exactly one place of pass is true, at the current ticket.
one_passer :: pred(pass: []bool, current: Zahl) -> bool {
	0 <= current && current < len(pass) && pass[current] &&
	forall i in 0..<len(pass) :: pass[i] ==> i == current
}

// the table tmap is a permutation of 0..<n.
tmap_ok :: pred(tmap: []int) -> bool {
	forall i in 0..<len(tmap) :: 0 <= tmap[i] && tmap[i] < len(tmap) &&
	forall i in 0..<len(tmap), j in 0..<len(tmap) :: i != j ==> tmap[i] != tmap[j]
}
*/

// mod n, of a value that is not negative.
// @Verif requires 0 <= v && 0 < n
// @Verif ensures 0 <= result && result < n
modn :: proc(v: int, n: int) -> (result: int) {
	if n <= 0 {
		return 0
	}
	return v % n
}

// the ticket after this one, which is the next to be granted.
// @Verif requires 0 < n && 0 <= t && t < n
// @Verif ensures 0 <= result && result < n
tinc :: proc(t: int, n: int) -> (result: int) {
	if n <= 0 {
		return 0
	}
	return (t + 1) % n
}

// One step of thread id, as in the match of the original's main loop. `release` is the answer of acqrel.
// @Verif requires 0 <= id && id < len(state) && len(state) == len(tick) && len(tmap) == len(state)
// @Verif requires len(pass) == len(state) && 0 < n && n == len(state)
// @Verif requires is_disjoint(state, tick) && is_disjoint(state, tmap) && is_disjoint(tick, tmap)
// @Verif requires is_disjoint(pass, state) && is_disjoint(pass, tick) && is_disjoint(pass, tmap)
// @Verif requires forall i in 0..<len(state) :: 0 <= tick[i] && tick[i] < n && 0 <= tmap[i] && tmap[i] < n
// @Verif requires 0 <= l.next && l.next < n * n && 0 <= l.current && l.current < n
step :: proc(id: int, pass: []bool, state: []int, tick: []int, tmap: []int, l: ^Lock, release: bool, n: int) {
	if state[id] == 0 {
		// AcqFetched ticket: granted as soon as pass says so.
		if pass[tick[id]] {
			state[id] = 1
		}
	} else if state[id] == 1 {
		// Granted ticket: releasing sets pass to false.
		if release {
			state[id] = 2
			pass[tick[id]] = false
		}
	} else if state[id] == 2 {
		// RelSet ticket: released, and the lock goes on to the next ticket.
		t := tinc(tick[id], n)
		state[id] = 3
		pass[t] = true
		l.current = t
	} else {
		// Released told: take the next ticket, and swap the released places if needed.
		if release {
			t := modn(l.next, n)
			id2 := tmap[t]
			if state[id2] == 3 {
				tick[id2] = tick[id]
				state[id2] = 3
				tmap[t] = id
				tmap[tick[id]] = id2
			}
			state[id] = 0
			tick[id] = t
			l.next = (l.next + 1) % (n * n)
		}
	}
}
