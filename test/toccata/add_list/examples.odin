package add_list

import "core:fmt"

// odin run test/toccata/add_list
// The Why3 main with its asserts, plus the edge cases. Only the integer sum is claimed by a clause; the float sum is
// checked here at run time, because f64 rounds where the exact reals of Why3 do not.

EPS :: 1.0 / (1 << 53) // how far one float addition can be from the exact one, relative to it; used in the tests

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
