package cf004c

/* @Verif
count_val :: pred(a: []int, n: int, x: int) -> int {
	0 if n <= 0 else (1 if a[n - 1] == x else 0) + count_val(a, n - 1, x)
}
*/

/* @Verif
requires len(ids) <= 100_000
ensures len(result) == len(ids)
ensures forall i in 0..<len(ids) :: result[i] == count_val(ids, i, ids[i])
*/
registration_system :: proc(ids: []int) -> []int {
	out := make([]int, len(ids))
	counts: map[int]int
	/* @Verif
	invariant 0 <= i && i <= len(ids)
	invariant forall k in 0..<i :: out[k] == count_val(ids, k, ids[k])
	invariant forall x: int :: x in counts ==> counts[x] == count_val(ids, i, x)
	invariant forall k in 0..<i :: ids[k] in counts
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
