package arm

import "core:slice"

// odin run test/toccata/arm
// The runtime checks of the insertion sort with its two loop counters, of ldr, str and cmp, and of the two paths of the
// assembly-level proof, as in the Why3 main.

main :: proc() {
	// The sort: already sorted, reverse sorted, and a mixed example, all with the sentinel 0.
	for a in ([][]int{
		{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10},
		{0, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1},
		{0, 5, 3, 8, 1, 9, 2, 7, 4, 10, 6},
	}) {
		b := slice.clone(a)
		loop1, loop2 := insertion_sort(b)
		assert(loop1 == 9 && loop2 <= 45)
		assert(slice.is_sorted(b))
		sorted := slice.clone(a)
		slice.sort(sorted)
		assert(slice.equal(b, sorted)) // the same elements as before
	}
	// Edge cases for the counters: sorted needs no swap, reverse sorted needs the most, 45.
	b := []int{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
	loop1, loop2 := insertion_sort(b)
	assert(loop1 == 9 && loop2 == 0)
	b = []int{0, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1}
	loop1, loop2 = insertion_sort(b)
	assert(loop1 == 9 && loop2 == 45)

	// The machine: ldr, str and cmp on a memory of their own.
	mem := make(map[int]int)
	mem[40] = 7
	r3 := ldr(&mem, 40)
	assert(r3 == 7)
	str(&mem, 41, r3)
	assert(mem[41] == 7 && mem[40] == 7) // only 41 changed
	le := cmp(r3, 10)
	assert(le == true) // 7 <= 10
	le = cmp(r3, 5)
	assert(le == false) // 7 > 5
	r3 = ldr(&mem, 99) // what is not in the map is 0, as in Odin
	assert(r3 == 0)

	// The two paths of the assembly-level proof. The data segment is at a, the stack frame at
	// fp, and they do not overlap.
	a, fp := 1000, 2000
	mem2 := make(map[int]int)
	mem2[a] = 0
	for k in 1..=10 do mem2[a + k] = 3 * k
	l4, l7: int
	r3, l4, l7 = path_init_l2(&mem2, fp, a)
	assert(l4 == 0 && l7 == 0 && r3 == 2)
	assert(mem2[fp - 16] == 2) // i = 2 on the stack
	assert(mem2[a] == 0 && mem2[a + 5] == 15) // the data segment is unchanged
	// The loop ran to its end: i = 11 and l4 = 9, so the exit path is the one that is taken.
	mem2[fp - 16] = 11
	l4 = 9
	r3, le = path_l2_exit(&mem2, fp, l4, a)
	assert(l4 == 9 && r3 == 11 && le == false)
}
