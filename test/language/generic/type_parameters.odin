package generic

// A type as a parameter, and a T that is an integer: it is proved once, for all of them.

import "base:intrinsics"

// @Verif requires 0 <= n
// @Verif ensures len(result) == n
// @Verif ensures forall i in 0..<n :: result[i] == x
filled :: proc($T: typeid, x: T, n: int) -> []T {
	a := make([]T, n)
	for k in 0..<n do a[k] = x
	return a
}

// @Verif ensures len(result) == 3 && result[1] == 'a'
letters :: proc() -> []rune { return filled(rune, 'a', 3) }

// @Verif ensures result >= x && result >= y && (result == x || result == y)
larger :: proc($T: typeid, x, y: T) -> T where intrinsics.type_is_integer(T) { return max(x, y) }

// @Verif ensures result == max(int)
largest_int :: proc() -> int { return larger(int, 3, max(int)) }

// @Verif ensures result == min(T)
least :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return min(T) }

// @Verif ensures result == -128
least_i8 :: proc() -> i8 { return least(i8) }

// @Verif ensures forall i in 0..<len(a) :: result >= a[i]
greatest :: proc(a: []$T) -> T where intrinsics.type_is_integer(T) {
	best := min(T)
	for x in a do if x > best do best = x
	return best
}

// @Verif requires Zahl(x) + Zahl(y) <= max(T) && x >= 0 && y >= 0
// @Verif ensures result >= x && result >= y && Zahl(result) == Zahl(x) + Zahl(y)
sum :: proc(x, y: $T) -> T where intrinsics.type_is_integer(T), size_of(T) >= 1 { return x + y }

// @Verif requires y > 0 && x >= 0
// @Verif ensures result * y <= x
quotient :: proc(x, y: $T) -> T where intrinsics.type_is_integer(T) { return x / y }

// @Verif ensures result == (x < 0)
is_negative :: proc(x: $T) -> bool where intrinsics.type_is_integer(T) && size_of(T) <= 8 { return x < 0 }

// @Verif ensures !result
never :: proc(x: u16) -> bool { return is_negative(x) }

// @Verif requires 0 <= n && n <= 100
// @Verif ensures int(result) == n
small :: proc($T: typeid, n: int) -> T where intrinsics.type_is_integer(T) { return T(n) }

// @Verif requires len(a) >= 2
// @Verif ensures result == a[0]
first_of :: proc($A: typeid/[]$E, a: A) -> E { return a[0] }

// @Verif requires n >= 0
// @Verif ensures len(result) == n
repeated :: proc(n: int, $T: typeid) -> []T { return make([]T, n) }

// @Verif ensures result == 5
five :: proc() -> int { return len(repeated(5, f32)) }

// @Verif requires 0 < a && 0 < b
// @Verif ensures result > 0
divisor :: proc(a, b: $T) -> T where intrinsics.type_is_integer(T) {
	a, b := a, b
	// @Verif invariant a > 0 && b >= 0
	for b != 0 do a, b = b, a % b
	return a
}
