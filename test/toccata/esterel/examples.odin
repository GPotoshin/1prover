package esterel

import "core:fmt"
import "core:math/rand"

// Compares it with the definition on a lot of sets. Run it with
//	odin run test/toccata/esterel

every_pair :: proc(p, q: Codes) -> (result: Codes) {
	for x in p do for y in q do result += {max(x, y)}
	return
}

main :: proc() {
	fmt.println("{1, 3} and {0, 2, 5}:", greatest_of_pairs({1, 3}, {0, 2, 5}))

	RUNS :: 200_000
	wrong := 0
	for n in u64(0)..<RUNS {
		p, q := n & 255, n >> 8 // all small ones, also the empty ones
		if n > 0xffff {
			p, q = rand.uint64(), rand.uint64()
			for _ in 0..<rand.int_max(6) do p &= rand.uint64()
			for _ in 0..<rand.int_max(6) do q &= rand.uint64()
		}
		a, b := transmute(Codes)p, transmute(Codes)q
		if greatest_of_pairs(a, b) != every_pair(a, b) do wrong += 1
	}
	fmt.println(RUNS, "pairs of sets,", wrong, "of them wrong")
}
