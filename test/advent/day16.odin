package advent

// Which aunt sent the gift? Everybody remembers only a few things about each of them, and -1 stands for the rest.

Aunt :: struct {
	children, cats, dogs, cars: int,
}

/* @Verif
fits :: pred(remembered, known: int) { remembered == -1 || remembered == known }
could_be :: pred(aunt, sender: Aunt) {
	fits(aunt.children, sender.children) && fits(aunt.cats, sender.cats) && fits(aunt.dogs, sender.dogs) && fits(aunt.cars, sender.cars)
}
*/

// @Verif ensures found == exists i in 0..<len(aunts) :: could_be(aunts[i], sender)
// @Verif ensures found ==> 0 <= index && index < len(aunts) && could_be(aunts[index], sender) && forall i in 0..<index :: !could_be(aunts[i], sender)
// @Verif ensures !found ==> index == -1
find_aunt :: proc(aunts: []Aunt, sender: Aunt) -> (index: int, found: bool) {
	fits :: proc(remembered, known: int) -> bool { return remembered == -1 || remembered == known }
	for aunt, i in aunts {
		if fits(aunt.children, sender.children) && fits(aunt.cats, sender.cats) && fits(aunt.dogs, sender.dogs) && fits(aunt.cars, sender.cars) do return i, true
	}
	return -1, false
}
