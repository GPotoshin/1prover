package foveoos11_challenge1

import "core:fmt"

// odin run test/toccata/foveoos11_challenge1
main :: proc() {
	a := [?]int{3, 17, 4, 9, 17, 2}
	i := index_of_max(a[:])
	fmt.println(a, "->", i)
	assert(i == 1 || i == 4)
	assert(a[i] == 17)

	one := [?]int{42}
	assert(index_of_max(one[:]) == 0)

	down := [?]int{9, 5, 1, 0}
	assert(index_of_max(down[:]) == 0)
	up := [?]int{0, 1, 5, 9}
	assert(index_of_max(up[:]) == 3)
}
