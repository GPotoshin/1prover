package limits

MOST :: 10
ABOVE :: MOST + 1

// @Verif is_small :: pred(x: int) -> bool { 0 <= x && x < MOST }

// @Verif requires x < max(int)
// @Verif ensures result == x + 1
next :: proc(x: int) -> int { return x + 1 }
