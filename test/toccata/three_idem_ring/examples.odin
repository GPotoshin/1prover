package three_idem_ring

import "core:fmt"

// odin run test/toccata/three_idem_ring
main :: proc() {
	// mul_by: x added to itself n times
	assert(mul_by(5, 3) == 15)
	assert(mul_by(7, 0) == 0)
	assert(mul_by(1, 100) == 100)
	fmt.println("mul_by(5, 3) =", mul_by(5, 3))

	// In Z the three-idempotent elements are -1, 0, 1, and they commute
	assert(product_is_commutative(3, 7) == product_is_commutative(7, 3))
	assert(product_is_commutative(-1, 1) == -1)
	fmt.println("product_is_commutative(3, 7) =", product_is_commutative(3, 7))
}
