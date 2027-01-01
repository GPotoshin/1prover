package main

import "core:testing"
import "z3"

@(test)
test_product_inspection_preserves_integer_mode :: proc(t: ^testing.T) {
	// Each theorem normally owns a fresh process and its own Z3 context.
	old_verifier, old_context := verifier, z3_context
	old_int, old_bool, old_real := int_sort, bool_sort, real_sort
	old_true, old_false := true_formula, false_formula
	old_encodings := encodings
	verifier = &Verifier{}
	start_z3()
	defer {
		z3.del_context(z3_context)
		encodings = old_encodings
		verifier, z3_context = old_verifier, old_context
		int_sort, bool_sort, real_sort = old_int, old_bool, old_real
		true_formula, false_formula = old_true, old_false
	}
	context.allocator = context.temp_allocator
	x := apply(function("x", nil, int_sort))
	p: Products
	append(&p.bounds, Bound{polynomial = x})
	testing.expect(t, len(sizes_from_above(&p)) == 0)
	testing.expect(t, !is_needless_choice(or(equal(x, int_const(1)), equal(x, int_const(2))), nil))
	testing.expect(t, !verifier.has_reals && verifier.real_functions[.Abs][0] == nil)

	size := apply(real_function(.Abs), real_zero())
	p.bounds[0].polynomial = size
	testing.expect(t, sizes_from_above(&p)[size])

	// The same source type has a different representation in the next attempt.
	byte_type := Type{kind = .Sized, length = 8}
	testing.expect(t, sort_of(&byte_type) == int_sort)
	encodings.limits[&byte_type] = function("byte!", {int_sort}, int_sort)
	byte_slice := Type{kind = .Slice, element = &byte_type}
	encodings.slices[&byte_slice] = {}
	z3.del_context(z3_context)
	verifier = &Verifier{has_bits = true}
	start_z3()
	testing.expect(t, len(encodings.sorts) == 0 && len(encodings.limits) == 0 && len(encodings.slices) == 0)
	testing.expect(t, sort_of(&byte_type) == z3.mk_bv_sort(z3_context, 8))
}

@(test)
test_numeric_limits :: proc(t: ^testing.T) {
	testing.expect(t, limits_of(&Type{kind = .Bool}) == Interval{0, 1})
	testing.expect(t, limits_of(&Type{kind = .Sized, length = 0}) == ANYTHING)
	testing.expect(t, limits_of(&Type{kind = .Sized, length = 129}) == ANYTHING)
	for width in 1..=128 {
		lo := i128(-1) << uint(width-1)
		hi := max(i128) >> uint(128-width)
		testing.expect(t, limits_of(&Type{kind = .Sized, length = width, is_signed = true}) == Interval{lo, hi})
		upper := max(i128) >> uint(max(127-width, 0))
		testing.expect(t, limits_of(&Type{kind = .Sized, length = width}) == Interval{0, upper})
	}
}

@(test)
test_interval_products :: proc(t: ^testing.T) {
	testing.expect(t, product_of(ANYTHING, {0, 0}) == Interval{0, 0})
	testing.expect(t, product_of({0, 0}, ANYTHING) == Interval{0, 0})
	testing.expect(t, product_of(ANYTHING, {0, 1}) == ANYTHING)
	testing.expect(t, product_of({1, max(i128)-1}, {1, 2}) == ANYTHING)
	testing.expect(t, product_of({min(i128)+1, 0}, {-2, -1}) == ANYTHING)
	// Compare the corner algorithm with enumeration over the entire box.
	for a in i128(-4)..=4 do for b in a..=4 {
		for c in i128(-4)..=4 do for d in c..=4 {
			lo, hi := max(i128), min(i128)
			for x in a..=b do for y in c..=d {
				lo, hi = min(lo, x*y), max(hi, x*y)
			}
			testing.expect(t, product_of({a, b}, {c, d}) == Interval{lo, hi})
		}
	}
}

@(test)
test_interval_endpoint_roles :: proc(t: ^testing.T) {
	lo, hi := min(i128), max(i128)
	// The sentinel convention is directional. The two opposite rays
	// can sum to any integer, and shifting their finite end stays exact.
	left, right := Interval{lo, lo}, Interval{hi, hi}
	testing.expect(t, interval_sum(left, right) == ANYTHING)
	testing.expect(t, interval_sum(left, {1, 1}) == Interval{lo, lo+1})
	testing.expect(t, interval_sum(right, {-1, -1}) == Interval{hi-1, hi})
	testing.expect(t, interval_difference(left, left) == ANYTHING)
	testing.expect(t, interval_difference(right, right) == ANYTHING)
	testing.expect(t, interval_difference({0, 0}, right) == Interval{lo, -hi})
	testing.expect(t, interval_difference({-1, 0}, {lo+1, lo+1}) == Interval{hi-1, hi})
	testing.expect(t, interval_sum({lo+1, -10}, {-2, 1}) == Interval{lo, -9})
	testing.expect(t, interval_difference({1, hi-1}, {-2, -1}) == Interval{2, hi})
	for a in i128(-4)..=4 do for b in a..=4 {
		for c in i128(-4)..=4 do for d in c..=4 {
			testing.expect(t, interval_sum({a, b}, {c, d}) == Interval{a+c, b+d})
			testing.expect(t, interval_difference({a, b}, {c, d}) == Interval{a-d, b-c})
		}
	}
}

@(test)
test_partial_record_metadata :: proc(t: ^testing.T) {
	testing.expect(t, !is_map_type(nil) && !is_list(nil))
	for kind in ([]Kind{.Pointer, .Record}) {
		incomplete := Type{kind = kind}
		testing.expect(t, !is_map_type(&incomplete) && !is_list(&incomplete))
	}
}

@(test)
test_nonnegative_division :: proc(t: ^testing.T) {
	naturals := Interval{0, max(i128)}
	testing.expect(t, nonnegative_quotient(naturals, {2, 2}) == naturals)
	testing.expect(t, nonnegative_remainder(naturals, naturals) == naturals)
	testing.expect(t, nonnegative_quotient({9, 21}, {2, 3}) == Interval{3, 10})
	testing.expect(t, nonnegative_remainder({3, 7}, {8, max(i128)}) == Interval{3, 7})
	for a in i128(0)..=6 do for b in a..=6 {
		for c in i128(0)..=6 do for d in max(c, 1)..=6 {
			q := nonnegative_quotient({a, b}, {c, d})
			r := nonnegative_remainder({a, b}, {c, d})
			for x in a..=b do for y in max(c, 1)..=d {
				testing.expect(t, q.low <= x / y && x / y <= q.high)
				testing.expect(t, r.low <= x % y && x % y <= r.high)
			}
		}
	}
}
