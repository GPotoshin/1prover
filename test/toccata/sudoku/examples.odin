package sudoku

import "core:fmt"
import "core:slice"
import "core:time"

// Run them with
//	odin run test/toccata/sudoku -o:speed

print_grid :: proc(g: []int) {
	for i in 0..<CELLS do fmt.print(g[i], "\n" if i % 9 == 8 else " ", sep = "")
}

run :: proc(name: string, grid, expected: []int) -> bool {
	s := make_classical()
	g := slice.clone(grid)
	defer delete(g)
	start := time.tick_now()
	found := check_then_solve(s, g)
	fmt.printf("\n%s: %s, %.3f s\n", name, "solved" if found else "no solution", time.duration_seconds(time.tick_since(start)))
	if found do print_grid(g)
	ok := found == (expected != nil) && slice.equal(g, expected if found else grid)
	if !ok do fmt.println("UNEXPECTED")
	return ok
}

main :: proc() {
	empty: [CELLS]int
	first := []int{
		1, 2, 3, 4, 5, 6, 7, 8, 9,
		4, 5, 6, 7, 8, 9, 1, 2, 3,
		7, 8, 9, 1, 2, 3, 4, 5, 6,
		2, 1, 4, 3, 6, 5, 8, 9, 7,
		3, 6, 5, 8, 9, 7, 2, 1, 4,
		8, 9, 7, 2, 1, 4, 3, 6, 5,
		5, 3, 1, 6, 4, 2, 9, 7, 8,
		6, 4, 2, 9, 7, 8, 5, 3, 1,
		9, 7, 8, 5, 3, 1, 6, 4, 2,
	}
	given := []int{
		2, 0, 9, 0, 0, 0, 0, 1, 0,
		0, 0, 0, 0, 6, 0, 0, 0, 0,
		0, 5, 3, 8, 0, 2, 7, 0, 0,
		3, 0, 0, 0, 0, 0, 0, 0, 0,
		0, 0, 0, 0, 7, 5, 0, 0, 3,
		0, 4, 1, 2, 0, 8, 9, 0, 0,
		0, 0, 4, 0, 9, 0, 0, 2, 0,
		8, 0, 0, 0, 0, 1, 0, 0, 5,
		0, 0, 0, 0, 0, 0, 0, 7, 6,
	}
	solution := []int{
		2, 6, 9, 3, 5, 7, 8, 1, 4,
		1, 8, 7, 9, 6, 4, 5, 3, 2,
		4, 5, 3, 8, 1, 2, 7, 6, 9,
		3, 7, 5, 6, 4, 9, 2, 8, 1,
		9, 2, 8, 1, 7, 5, 6, 4, 3,
		6, 4, 1, 2, 3, 8, 9, 5, 7,
		7, 1, 4, 5, 9, 6, 3, 2, 8,
		8, 3, 6, 7, 2, 1, 4, 9, 5,
		5, 9, 2, 4, 8, 3, 1, 7, 6,
	}
	ones: [CELLS]int
	for &cell in ones do cell = 1
	// the first row needs a 9 at its end, but there is one below it already
	stuck: [CELLS]int
	for i in 0..<8 do stuck[i] = i + 1
	stuck[17] = 9

	ok := run("empty", empty[:], first)
	ok &= run("the original's example", given, solution)
	ok &= run("only ones", ones[:], nil)
	ok &= run("no room for a 9", stuck[:], nil)
	fmt.println("\neverything as expected" if ok else "\nSOMETHING IS WRONG")
}
