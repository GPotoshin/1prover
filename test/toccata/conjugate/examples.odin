package conjugate

import "core:fmt"
import "core:slice"

// odin run test/toccata/conjugate
main :: proc() {
	b := conjugate([]int{5, 3, 3, 1, 0}) // 5 + 3 + 3 + 1, by columns
	fmt.println(b)
	assert(slice.equal(b[:5], []int{4, 3, 3, 1, 1}))
}
