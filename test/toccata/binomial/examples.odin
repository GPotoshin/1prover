package binomial

import "core:fmt"

// odin run test/toccata/binomial
main :: proc() {
	for n in 0..=30 do for k in 0..=n {
		ways := choose(n, k)
		assert(ways == choose_from_the_bottom(n, k) && ways == choose_with_row(n, k) && ways == choose(n, n - k))
	}
	fmt.println(choose(49, 6), choose(60, 30))
}
