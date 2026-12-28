package resizable_array

// Resizable arrays (Why3 gallery, examples/resizable_array.mlw). The original keeps `dummy`, `length` and an array that is
// at least as long as `length`, and the cells past `length` are all the dummy value; growing allocates twice as much,
// shrinking fills the rest with the dummy. The stored array is a `[dynamic]int`, which is what Odin has for room that grows.

RArray :: struct {
	dummy:  int,
	length: int,
	data:   [dynamic]int,
}

/* @Verif
tail_is_dummy :: pred(r: ^RArray) -> bool { r != nil && 0 <= r.length && r.length <= len(r.data) && forall i in r.length..<len(r.data) :: r.data[i] == r.dummy }
*/

// The `make` of the original; renamed because `make` is Odin's.
/* @Verif
requires len >= 0
ensures result.dummy == dummy && result.length == len
ensures len(result.data) == len
ensures forall i in 0..<len :: result.data[i] == dummy
*/
make_rarray :: proc(len: int, dummy: int) -> RArray {
	data: [dynamic]int
	for i := 0; i < len; i += 1 {
		append(&data, dummy)
	}
	return RArray{dummy, len, data}
}

/* @Verif
requires r != nil && 0 <= i && i < r.length && r.length <= len(r.data)
ensures result == r.data[i]
*/
get :: proc(r: ^RArray, i: int) -> int {
	return r.data[i]
}

/* @Verif
requires r != nil && 0 <= i && i < r.length && r.length <= len(r.data)
ensures r.data[i] == v
ensures r.length == old(r.length)
ensures forall k in 0..<len(r.data) :: k != i ==> r.data[k] == old(r.data)[k]
*/
set :: proc(r: ^RArray, i: int, v: int) {
	r.data[i] = v
}

// The original's `resize`, renamed because Odin's builtin `resize` takes the cells: grow to the larger of len and twice the room there is, and copy; or fill the tail with the dummy and keep
// the room. Either way `length` becomes len.
/* @Verif
requires tail_is_dummy(r) && 0 <= new_len
ensures tail_is_dummy(r)
ensures r.length == new_len
ensures forall i in 0..<old(r.length) :: i < new_len ==> r.data[i] == old(r.data)[i]
*/
resize_to :: proc(r: ^RArray, new_len: int) {
	room := len(r.data)
	if new_len > room {
		// Odin's `resize` is the name of this very procedure, so the room is added one cell at a time
		target := new_len
		if room <= max(int) / 2 do target = max(new_len, 2 * room)
		for i := room; i < target; i += 1 {
			append(&r.data, r.dummy)
		}
	} else {
		for i := new_len; i < room; i += 1 {
			r.data[i] = r.dummy
		}
	}
	r.length = new_len
}

// The original's `append`, renamed because Odin's builtin `append` adds a cell.
/* @Verif
requires tail_is_dummy(r1) && tail_is_dummy(r2)
requires r1 != r2 && is_disjoint(r1.data, r2.data)
requires r2.length <= max(int) - r1.length
ensures r1.length == old(r1.length) + r2.length
ensures forall i in 0..<old(r1.length) :: r1.data[i] == old(r1.data)[i]
ensures forall i in old(r1.length)..<r1.length :: r1.data[i] == r2.data[i - old(r1.length)]
*/
append_to :: proc(r1, r2: ^RArray) {
	n1 := r1.length
	resize_to(r1, r1.length + r2.length)
	for i := 0; i < r2.length; i += 1 {
		r1.data[n1 + i] = r2.data[i]
	}
}
