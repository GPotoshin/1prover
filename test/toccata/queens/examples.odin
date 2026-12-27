package queens

import "core:fmt"

// odin run test/toccata/queens
main :: proc() {
	known := []int{1, 1, 0, 0, 2, 10, 4, 40, 92, 352}
	for ways, n in known {
		at := make([]int, n)
		fmt.println(n, queens(at))
		assert(queens(at) == ways)
	}
}
