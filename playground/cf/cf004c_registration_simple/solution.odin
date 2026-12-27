package cf004c_nomap_pred

/* @Verif
requires len(ids) <= 100_000
ensures len(result) == len(ids)
ensures forall i in 0..<len(ids) :: result[i] >= 0
*/
registration_system :: proc(ids: []int) -> []int {
	out := make([]int, len(ids))
	counts: map[int]int
	/* @Verif
	invariant 0 <= i && i <= len(ids)
	invariant forall k in 0..<i :: ids[k] in counts && counts[ids[k]] >= 1
	invariant forall k in 0..<i :: out[k] >= 0
	invariant forall x: int :: x in counts ==> counts[x] >= 1
	decreases len(ids) - i
	*/
	for i in 0..<len(ids) {
		id := ids[i]
		if c, ok := counts[id]; ok {
			out[i] = c
			counts[id] = c + 1
		} else {
			out[i] = 0
			counts[id] = 1
		}
	}
	return out
}
