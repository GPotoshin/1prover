package fib_memo

import "core:fmt"

// Fibonacci with a table of what is known already. The table is the pointer that goes along the
// recursion, and asking twice for the same number is cheap the second time.
// odin run test/toccata/fib_memo
main :: proc() {
	known: map[int]int
	fmt.println(fibonacci(&known, 10), fibonacci(&known, 30))
	assert(fibonacci(&known, 10) == 55 && fibonacci(&known, 30) == 832040)

	// 0 and 1 are answered without the table, and 2 to 30 are the ones that were worked out
	assert(fibonacci(&known, 0) == 0 && fibonacci(&known, 1) == 1)
	assert(len(known) == 29)
	fmt.println(len(known), "of 31 numbers are in the table")

	// the answers don't change when they come from the table instead of from counting again
	assert(fibonacci(&known, 30) == 832040 && len(known) == 29)
	assert(fibonacci(&known, 1) == 1 && len(known) == 29)
}
