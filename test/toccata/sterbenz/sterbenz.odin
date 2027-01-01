package sterbenz

// If two floats are close enough then their difference has no rounding error.
/* @Verif @Real
requires y / 2 <= x && x <= 2 * y
ensures result == x - y
*/
difference :: proc(x, y: f32) -> f32 { return x - y }
