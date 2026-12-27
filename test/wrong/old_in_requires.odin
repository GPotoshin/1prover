package wrong

// The requires mentions old(values), but the loop replaces every value with zero.
// Counts are not preserved unless the input was already zero.
/* @Verif
requires 0 < range_size && is_disjoint(values, counts)
requires forall value in 0..<range_size :: counts[value] == count_equal(old(values), value, 0, len(values))
ensures forall value in 0..<range_size :: count_equal(values, value, 0, len(values)) == count_equal(old(values), value, 0, len(values))
*/
old_in_requires_wrong :: proc(values, counts: []int, range_size: int) {
	position := 0
	/* @Verif
	invariant position <= len(values)
	*/
	for index in 0..<len(values) {
		values[position] = 0
		position += 1
	}
	assert(position == len(values))
}
