package advent

import "core:crypto/hash"
import "core:fmt"

// Small examples for all of the days. What is proved only says something about these programs if they also run.
main :: proc() {
	mistakes := 0
	check :: proc(mistakes: ^int, day: int, got, expected: $T) {
		if got == expected do return
		mistakes^ += 1
		fmt.printfln("day %d: %v instead of %v", day, got, expected)
	}

	check(&mistakes, 1, last_floor("(()(("), 3)
	check(&mistakes, 1, first_in_cellar("()())("), 5)
	check(&mistakes, 2, paper({3, 1, 2}), 2 * (3 + 2 + 6) + 2)
	houses: [6]House
	check(&mistakes, 3, deliver("^>v<^", houses[:]), 4)
	check(&mistakes, 4, first_coin(proc(n: int) -> bool { return n * n % 1000 == 1 }, 1000), 1)
	check(&mistakes, 4, first_coin(proc(n: int) -> bool {
		digest: [16]u8
		hash.hash_string_to_buffer(.Insecure_MD5, fmt.tprintf("odin-prover%d", n), digest[:])
		return digest[0] == 0
	}, 100000) > 0, true)
	check(&mistakes, 5, is_nice("aeixx"), true)
	check(&mistakes, 5, is_nice("aeixxab"), false)
	check(&mistakes, 5, is_really_nice("abcab"), false)
	check(&mistakes, 5, is_really_nice("abxabcbc"), true)

	lights := make([]bool, SIDE * SIDE)
	follow(lights, {.On, 0, 0, 9, 9})
	follow(lights, {.Toggle, 5, 5, 14, 9})
	check(&mistakes, 6, count_lights(lights), 100 - 25 + 25)
	wires: [4]u16
	run_circuit({{.Signal, 0, 0, 12}, {.Left, 0, 2, 0}, {.Or, 0, 1, 0}, {.Not, 2, 0, 0}}, wires[:])
	check(&mistakes, 7, wires, [4]u16{12, 48, 60, 65475})
	check(&mistakes, 8, length_in_memory(`"a\\b\x41\""`), 5)
	check(&mistakes, 8, length_encoded(`"a\"`), 4 + 3 + 2)

	distances: [COUNT * COUNT]int
	for a in 0..<COUNT do for b in 0..<COUNT do distances[a * COUNT + b] = abs(a - b)
	check(&mistakes, 9, shortest_way(distances[:], 2, {0, 1, 3, 4}), 6) // 2 1 0 3 4, the other way is 2 3 4 1 0
	said: [8]int
	length := look_and_say({2, 2, 2, 7, 1, 1}, said[:])
	check(&mistakes, 10, fmt.tprint(said[:length]), "[3, 2, 1, 7, 2, 1]")
	check(&mistakes, 12, sum_of_numbers(`{"a":[10,-3,{"b":5}],"c":-7}`), 5)
	happiness: [GUESTS * GUESTS]int
	for a in 0..<GUESTS do for b in 0..<GUESTS do happiness[a * GUESTS + b] = 1 if (a - b + GUESTS) % GUESTS == 1 else 0
	check(&mistakes, 13, best_seating(happiness[:], 0, 0, {1, 2, 3, 4, 5}), GUESTS)
	check(&mistakes, 14, winning_way({{10, 3, 7}, {4, 9, 1}}, 13), 60)
	check(&mistakes, 15, best_cookie({{3, 0}, {0, 2}, {0, 0}}), 50 * 3 * 50 * 2)
	index, found := find_aunt({{1, 2, -1, 0}, {-1, 5, 3, -1}}, {4, 5, 3, 1})
	check(&mistakes, 16, index, 1)
	check(&mistakes, 16, found, true)
	ways_for: [8]int
	count_ways({1, 2, 3, 4}, ways_for[:])
	check(&mistakes, 17, ways_for[7], 2) // 3 4, 1 2 4

	grid, next := make([]bool, SIZE * SIZE), make([]bool, SIZE * SIZE)
	for x in 4..=6 do grid[5 * SIZE + x] = true
	live(grid, next)
	check(&mistakes, 18, [3]bool{next[4 * SIZE + 5], next[5 * SIZE + 4], next[6 * SIZE + 5]}, [3]bool{true, false, true})
	made: [6]u8
	replace(transmute([]u8)string("abcab"), transmute([]u8)string("ca"), transmute([]u8)string("xyz"), 2, made[:])
	check(&mistakes, 19, string(made[:]), "abxyzb")
	presents: [13]int
	bring_presents(presents[:])
	check(&mistakes, 20, presents[12], 1 + 2 + 3 + 4 + 6 + 12)
	check(&mistakes, 21, first_wins({10, 5, 1}, {12, 4, 2}), true)
	check(&mistakes, 21, first_wins({10, 5, 1}, {13, 5, 2}), false)
	check(&mistakes, 22, least_mana({50, 500, 4, 8, 0, 0, 0}, 5), 53)
	check(&mistakes, 22, least_mana({50, 500, 20, 8, 0, 0, 0}, 9), 5 * 53)
	check(&mistakes, 22, least_mana({17, 500, 16, 8, 0, 0, 0}, 9), 173 + 53) // the poison does the rest before the third spell
	check(&mistakes, 23, run({{.Increment, false, 0}, {.Triple, false, 0}, {.Jump_If_One, false, 2}, {.Half, true, 0}}, {1, 9, 0}, 100), Computer{6, 4, 4})
	check(&mistakes, 24, fewest({1, 2, 3, 4, 5, 7}, 6, 12), 2)
	check(&mistakes, 25, place(3, 2), 8)
	check(&mistakes, 25, code_number(2), 20151125 * 252533 % 33554393)
	fmt.println("all of them are right" if mistakes == 0 else fmt.tprintf("%d mistakes", mistakes))
}
