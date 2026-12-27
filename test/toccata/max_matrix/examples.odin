package max_matrix

import "core:fmt"

// odin run test/toccata/max_matrix
main :: proc() {
	// the set operations the theory Bitset asks for
	c := below(3)
	defer delete(c)
	assert(len(c) == 3 && member_of(c, 0) && member_of(c, 1) && member_of(c, 2))
	r := remove(c, 1)
	defer delete(r)
	assert(!member_of(r, 1) && member_of(r, 0) && member_of(r, 2))
	assert(cardinality(c) == 3 && cardinality(r) == 2)
	assert(element_of([]int{1, 3, 2, 4}, 2, 2, 1, 1) == 4)

	// 2x2: both ways round are worth 5
	m := []int{1, 3, 2, 4}
	best, sol := maxmat(m, 2, 2)
	fmt.println("2x2 best:", best, "column:", sol)
	assert(best == 5 && len(sol) == 2 && sol[0] != sol[1])

	// 3x3 identity plus noise: the diagonal is the best pick
	i3 := []int{9, 1, 1, 1, 9, 1, 1, 1, 9}
	best3, sol3 := maxmat(i3, 3, 3)
	fmt.println("3x3 best:", best3, "column:", sol3)
	assert(best3 == 27)
	assert(sol3[0] == 0 && sol3[1] == 1 && sol3[2] == 2)

	// a matrix where the greedy first row would lose
	g := []int{5, 4, 1, 1, 9, 2, 1, 1, 9}
	bestg, solg := maxmat(g, 3, 3)
	fmt.println("3x3 tricky best:", bestg, "column:", solg)
	assert(bestg == 5 + 9 + 9)
	assert(len(solg) == 3 && solg[0] != solg[1] && solg[1] != solg[2] && solg[0] != solg[2])

	// and one where the first column is the expensive one everywhere
	h := []int{1, 100, 1, 100, 1, 1, 1, 1, 100}
	besth, _ := maxmat(h, 3, 3)
	fmt.println("3x3 best:", besth)
	assert(besth == 100 + 100 + 100)
}
