package self_leave_out

import "core:slice"

/* @Verif
ensures len(without) == 0 && len(all) == 0 ==> next == nil
ensures len(all) > 0 && len(without) == 0 ==> len(next) == 1 && next[0] == all[0]
*/
leave_out_generic :: proc(all, without: []$T, is_same: bool) -> (tried: T, next: []T) {
	kept: [dynamic]T
	append(&kept, ..without)
	position := 0
	if len(kept) > 0 {
		tried = kept[len(kept)-1]
		position, _ = slice.linear_search(all, tried)
		position += 1
		if !is_same do pop(&kept)
	}
	if position == len(all) do return tried, nil
	append(&kept, all[position])
	return tried, kept[:]
}

/* @Verif
requires len(without) <= len(all)
requires forall k in 0..<len(without) :: exists j in 0..<len(all) :: all[j] == without[k]
ensures next == nil || (len(next) <= len(without) + 1 && len(next) >= 1)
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
