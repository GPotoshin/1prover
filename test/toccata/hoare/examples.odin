package hoare

import "core:fmt"
import "core:slice"

// Hoare's algorithm 63 (partition), 64 (quicksort) and 65 (find), from the Communications of the ACM
// of July 1961. After partition nothing before i is greater than anything after j, so quicksort only
// has to sort the two parts and find only has to look in the one part it can be in.
// partition starts at a place that is picked at random, so i and j are not printed: what is printed
// is the same in every run.
// odin run test/toccata/hoare
main :: proc() {
	original := []int{5, 2, 9, 1, 5, 6}

	// partition puts the same numbers in another order, and nothing on the left of i is greater than
	// anything on the right of j
	a := slice.clone(original)
	i, j := partition(a, 0, len(a) - 1)
	sorted_once := slice.clone(original)
	slice.sort(sorted_once)
	after := slice.clone(a)
	slice.sort(after)
	assert(slice.equal(sorted_once, after))
	if i > j + 1 do for p in 0 ..< i do for q in j + 1 ..< len(a) do assert(a[p] <= a[q])

	// quicksort sorts all of it, and only ever touches the part it is given
	b := slice.clone(original)
	quicksort(b, 0, len(b) - 1)
	fmt.println(b)
	assert(slice.equal(b, sorted_once))
	part := slice.clone(original)
	quicksort(part, 2, 3)
	assert(part[0] == 5 && part[1] == 2 && part[2] <= part[3] && part[4] == 5 && part[5] == 6)

	// find leaves at k what would be there if all of it was sorted
	for k in 0 ..< len(original) {
		c := slice.clone(original)
		find(c, 0, len(c) - 1, k)
		assert(c[k] == sorted_once[k])
	}
	c := slice.clone(original)
	find(c, 0, len(c) - 1, 4)
	fmt.println("the fifth one is", c[4])
	assert(c[4] == 6)

	// one element is already where it belongs
	single := []int{7}
	find(single, 0, 0, 0)
	quicksort(single, 0, 0)
	assert(single[0] == 7)
}
