package binary_sqrt

import "core:fmt"

// odin run test/toccata/binary_sqrt
main :: proc() {
	for r in 0..<3000 do for eps in 1..<6 {
		root := square_root(r, eps)
		assert(root * root <= r && r < (root + eps) * (root + eps))
	}
	fmt.println(square_root(2 << 32, 1), f64(square_root(2 << 32, 1)) / (1 << 16))
}
