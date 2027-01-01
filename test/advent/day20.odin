package advent

// Elf number e brings e presents to every e-th house.

MOST :: 3_000_000_000 // the square of it is still an int

/* @Verif
// from the first elves
presents :: func(house, elves: int) -> Zahl { 0 if elves <= 0 else presents(house, elves - 1) + (elves if house % elves == 0 else 0) }
not_too_many :: lemma(house, elves: int) { ensures elves in 0..=MOST ==> 0 <= presents(house, elves) && presents(house, elves) <= Zahl(elves) * MOST }
*/

// @Verif requires len(houses) <= MOST && forall h in 0..<len(houses) :: houses[h] == 0
// @Verif ensures forall h in 1..<len(houses) :: houses[h] == presents(h, len(houses) - 1)
bring_presents :: proc(houses: []int) {
	// @Verif use forall house, elves: int :: not_too_many(house, elves)
	for elf in 1..<len(houses) {
		for house := elf; house < len(houses); house += elf do houses[house] += elf
	}
}
