package alpha_beta

import "core:fmt"

// The Why3 example alpha_beta, after Knuth and Moore's analysis and Jean-Christophe Filliâtre's proof: the value of a
// game is the same whether everything is looked at or only what falls between alpha and beta.
// odin run test/toccata/alpha_beta

// A leaf. A node is a list of the games the other one gets to play after each move.
leaf :: proc(id: int) -> Game { return Position{id} }

choices :: proc(games: []Game) -> Game {
	m: ^Move
	for i := len(games) - 1; i >= 0; i -= 1 do m = new_clone(Move{games[i], m})
	return m
}

main :: proc() {
	// The leaves are worth 3, 5 and 7 for whoever has the move there.
	low := choices([]Game{leaf(3), leaf(5)}) // the other one takes the 5, so this is worth -3 here
	high := choices([]Game{leaf(7)}) // and this one -7
	root := choices([]Game{low, high}) // -(-3) is 3 and -(-7) is 7, so the best move here is worth 7

	assert(evaluate(leaf(4)) == 4) // a leaf is worth what it says
	assert(evaluate(low) == -3)
	assert(evaluate(high) == -7)
	assert(evaluate(root) == 7)
	assert(search_all(root) == evaluate(root)) // search_all is search with the whole window

	// A window that contains 7 gives it back exactly.
	assert(search(root, 0, 100) == 7)
	// A window that stops below it gives the bound: the clauses only promise clamp(result, alpha, beta).
	assert(search(root, -100, 0) == 0)
	fmt.println("alpha_beta:", evaluate(root), search_all(root), search(root, 0, 100), "and", search(root, -100, 0), "between -100 and 0")
}
