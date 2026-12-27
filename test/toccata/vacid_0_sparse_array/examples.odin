package vacid_0_sparse_array

import "core:fmt"

// odin run test/toccata/vacid_0_sparse_array
main :: proc() {
	a := create(10, -1)
	assert(get(a, 5) == -1)
	assert(get(a, 9) == -1)

	set(&a, 5, 42)
	set(&a, 0, 7)
	assert(get(a, 5) == 42)
	assert(get(a, 0) == 7)
	assert(get(a, 7) == -1)
	assert(a.card == 2)

	// Writing a cell twice keeps one place for it
	set(&a, 5, 43)
	assert(get(a, 5) == 43)
	assert(a.card == 2)

	fmt.println("vacid_0_sparse_array:", get(a, 0), get(a, 5), get(a, 7), a.card)
}
