package self_leave_out_int
// A copy of odin-prover's own leave_out_int kernel. The point is not the algorithm but that the verifier
// can prove a procedure that builds and shrinks a dynamic slice.
/* @Verif
requires is_disjoint(all, without)
requires len(without) <= len(all)
requires forall k in 0..<len(without) :: exists j in 0..<len(all) :: all[j] == without[k]
ensures len(next) == 0 || (len(next) >= 1 && len(next) <= len(without) + 1)
*/
leave_out_int :: proc(all, without: []int, is_same: bool) -> (tried: int, next: []int) {
	kept: [dynamic]int
	for x in without {
		append(&kept, x)
	}
	position := 0
	if len(kept) > 0 {
		tried = kept[len(kept)-1]
		found := false
		for x, i in all {
			if x == tried {
				position = i
				found = true
				break
			}
		}
		if !found do return tried, nil
		position += 1
		if !is_same do pop(&kept)
	}
	if position == len(all) do return tried, nil
	append(&kept, all[position])
	return tried, kept[:]
}


main :: proc() {
	all := []int{1, 2, 3}

	tried, next := leave_out_int(all, []int{2}, true)
	assert(tried == 2)
	assert(len(next) == 2 && next[0] == 2 && next[1] == 3)

	tried, next = leave_out_int(all, []int{2}, false)
	assert(tried == 2)
	assert(len(next) == 1 && next[0] == 3)

	tried, next = leave_out_int(all, []int{3}, true)
	assert(tried == 3)
	assert(len(next) == 0)

	tried, next = leave_out_int(all, []int{}, true)
	assert(tried == 0)
	assert(len(next) == 1 && next[0] == 1)

	empty: []int
	tried, next = leave_out_int(empty, []int{}, true)
	assert(tried == 0)
	assert(len(next) == 0)
}
