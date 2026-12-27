package sterbenz

// If two floats are close enough then their difference has no rounding error.
// @Verif requires Real(y) / 2 <= x && x <= 2 * Real(y)
// @Verif ensures result == Real(x) - Real(y)
difference :: proc(x, y: f32) -> f32 { return x - y }
