package advent

// Presents for the houses of an endless grid, one at the start and one after each move: ^ v < >

House :: struct { x, y: int }

/* @Verif
house_after :: func(moves: string, n: int) -> House {
	House{0, 0} if n <= 0 else step(house_after(moves, n - 1), moves[n - 1])
}
*/

// @Verif ensures result.x == from.x + (1 if move == '>' else 0) - (1 if move == '<' else 0)
// @Verif ensures result.y == from.y + (1 if move == '^' else 0) - (1 if move == 'v' else 0)
step :: proc(from: House, move: u8) -> House {
	switch move {
	case '^': return {from.x, from.y + 1}
	case 'v': return {from.x, from.y - 1}
	case '<': return {from.x - 1, from.y}
	case '>': return {from.x + 1, from.y}
	}
	return from
}

/* @Verif
// how many of the first n houses weren't there before
different :: func(houses: []House, n: int) -> int {
	0 if n <= 0 else different(houses, n - 1) + (0 if exists k in 0..<n - 1 :: houses[k] == houses[n - 1] else 1)
}
*/

// @Verif requires n <= len(houses)
// @Verif ensures result == exists k in 0..<n :: houses[k] == house
was_visited :: proc(houses: []House, n: int, house: House) -> bool {
	for k in 0..<n do if houses[k] == house do return true
	return false
}

// @Verif requires len(houses) == len(moves) + 1
// @Verif ensures forall n in 0..=len(moves) :: houses[n] == house_after(moves, n)
// @Verif ensures result == different(houses, len(houses))
deliver :: proc(moves: string, houses: []House) -> int {
	house: House
	houses[0] = house
	count := 1
	for i in 0..<len(moves) {
		house = step(house, moves[i])
		if !was_visited(houses, i + 1, house) do count += 1
		houses[i + 1] = house
	}
	return count
}
