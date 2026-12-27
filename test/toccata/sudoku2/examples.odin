package sudoku2

import "core:fmt"
import "core:strings"

// Runs the solver for real: odin run test/toccata/sudoku2
main :: proc() {
	read :: proc(text: string) -> (g: Grid) {
		for line, i in strings.split_lines(text) do for c, j in line do g[i * 9 + j] = 0 if c == '.' else int(c - '0')
		return
	}
	show :: proc(g: Grid) {
		for x, i in g do fmt.print(x, "\n" if i % 9 == 8 else " ", sep = "")
	}
	is_right :: proc(solution, given: Grid) -> bool { // without anything from the solver
		for c in 0..<CELLS {
			if solution[c] < 1 || solution[c] > 9 || given[c] != 0 && given[c] != solution[c] do return false
			for d in 0..<c do if solution[c] == solution[d] {
				if c / 9 == d / 9 || c % 9 == d % 9 || c / 27 == d / 27 && c % 9 / 3 == d % 9 / 3 do return false
			}
		}
		return true
	}

	given := read("53..7....\n6..195...\n.98....6.\n8...6...3\n4..8.3..1\n7...2...6\n.6....28.\n...419..5\n....8..79")
	solution, found := solve(given)
	assert(found && is_right(solution, given))
	show(solution)

	given[2] = 1 // the only solution has a 4 here
	_, found = solve(given)
	assert(!found)
	fmt.println("With a 1 instead of the 4 in the first row there is no solution.")

	empty: Grid
	solution, found = solve(empty)
	assert(found && is_right(solution, empty))
	fmt.println("An empty grid has one, it starts with", solution[:9])
}
