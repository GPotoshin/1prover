package mccarthy

import "core:fmt"

// odin run test/toccata/mccarthy
main :: proc() {
	fmt.println("f91(99) =", f91(99))
	assert(f91(99) == 91)
	assert(f91(101) == 91)
	assert(f91(102) == 92)
	assert(f91(0) == 91)
	assert(f91(-7) == 91)

	// The three implementations agree, which is the point of the example.
	for n in -50 ..= 120 {
		a, b, c := f91(n), f91_tco(n), f91_nonrec(n)
		assert(a == b, "f91_tco disagrees")
		assert(a == c, "f91_nonrec disagrees")
	}
	fmt.println("f91, f91_tco and f91_nonrec agree on -50..=120")
}
