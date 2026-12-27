package verifythis_2018_array_based_queuing_lock_1

import "core:fmt"

// odin run test/toccata/verifythis_2018_array_based_queuing_lock_1
main :: proc() {
	n := 3
	pass := make([]bool, n)
	defer delete(pass)
	state := make([]int, n)
	defer delete(state)
	tick := make([]int, n)
	defer delete(tick)
	tmap := make([]int, n)
	defer delete(tmap)

	// the initialisation loop of the original: every thread is Released with its own ticket
	for i in 0..<n {
		state[i] = 3
		tick[i] = i
		tmap[i] = i
	}
	pass[0] = true
	lock := Lock{next = 0, current = 0}

	// thread 0 holds the lock: it is released, takes the next ticket, and gets granted
	step(0, pass, state, tick, tmap, &lock, true, n)
	fmt.println("after the fetch of 0: state", state, "ticket", tick, "next", lock.next, "pass", pass)
	assert(state[0] == 0 && tick[0] == 0)
	assert(lock.next == 1)

	step(0, pass, state, tick, tmap, &lock, false, n)
	assert(state[0] == 1) // it is granted, pass[0] is true

	// it releases: the lock moves to ticket 1
	step(0, pass, state, tick, tmap, &lock, true, n)
	assert(state[0] == 2 && !pass[0])
	step(0, pass, state, tick, tmap, &lock, false, n)
	fmt.println("after release: current", lock.current, "pass", pass)
	assert(state[0] == 3 && lock.current == 1 && pass[1])

	// thread 1, which had ticket 1, takes it and is granted
	step(1, pass, state, tick, tmap, &lock, true, n)
	assert(state[1] == 0 && tick[1] == 1)
	step(1, pass, state, tick, tmap, &lock, false, n)
	assert(state[1] == 1)
	assert(tinc(1, n) == 2 && modn(4, n) == 1)
}
