package generic

// What is true for some integers and not for all of them

import "base:intrinsics"

// @Verif ensures Zahl(result) == Zahl(x) + Zahl(y)
sum_wrong :: proc(x, y: $T) -> T where intrinsics.type_is_integer(T) { return x + y }

// @Verif ensures result < 0
least_wrong :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return min(T) }

// @Verif ensures int(result) >= 255
greatest_wrong :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return max(T) }

// @Verif ensures Zahl(result) == 200
hundreds_wrong :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return T(100) + T(100) }

// @Verif ensures Zahl(result) == 300
product_wrong :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return T(60) * T(5) }

// @Verif requires x >= 0
// @Verif ensures result <= 0
opposite_wrong :: proc(x: $T) -> T where intrinsics.type_is_integer(T) { return -x }

// @Verif requires y != 0
quotient_wrong :: proc(x, y: $T) -> T where intrinsics.type_is_integer(T) { return x / y }

// @Verif ensures int(result) == n
converted_wrong :: proc($T: typeid, n: int) -> T where intrinsics.type_is_integer(T) { return T(n) }

// @Verif ensures Zahl(result) == Zahl(x)
narrow_wrong :: proc(x: $T) -> i64 where intrinsics.type_is_integer(T) { return i64(x) }

// @Verif ensures Zahl(x) * Zahl(y) == Zahl(a) * Zahl(b) ==> x * y == T(a * b)
both_wrong :: proc(x, y: $T, a, b: $S) where intrinsics.type_is_integer(T), intrinsics.type_is_integer(S) {}

// @Verif ensures max(S) == max(T)
same_wrong :: proc(x: $T, y: $S) where intrinsics.type_is_integer(T), intrinsics.type_is_integer(S) {}

least :: proc($T: typeid) -> T where intrinsics.type_is_integer(T) { return min(T) }

// @Verif ensures result == -128
least_u8_wrong :: proc() -> int { return int(least(u8)) }

// It has no clauses, and no one knows more about one type than about another.
lowest :: proc($T: typeid) -> int where intrinsics.type_is_integer(T) { return int(min(T)) }

// @Verif ensures lowest(u8) == lowest(i64)
two_types_wrong :: proc() {}

// @Verif ensures result == 1
lowest_i64_wrong :: proc() -> int { return lowest(i64) }
