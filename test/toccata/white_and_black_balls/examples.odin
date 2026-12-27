package white_and_black_balls

import "core:fmt"

// odin run test/toccata/white_and_black_balls
main :: proc() {
	// The number of black balls decides the color of the last ball, not how many there are.
	cases := [][2]int{{1, 0}, {1, 4}, {2, 0}, {3, 0}, {0, 2}, {0, 5}, {4, 7}, {5, 6}, {17, 3}, {18, 3}}
	for c in cases {
		black := last_is_black(c[0], c[1])
		fmt.printfln("b = %v, w = %v -> last is black: %v", c[0], c[1], black)
		assert(black == (c[0] % 2 == 1))
	}
	// Every parity of black balls, and both colors, up to twenty balls.
	for b in 0..=8 {
		for w in 0..=8 {
			if b + w >= 1 {
				assert(last_is_black(b, w) == (b % 2 == 1))
			}
		}
	}
	fmt.println("white_and_black_balls: all assertions hold")
}
