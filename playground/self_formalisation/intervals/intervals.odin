package self_intervals

import "base:intrinsics"

Interval :: struct {
	low, high: i128,
}

ANYTHING :: Interval{min(i128), max(i128)}

/* @Verif
ensures result == (b.low <= a.low && a.high <= b.high)
*/
is_inside :: proc(a, b: Interval) -> bool { return b.low <= a.low && a.high <= b.high }

/* @Verif
ensures is_inside(a, result) && is_inside(b, result)
*/
union_of :: proc(a, b: Interval) -> Interval { return {min(a.low, b.low), max(a.high, b.high)} }

/* @Verif
requires x > min(i128) && x < max(i128) && y > min(i128) && y < max(i128)
ensures result == x + y || result == max(i128) || result == min(i128)
*/
plus :: proc(x, y: i128) -> i128 {
	if x == min(i128) || y == min(i128) do return min(i128)
	if x == max(i128) || y == max(i128) do return max(i128)
	sum, too_big := intrinsics.overflow_add(x, y)
	return sum if !too_big else max(i128) if x > 0 else min(i128)
}

minus :: proc(x, y: i128) -> i128 {
	return plus(x, max(i128) if y == min(i128) else min(i128) if y == max(i128) else -y)
}

// Soundness check using int (i64) so we can separate i128 support from interval proof capability!
Interval64 :: struct {
	low, high: int,
}

/* @Verif
ensures result == (b.low <= a.low && a.high <= b.high)
*/
is_inside64 :: proc(a, b: Interval64) -> bool { return b.low <= a.low && a.high <= b.high }

/* @Verif
ensures is_inside64(a, result) && is_inside64(b, result)
ensures result.low <= a.low && result.low <= b.low
ensures result.high >= a.high && result.high >= b.high
*/
union_of64 :: proc(a, b: Interval64) -> Interval64 { return {min(a.low, b.low), max(a.high, b.high)} }

/* @Verif
ensures result == x + y || result == max(int) || result == min(int) || (Zahl(x) + Zahl(y) > Zahl(max(int)) && result == max(int)) || (Zahl(x) + Zahl(y) < Zahl(min(int)) && result == min(int))
*/
plus64 :: proc(x, y: int) -> int {
	if x == min(int) || y == min(int) do return min(int)
	if x == max(int) || y == max(int) do return max(int)
	if y > 0 && x > max(int) - y do return max(int)
	if y < 0 && x < min(int) - y do return min(int)
	return x + y
}

/* @Verif
requires x.low <= x.high && y.low <= y.high
requires a >= x.low && a <= x.high && b >= y.low && b <= y.high
ensures (plus64(x.low, y.low) <= a + b || plus64(x.low, y.low) == min(int))
ensures (a + b <= plus64(x.high, y.high) || plus64(x.high, y.high) == max(int))
*/
interval_add_sound :: proc(x, y: Interval64, a, b: int) {
	// Also guards real overflow check on a + b in the postcondition!
}
