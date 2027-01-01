package types

// Types that aren't in most programs

// A text for C, or nil
// @Verif ensures result == (x == nil)
c_nil :: proc(x: cstring) -> bool { return x == nil }

// @Verif ensures result == x
c_same :: proc(x: cstring) -> cstring { return x }

// @Verif ensures result == len(x) && result == len(string(x))
c_length :: proc(x: cstring) -> int { return len(x) }

// @Verif ensures result == "abc" && len(result) == 3 && result != nil
c_literal :: proc() -> cstring { return "abc" }

// @Verif ensures result == string(x)
c_text :: proc(x: cstring) -> string { return string(x) }

// @Verif ensures result == (x != nil && string(x) == "ab")
c_compare :: proc(x: cstring) -> bool { return x == "ab" }

Named :: struct { name: cstring, n: int }

// @Verif ensures result.name == name && result.n == len(name)
c_field :: proc(name: cstring) -> Named { return {name = name, n = len(name)} }

// For a literal Odin only asks for the length.
// @Verif ensures result == (x == "") && (x == nil ==> x == "")
c_empty :: proc(x: cstring) -> bool { return len(x) == 0 }

// @Verif ensures result == (x == y)
c_two :: proc(x, y: cstring) -> bool { return x == y }

// Small floats
// @Verif ensures result == x + y
half :: proc(x, y: f16) -> f16 { return x + y }

// Every f16 is an f32.
// @Verif ensures #Real(result == x)
half_wide :: proc(x: f16) -> f32 { return f32(x) }

// @Verif ensures result == 2048
largest_step :: proc() -> f16 { x: f16 = 2048; return x + 1 }

// @Verif ensures result == max(f16) && result == 65504
most :: proc() -> f16 { return max(f16) }

// @Verif ensures #Real(result == x)
small_ints :: proc(x: u8) -> f16 { return f16(x) }

// @Verif requires 0 <= x && x <= 1 && 0 <= y && y <= 1
// @Verif ensures #Real(abs(result - (x + y)) <= 0.001)
close :: proc(x, y: f16) -> f16 { return x + y }

// @Verif ensures result == 0x3c00
one :: proc() -> u16 { return transmute(u16)f16(1) }

// A matrix of ints
Small :: matrix[2, 3]int

// @Verif ensures result == m[1, 2]
element :: proc(m: Small) -> int { return m[1, 2] }

// The columns are behind each other, and the literal has the rows.
// @Verif ensures result == 24
of_literal :: proc() -> int {
	m := Small{1, 2, 3, 4, 5, 6}
	return m[0, 1] * 10 + m[1, 0]
}

// @Verif ensures forall i in 0..<2, j in 0..<3 :: result[i, j] == (x if i == row && j == column else m[i, j])
// @Verif requires 0 <= row && row < 2 && 0 <= column && column < 3
with :: proc(m: Small, row, column: int, x: int) -> Small {
	m := m
	m[row, column] = x
	return m
}

// @Verif ensures result[0] == m[0, 0] * v[0] + m[0, 1] * v[1] + m[0, 2] * v[2]
apply :: proc(m: Small, v: [3]int) -> [2]int { return m * v }

Square :: matrix[2, 2]u32
IDENTITY :: Square{1, 0, 0, 1}

// @Verif ensures result == m
times_one :: proc(m: Square) -> Square { return m * IDENTITY }

// A row on the left side, a column on the right one
// @Verif ensures result == v * m
turned :: proc(m: Square, v: [2]u32) -> [2]u32 { return Square{m[0, 0], m[1, 0], m[0, 1], m[1, 1]} * v }

// @Verif ensures result == a[0, 1] + b[0, 1]
plus :: proc(a, b: Square) -> u32 { c := a + b; return c[0, 1] }

// Complex numbers
// @Verif ensures real(result) == real(a) + real(b) && imag(result) == imag(a) + imag(b)
complex_sum :: proc(a, b: complex64) -> complex64 { return a + b }

// @Verif ensures result == complex(-3, 4)
squared :: proc() -> complex128 { z: complex128 = 1 + 2i; return z * z }

// @Verif ensures result == z
twice_conjugated :: proc(z: complex64) -> complex64 { return conj(conj(z)) }

// @Verif ensures real(result) == real(z) * x && imag(result) == imag(z) * x
scaled :: proc(z: complex128, x: f64) -> complex128 { return complex(real(z) * x, imag(z) * x) }

// Text and bits: the bytes of a literal are bits too then.
// @Verif requires s == "AB"
// @Verif ensures result == x ~ 65
mixed_with_text :: proc(s: string, x: u8) -> u8 { return x ~ s[0] }

// @Verif ensures result == (s == "AB")
is_ab :: proc(s: string) -> bool { return len(s) == 2 && s[0] & 0x7f == 65 && s[0] & 0x80 == 0 && s[1] ~ 66 == 0 }
