package types

// @Verif ensures result
c_nil_and_empty_wrong :: proc() -> bool { x, y: cstring; y = ""; return x == y }

// @Verif ensures len(x) == len(y) ==> x == y
c_lengths_wrong :: proc(x, y: cstring) {}

// @Verif ensures result == 3
c_zero_wrong :: proc() -> int { x: cstring = "a\x00b"; return len(x) }

// @Verif ensures x != nil
c_nil_wrong :: proc(x: cstring) {}

// @Verif ensures result == "ab"
c_text_wrong :: proc(x: cstring) -> string { return string(x) }

// @Verif ensures #Real(result == x)
ints_wrong :: proc(x: i16) -> f16 { return f16(x) }

// @Verif ensures #Real(result == x)
narrow_wrong :: proc(x: f32) -> f16 { return f16(x) }

// @Verif ensures result > x
next_wrong :: proc(x: f16) -> f16 { return x + 1 }

// @Verif ensures fp_is_finite(result)
too_large_wrong :: proc() -> f16 { x: f16 = 65504; return x + x }

// @Verif requires 0 <= x && x <= 1 && 0 <= y && y <= 1
// @Verif ensures #Real(abs(result - (x + y)) <= 0.0001)
close_wrong :: proc(x, y: f16) -> f16 { return x + y }

// @Verif ensures #Real(result == 0.1)
tenth_wrong :: proc() -> f16 { return 0.1 }

Small :: matrix[2, 3]int

// @Verif ensures result == 2
order_wrong :: proc() -> int { m := Small{1, 2, 3, 4, 5, 6}; return m[1, 0] }

// @Verif ensures result == m[1, 0]
turned_wrong :: proc(m: matrix[2, 2]int) -> int { return m[0, 1] }

// The bounds
// @Verif ensures true
outside_wrong :: proc(m: Small, i: int) -> int { return m[i, 0] }

// @Verif requires 0 <= i && i < 3
// @Verif ensures true
outside_row_wrong :: proc(m: Small, i: int) -> int { return m[i, 2] }

// @Verif ensures result == b * a
product_wrong :: proc(a, b: matrix[2, 2]i8) -> matrix[2, 2]i8 { return a * b }

// @Verif ensures result == a[0, 0] * b[0, 0] + a[0, 1] * b[1, 0]
float_product_wrong :: proc(a, b: matrix[2, 2]f32) -> f32 { c := a * b; return c[0, 0] }

// @Verif ensures result == z
conjugated_wrong :: proc(z: complex64) -> complex64 { return conj(z) }

// @Verif ensures real(result) == real(a) * real(b)
complex_product_wrong :: proc(a, b: complex64) -> complex64 { return a * b }

// @Verif ensures real(result) == 1
literal_wrong :: proc() -> complex128 { return 2i }

// Also for the byte 65 + 128
// @Verif ensures result == (s == "AB")
is_ab_wrong :: proc(s: string) -> bool { return len(s) == 2 && s[0] & 0x7f == 65 && s[1] ~ 66 == 0 }

// @Verif requires s == "AB"
// @Verif ensures result == x ~ 66
mixed_with_text_wrong :: proc(s: string, x: u8) -> u8 { return x ~ s[0] }
