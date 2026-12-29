package resizable_array

// Toccata resizable_array. The header and its dynamic backing store travel
// together as two arguments so the prover can track updates and separation.
// The logical length can be smaller than the allocated, initialized room.
RArray :: struct {
	dummy:  int,
	length: int,
}

/* @Verif
tail_is_dummy :: pred(r: RArray, data: []int) -> bool {
	0 <= r.length && r.length <= len(data) &&
	forall i in r.length..<len(data) :: data[i] == r.dummy
}
*/

/* @Verif
requires n >= 0
ensures header.dummy == dummy && header.length == n
ensures len(data) == n
ensures forall i in 0..<n :: data[i] == dummy
*/
make_rarray :: proc(n: int, dummy: int) -> (header: RArray, data: [dynamic]int) {
	header = {dummy, n}
	// @Verif invariant len(data) == i && forall j in 0..<i :: data[j] == dummy
	for i in 0..<n do append(&data, dummy)
	return
}

/* @Verif
requires 0 <= i && i < r.length && r.length <= len(data)
ensures result == data[i]
*/
get :: proc(r: RArray, data: []int, i: int) -> int {
	return data[i]
}

/* @Verif
requires 0 <= i && i < r.length && r.length <= len(data)
ensures data[i] == v
ensures r.length == old(r.length)
ensures forall k in 0..<len(data) :: k != i ==> data[k] == old(data)[k]
*/
set :: proc(r: RArray, data: []int, i, v: int) {
	data[i] = v
}

/* @Verif
requires r != nil && tail_is_dummy(r^, data) && 0 <= new_len
ensures tail_is_dummy(r^, data)
ensures r.length == new_len && r.dummy == old(r.dummy)
ensures forall i in 0..<old(r.length) :: i < new_len ==> data[i] == old(data)[i]
ensures forall i in old(r.length)..<new_len :: data[i] == r.dummy
*/
resize_to :: proc(r: ^RArray, data: ^[dynamic]int, new_len: int) {
	room := len(data)
	if new_len > room {
		target := new_len
		if room <= max(int) / 2 do target = max(new_len, 2 * room)
		/* @Verif
		invariant room <= i && i <= target && len(data) == i
		invariant forall j in 0..<room :: data[j] == old(data)[j]
		invariant forall j in room..<i :: data[j] == r.dummy
		*/
		for i := room; i < target; i += 1 do append(data, r.dummy)
	} else {
		/* @Verif
		invariant forall j in 0..<new_len :: data[j] == old(data)[j]
		invariant forall j in new_len..<i :: data[j] == r.dummy
		*/
		for i in new_len..<room do data[i] = r.dummy
	}
	r.length = new_len
}

/* @Verif
requires r1 != nil && tail_is_dummy(r1^, dst) && tail_is_dummy(r2, src)
requires is_disjoint(dst, src)
requires r2.length <= max(int) - r1.length
ensures r1.length == old(r1.length) + r2.length
ensures forall i in 0..<old(r1.length) :: dst[i] == old(dst)[i]
ensures forall i in old(r1.length)..<r1.length :: dst[i] == src[i - old(r1.length)]
ensures tail_is_dummy(r1^, dst)
*/
append_to :: proc(r1: ^RArray, dst: ^[dynamic]int, r2: RArray, src: []int) {
	n1 := r1.length
	resize_to(r1, dst, n1 + r2.length)
	/* @Verif
	invariant forall k in 0..<n1 :: dst[k] == old(dst)[k]
	invariant forall k in 0..<i :: dst[n1 + k] == src[k]
	invariant tail_is_dummy(r1^, dst)
	*/
	for i in 0..<r2.length do dst[n1 + i] = src[i]
}
