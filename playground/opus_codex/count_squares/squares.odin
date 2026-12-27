package squares

count_squares :: proc(cells: []bool, width, height: int) -> int {
	total := 0
	for side in 1..<min(width, height) {
		for y in 0..<height-side {
			for x in 0..<width-side {
				top_left := y * width + x
				top_right := top_left + side
				bottom_left := top_left + side * width
				bottom_right := bottom_left + side
				if cells[top_left] && cells[top_right] && cells[bottom_left] && cells[bottom_right] do total += 1
			}
		}
	}
	return total
}
