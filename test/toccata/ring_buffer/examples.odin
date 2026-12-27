package ring_buffer

import "core:fmt"

// odin run test/toccata/ring_buffer
main :: proc() {
	data: [3]string
	r: Ring
	push(data[:], &r, "a")
	push(data[:], &r, "b")
	assert(pop(data[:], &r) == "a")
	push(data[:], &r, "c")
	push(data[:], &r, "d")
	fmt.println(data, r)
	for x in ([]string{"b", "c", "d"}) do assert(pop(data[:], &r) == x)
	assert(r.count == 0)
	harness(1, 2, 3)
}
