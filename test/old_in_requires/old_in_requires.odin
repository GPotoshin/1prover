package old_in_requires

import "core:fmt"
import "core:slice"

// In a requires, old(values) is the same as values. Writing a value back to its own
// position keeps every count, so this must prove without inventing a missing clone.
/* @Verif
requires 0 < range_size && range_size <= len(counts) && is_disjoint(values, counts)
requires forall value in 0..<range_size :: counts[value] == count_equal(old(values), value, 0, len(values))
ensures forall value in 0..<range_size :: count_equal(values, value, 0, len(values)) == count_equal(old(values), value, 0, len(values))
*/
old_in_requires :: proc(values, counts: []int, range_size: int) {
	position := 0
	/* @Verif
	invariant position == index && index <= len(values)
	*/
	for index in 0..<len(values) {
		values[position] = values[position]
		position += 1
	}
	assert(position == len(values))
}

main :: proc() {
	values := []int{0, 1, 1, 2}
	counts := []int{1, 2, 1}
	before_values := slice.clone(values)
	defer delete(before_values)
	old_in_requires(values, counts, 3)
	assert(slice.equal(values, before_values))
	fmt.println("ok")
}
