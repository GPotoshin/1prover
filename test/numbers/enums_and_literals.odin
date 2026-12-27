package numbers

Weight :: enum { Light = 1, Heavy = 3 }
Level :: enum { Low = 5, High }

// @Verif ensures result == 1 || result == 3
number_of_weight :: proc(w: Weight) -> int { return int(w) }

// @Verif ensures (l == .Low ==> result == 5) && (l == .High ==> result == 6)
number_of_level :: proc(l: Level) -> u8 { return u8(l) }

// @Verif requires n == 1 || n == 3
// @Verif ensures int(result) == n
weight_with_number :: proc(n: int) -> Weight { return Weight(n) }

// @Verif ensures result == l
level_and_back :: proc(l: Level) -> Level { return Level(u8(l)) }

// 1e3 is an int in Odin.
// @Verif ensures result == 142
seventh_of_thousand :: proc() -> int { x := 1e3; return x / 7 }

// Dividing by 8 changes nothing but the exponent.
// @Verif requires x == 1000 ensures result == 125
eighth_of_thousand :: proc(x: f64) -> f64 { return x / 8 }

// @Verif ensures result == 2 * x
doubled :: proc(x: f64) -> f64 { return x + x }
