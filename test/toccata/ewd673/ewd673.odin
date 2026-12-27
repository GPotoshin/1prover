package ewd673

import "core:math/rand"

/*
Dijkstra's EWD 673, "On weak and strong termination": y gets any number at all whenever x gets smaller. So nobody can say how many
rounds the loop has, only that it ends. After the proof in Why3: https://toccata.gitlabpages.inria.fr/toccata/gallery/ewd673.en.html
*/

// @Verif
s :: proc(x, y: int) {
	x, y := x, y
	for x > 0 || y > 0 {
		if x > 0 {
			x -= 1
			y = rand.int_max(max(int))
		}
		if y > 0 do y -= 1
	}
}
