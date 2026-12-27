package gnome_sort

import "core:fmt"
import "core:slice"

// Sort by going back and forth: step on while the two in hand are in order, step back and swap when
// they are not. The run checks that what comes out is sorted and has the same elements as before.
// odin run test/toccata/gnome_sort
main :: proc() {
	for input in ([][]int{
		{},
		{1},
		{2, 1, 3},
		{-5, 4, -5, 0},
		{7, 3, 1, 2, 5},
		{53, 91, 17, -5, 413, 42, 69, 6},
	}) {
		got := slice.clone(input)
		gnome_sort(got)
		fmt.println(got)
		assert(len(got) == len(input))
		for i in 1 ..< len(got) do assert(got[i - 1] <= got[i])
		// the same elements: sorted by someone else, the two agree element by element
		want := slice.clone(input)
		slice.sort(want)
		assert(slice.equal(got, want))
	}

	a := [6]int{4, 3, 2, 1, 0, -1}
	gnome_sort(a[:])
	assert(a == [6]int{-1, 0, 1, 2, 3, 4})
}
