package add_list

import "core:fmt"

/*
A list of integers and floats, summed in two ways, recursively and with a loop. Port of the Why3 example "add_list"
from the Toccata gallery, https://toccata.gitlabpages.inria.fr/toccata/gallery/add_list.en.html, after the Why3 source
https://github.com/kit-ty-kate/why3/blob/master/examples/add_list.mlw.

Why3 sums exact reals, where 3.3 + 1.4 = 4.7. Odin calculates with f64, which rounds, so here 3.3 + 1.4 is
4.699999999999999, and the two ways can even give different float sums. Only the integer sum is claimed formally, and
exactly; the float sum is tested at run time in main, because odin-prover cannot claim exact-real equality or an error bound
for f64.
*/

EPS :: 1.0 / (1 << 53) // how far one float addition can be from the exact one, relative to it; used in the tests

// One element of the list, as in the Why3 type `or_integer_float = Integer int | Real real`.
Integer :: struct { value: int }
Floating :: struct { value: f64 }
Or_Integer_Float :: union { Integer, Floating }

List :: struct {
	value: Or_Integer_Float,
	next: ^List,
}

/* @Verif
// What one element adds to the integer sum.
int_of :: pred(v: Or_Integer_Float) -> int {
	switch part in v {
	case Integer:  part.value
	case Floating: 0
	case nil:      0
	}
}
// The integer sum over the whole list. It calculates with int and so overflows exactly when the code does.
add_int :: pred(l: ^List) -> int { 0 if l == nil else int_of(l.value) + add_int(l.next) }
*/

// The recursive sum, as in the Why3 module AddListRec. Only the integer sum is claimed; the float sum is not.
// @Verif ensures si == add_int(l)
sum_rec :: proc(l: ^List) -> (si: int, sf: f64) {
	if l == nil do return 0, 0.0
	a, b := sum_rec(l.next)
	switch v in l.value {
	case Integer:  return v.value + a, b
	case Floating: return a, v.value + b
	}
	return a, b // an element without a value adds nothing
}

// The same sum with a loop, as in the Why3 module AddListImp; its `while True` with a Break exception is a loop over
// the list here. Only the integer sum is claimed; the float sum is not.
// @Verif ensures si == add_int(l)
sum_imp :: proc(l: ^List) -> (si: int, sf: f64) {
	ll := l
	// @Verif invariant si + add_int(ll) == add_int(l)
	for ll != nil {
		switch v in ll.value {
		case Integer:  si += v.value
		case Floating: sf += v.value
		}
		ll = ll.next
	}
	return
}

// Builds a list from a slice, for the tests.
list_of :: proc(values: []Or_Integer_Float) -> ^List {
	l: ^List = nil
	for i := len(values) - 1; i >= 0; i -= 1 do l = new_clone(List{values[i], l})
	return l
}

main :: proc() {
	// The example from the Why3 main: integers 5, 8, 9 and floats 3.3, 1.4. The integer sum is exactly 22.
	l := list_of([]Or_Integer_Float{Integer{5}, Floating{3.3}, Integer{8}, Floating{1.4}, Integer{9}})
	si, sf := sum_rec(l)
	assert(si == 22)
	assert(abs(sf - 4.7) < 1.0e-9) // 3.3 + 1.4 rounds to 4.699999999999999, not to 4.7 as in Why3
	si, sf = sum_imp(l)
	assert(si == 22)
	assert(abs(sf - 4.7) < 1.0e-9)

	// Edge cases: the empty list, only integers, and one element.
	empty: ^List = nil
	si, sf = sum_rec(empty)
	assert(si == 0 && sf == 0.0)
	si, sf = sum_imp(empty)
	assert(si == 0 && sf == 0.0)
	only_ints := list_of([]Or_Integer_Float{Integer{4}, Integer{5}, Integer{6}})
	si, sf = sum_rec(only_ints)
	assert(si == 15 && sf == 0.0)
	si, sf = sum_imp(only_ints)
	assert(si == 15 && sf == 0.0)
	one := list_of([]Or_Integer_Float{Floating{2.5}})
	si, sf = sum_rec(one)
	assert(si == 0 && sf == 2.5)

	// Floats that are exactly representable sum exactly.
	exact := list_of([]Or_Integer_Float{Integer{1}, Floating{0.5}, Integer{2}, Floating{0.25}})
	si, sf = sum_rec(exact)
	assert(si == 3 && sf == 0.75)
	si, sf = sum_imp(exact)
	assert(si == 3 && sf == 0.75)

	// The two ways can give different float sums, because rounding depends on the order of the additions. This is why no
	// exact float sum is claimed in a clause, only tested here at run time.
	order := list_of([]Or_Integer_Float{Floating{1.0}, Floating{1.0e16}, Floating{-1.0e16}})
	_, rec_sf := sum_rec(order)
	_, imp_sf := sum_imp(order)
	assert(rec_sf == 1.0) // 1.0 + (1e16 + -1e16)
	assert(imp_sf == 0.0) // (1.0 + 1e16) + -1e16
	// The exact sum is 1.0, and both results are within a rounding error bound.
	assert(abs(rec_sf - 1.0) <= 2 * EPS * 2.0e16)
	assert(abs(imp_sf - 1.0) <= 2 * EPS * 2.0e16)

	fmt.println("add_list: all assertions hold")
}
