package complex_numbers

/*
complex64 and the others are two floats: what is calculated with them is rounded as in Odin, and a clause means the same.
Complex is exact and exists only in clauses, as Real does. In a #Real every complex number is exact.
*/

// @Verif ensures result == a * b + 2i
with_literal :: proc(a, b: complex64) -> complex64 { return a * b + 2i }

// @Verif ensures result == 5 + 5i
product :: proc() -> complex128 { z: complex128 = 1 + 2i; return z * (3 - 1i) }

// A division and the size are calculated as in base:runtime.
// @Verif ensures result == 1 - 1i
quotient :: proc() -> complex128 { z: complex128 = 4; return z / (2 + 2i) }

// @Verif ensures result == 5
size :: proc() -> f64 { z: complex128 = 3 + 4i; return abs(z) }

// @Verif requires #Real b != 0
// @Verif ensures result == a / b
quotient_of :: proc(a, b: complex64) -> complex64 { return a / b }

// @Verif ensures #Real result == z
wider :: proc(z: complex64) -> complex128 { return complex128(z) }

// Half as long, and in the same direction. To divide by 2 doesn't round if the number isn't very small.
// @Verif requires #Real z == 6 - 8i
// @Verif ensures #Real result == z / 2 && abs(result) == abs(z) / 2
half :: proc(z: complex64) -> complex64 { return complex(real(z) / 2, imag(z) / 2) }

/* @Verif
turned :: func(z: Complex) -> Complex { z * 1i }
power :: func(z: Complex, n: Nat) -> Complex { 1 if n == 0 else z * power(z, n - 1) }

commutes     :: lemma(z, w: Complex) { ensures z * w == w * z }
distributes  :: lemma(z, w, v: Complex) { ensures z * (w + v) == z * w + z * v }
back_again   :: lemma(z, w: Complex) { requires w != 0 ensures (z / w) * w == z }
size_squared :: lemma(z: Complex) { ensures z * conj(z) == abs(z) * abs(z) }
turned_twice :: lemma(z: Complex) { ensures turned(turned(z)) == -z && abs(turned(z)) == abs(z) }
roots_of_one :: lemma(z: Complex) { ensures z * z == -1 ==> z == 1i || z == -1i }
of_one_part  :: lemma(x: Real) { ensures complex(x, 0) == x && Complex(x) * 2i == complex(0, 2 * x) }
conjugated   :: lemma(z: Complex, n: Nat) { ensures power(conj(z), n) == conj(power(z, n)) decreases n }
of_floats    :: lemma(z: complex64) { ensures #Real real(z + conj(z)) == 2 * real(z) }

Edge :: struct { from, to: Complex }
length :: func(e: Edge) -> Real { abs(e.to - e.from) }
as_long_as_back :: lemma(e: Edge) { ensures length(e) == length(Edge{e.to, e.from}) }
*/

main :: proc() {
	assert(with_literal(1, 1) == 1 + 2i)
	assert(product() == 5 + 5i)
	assert(quotient() == 1 - 1i)
	assert(size() == 5)
	assert(quotient_of(1, 2i) == -0.5i)
	assert(wider(0.5i) == 0.5i)
	assert(half(6 - 8i) == 3 - 4i)
}
