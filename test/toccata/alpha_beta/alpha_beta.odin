package alpha_beta

/*
Alpha-beta pruning after D. E. Knuth and R. W. Moore, "An analysis of alpha-beta pruning", 1975, and the proof in Why3 by
Jean-Christophe Filliâtre: https://toccata.gitlabpages.inria.fr/toccata/gallery/alpha_beta.en.html
*/

INF :: max(int)

Position :: struct {
	id: int,
}

// A position that nobody looks behind, or all that the one whose turn it is can do
Game :: union {
	Position,
	^Move,
}

Move :: struct {
	game: Game, // for the other one
	next: ^Move,
}

// What a position is worth for the one whose turn it is. That can be anything from -INF to INF. Without the max it could be
// min(int), and then the other one would get -min(int), which is min(int) again.
// @Verif ensures result >= -INF
worth :: proc(p: Position) -> int { return max(p.id, -INF) }

// The best result of a game, if both see everything
// @Verif ensures result >= -INF
evaluate :: proc(g: Game) -> int {
	switch g in g {
	case Position: return worth(g)
	case ^Move: return best_of(g)
	}
	return -INF
}

// @Verif ensures result >= -INF
best_of :: proc(m: ^Move) -> int {
	return -INF if m == nil else max(-evaluate(m.game), best_of(m.next))
}

// The same without looking at everything. The result is only exact between alpha and beta.
/* @Verif
requires -INF <= alpha && alpha < beta
ensures result >= -INF && clamp(result, alpha, beta) == clamp(evaluate(g), alpha, beta)
*/
search :: proc(g: Game, alpha, beta: int) -> int {
	switch g in g {
	case Position: return worth(g)
	case ^Move:
		best := alpha
		for m := g; m != nil; m = m.next {
			best = max(best, -search(m.game, -beta, -best))
			if best >= beta do break
		}
		return best
	}
	return -INF
}

// @Verif ensures result == evaluate(g)
search_all :: proc(g: Game) -> int { return search(g, -INF, INF) }
