package complex_numbers

// Once this was proved: a #Real forgot to make complex numbers exact.
// @Verif ensures #Real result == a + b
sum_wrong :: proc(a, b: complex64) -> complex64 { return a + b }

// @Verif ensures #Real result == a * b
product_wrong :: proc(a, b: complex128) -> complex128 { return a * b }

// @Verif requires #Real b != 0
// @Verif ensures #Real result * b == a
quotient_wrong :: proc(a, b: complex64) -> complex64 { return a / b }

// @Verif ensures result == 1 + 1i
which_sign_wrong :: proc() -> complex128 { z: complex128 = 4; return z / (2 + 2i) }

// @Verif ensures #Real result * result == real(z) * real(z) + imag(z) * imag(z)
size_wrong :: proc(z: complex64) -> f32 { return abs(z) }

// @Verif ensures true
by_zero_wrong :: proc(z: complex64) -> complex64 { return z / (z - z) }

// @Verif ensures #Real result == z
narrower_wrong :: proc(z: complex128) -> complex64 { return complex64(z) }

/* @Verif
only_root_wrong  :: lemma(z: Complex) { ensures z * z == -1 ==> z == 1i }
sizes_wrong      :: lemma(z, w: Complex) { ensures abs(z + w) == abs(z) + abs(w) }
back_again_wrong :: lemma(z, w: Complex) { ensures (z / w) * w == z }
ordered_wrong    :: lemma(z: Complex) { ensures real(z) <= real(z * z) }
mixed_wrong      :: lemma(z: complex64, w: Complex) { ensures z == w || z != w }
half_wrong       :: lemma(z: Complex) { ensures z * (1/2) == z / 2 }
closed_wrong     :: lemma() { ensures Complex(2i) * 2i == 4 }
*/

main :: proc() {
	assert(sum_wrong(1e10, 1) == 1e10)
	assert(which_sign_wrong() != 1 + 1i)
}
