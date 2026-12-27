package main

import "core:testing"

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
