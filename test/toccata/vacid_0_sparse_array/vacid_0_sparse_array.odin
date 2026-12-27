package vacid_0_sparse_array

// Sparse arrays, from the VACID-0 benchmarks (Why3 gallery, examples/vacid_0_sparse_array.mlw).
//
// An array of 'sz' cells of which only 'card' hold something, in the first 'card' places: reading a cell that was never
// written gives the default. The three arrays are the values, for every cell the place of its value in 'values', and back.
//
//  values +-----+-+---+-+----+-+----+
//         |     |y|   |x|    |z|    |
//  index  +-----+-+---+-+----+-+----+
//         |     |1|   |0|    |2|    |
//         +-----+-+---+-+----+-+----+
//          0 1 2  n=3
//  back   +-+-+-+-------------------+
//         |a|b|c|                   |
//         +-+-+-+-------------------+
//
// The Why3 type is polymorphic ('a); the port keeps the elements in an int, with the default as a field. Why3 makes the
// three arrays with malloc(sz), a length that is known only at run time; a odin-prover struct cannot hold a slice, so the port
// gives each of them the capacity Why3 bounds them by (maxlen) and keeps the length in 'size'.

MAXLEN :: 1000

Sparse_Array :: struct {
	values: [MAXLEN]int,
	index:  [MAXLEN]int,
	back:   [MAXLEN]int,
	card:   int,
	def:    int,
	size:   int,
}

/* @Verif
// The cell i holds something: its place is in the filled part, and 'back' says it is i.
is_elt :: pred(a: Sparse_Array, i: Zahl) -> bool {
	0 <= i && i < a.size && 0 <= a.index[i] && a.index[i] < a.card && a.back[a.index[i]] == i
}

// What a cell says: its value, or the default.
value :: pred(a: Sparse_Array, i: Zahl) -> Zahl { a.values[i] if is_elt(a, i) else a.def }

// The invariant Why3 puts on the type.
is_dense :: pred(a: Sparse_Array) -> bool {
	0 <= a.card && a.card <= a.size && a.size <= MAXLEN
	&& forall i in 0..<a.card :: 0 <= a.back[i] && a.back[i] < a.size && a.index[a.back[i]] == i
}
*/

// @Verif requires 0 <= sz && sz <= MAXLEN
// @Verif ensures result.card == 0 && result.def == d && result.size == sz && is_dense(result)
create :: proc(sz: int, d: int) -> Sparse_Array {
	return Sparse_Array{card = 0, def = d, size = sz}
}

// @Verif requires is_dense(a) && 0 <= i && i < a.size
// @Verif ensures result == is_elt(a, i)
test :: proc(a: Sparse_Array, i: int) -> bool {
	return 0 <= a.index[i] && a.index[i] < a.card && a.back[a.index[i]] == i
}

// @Verif requires is_dense(a) && 0 <= i && i < a.size
// @Verif ensures result == value(a, i)
get :: proc(a: Sparse_Array, i: int) -> int {
	if test(a, i) do return a.values[i]
	return a.def
}

// Why3 proves the other cells stay as they were with a lemma about 'surjective' (map.MapInjection); that is left open here.
/* @Verif
requires 0 <= i && i < a.size && a.card < a.size && is_dense(a^)
ensures value(a^, i) == v
ensures forall j in 0..<a.size :: j != i ==> value(a^, j) == old(value(a, j))
*/
set :: proc(a: ^Sparse_Array, i: int, v: int) {
	a.values[i] = v
	if !test(a^, i) {
		a.index[i] = a.card
		a.back[a.card] = i
		a.card += 1
	}
}
