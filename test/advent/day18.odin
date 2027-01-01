package advent

// The game of life on a grid. What is outside is always off.

SIZE :: 100

/* @Verif
lit :: func(grid: []bool, x, y: int) -> int { 1 if 0 <= x && x < SIZE && 0 <= y && y < SIZE && grid[y * SIZE + x] else 0 }
neighbours :: func(grid: []bool, x, y: int) -> int {
	lit(grid, x - 1, y - 1) + lit(grid, x, y - 1) + lit(grid, x + 1, y - 1) + lit(grid, x - 1, y) +
	lit(grid, x + 1, y) + lit(grid, x - 1, y + 1) + lit(grid, x, y + 1) + lit(grid, x + 1, y + 1)
}
will_live :: pred(is_on: bool, count: int) { count == 3 || is_on && count == 2 }
*/

// @Verif requires len(grid) == SIZE * SIZE
// @Verif ensures result == neighbours(grid, x, y)
count_neighbours :: proc(grid: []bool, x, y: int) -> int {
	count := 0
	for dy in -1..=1 do for dx in -1..=1 {
		if dx == 0 && dy == 0 do continue
		column, row := x + dx, y + dy
		if 0 <= column && column < SIZE && 0 <= row && row < SIZE && grid[row * SIZE + column] do count += 1
	}
	return count
}

// @Verif requires is_disjoint(grid, after) && len(grid) == SIZE * SIZE && len(after) == SIZE * SIZE
// @Verif ensures forall x in 0..<SIZE, y in 0..<SIZE :: after[y * SIZE + x] == will_live(grid[y * SIZE + x], neighbours(grid, x, y))
live :: proc(grid, after: []bool) {
	for y in 0..<SIZE do for x in 0..<SIZE {
		count := count_neighbours(grid, x, y)
		after[y * SIZE + x] = count == 3 || grid[y * SIZE + x] && count == 2
	}
}
