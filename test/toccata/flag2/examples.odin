package flag2

import "core:fmt"
import "core:slice"

// odin run test/toccata/flag2
main :: proc() {
	a := []Color{.Red, .White, .Blue, .White, .Red, .Blue}
	dutch_flag(a)
	fmt.println(a)
	assert(slice.equal(a, []Color{.Blue, .Blue, .White, .White, .Red, .Red}))
}
