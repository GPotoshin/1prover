package muller

import "core:fmt"
import "core:slice"

// What isn't 0 in an array, in the same order, in an array of its own. The run gives it arrays with
// the zeros in the front, in the middle and nowhere at all.
// odin run test/toccata/muller
main :: proc() {
	for input in ([][]int{
		{},
		{0, 0, 0},
		{1, 2, 3},
		{0, 5, 0, 0, 7, 0, -1},
		{9, 0},
		{0, 9},
	}) {
		got := compact(input)
		fmt.println(input, "->", got)
		// what should be there: the same walk, taking the ones that aren't 0
		want: [dynamic]int
		for x in input do if x != 0 do append(&want, x)
		assert(slice.equal(got, want[:]))
		assert(len(got) == len(want)) // the new array is just as long, and no longer
	}

	// the array that was given is not touched
	a := []int{1, 0, 2}
	b := compact(a)
	assert(a[1] == 0 && slice.equal(b, []int{1, 2}))
}
