package white_and_black_balls

/*
White and black balls, from the Toccata gallery (Why3), module WhiteAndBlackBalls.

https://toccata.gitlabpages.inria.fr/toccata/gallery/white_and_black_balls.en.html

A bag holds b black and w white balls. Take two out: if they have the same color, put a white ball back; if they have
different colors, put a black ball back. Each round the bag loses one ball, so after b + w - 1 rounds one ball is left.
Which color it has depends only on the parity of the number of black balls at the start: the number of black balls
changes by 0 or by -2 in a round, so its parity never changes. Why3 states this as `result <-> odd b0`.

Why3 picks the two balls with `any (x, y: int) ensures { 0 <= x && 0 <= y && x + y = 2 && x <= b && y <= w }`, an
arbitrary pair the verifier must be right about for every choice. Odin has no `any`, so the pair is chosen
deterministically here, by a rule that always satisfies the same three conditions: take two blacks if there are two,
else one black and one white if there is a black, else two whites.
*/

// An exact integer is odd. Why3 uses number.Parity.odd, whose meaning is this one.
/* @Verif
odd :: pred(x: Zahl) -> bool { x % 2 != 0 }
*/

/* @Verif
requires 0 <= b0 && 0 <= w0 && b0 + w0 >= 1
ensures result == odd(b0)
*/
last_is_black :: proc(b0, w0: int) -> bool {
	b := b0
	w := w0
	/* @Verif
	invariant b >= 0 && w >= 0 && b + w >= 1
	invariant b % 2 == b0 % 2
	invariant odd(b) == odd(b0)
	decreases b + w
	*/
	for b + w >= 2 {
		// The two balls taken out: x black, y white, of the same color or not.
		x, y: int
		if b >= 2 {
			x, y = 2, 0
		} else if b == 1 && w >= 1 {
			x, y = 1, 1
		} else {
			x, y = 0, 2
		}
		if x == 0 || y == 0 {
			// same color: a white ball goes back in
			b -= x
			w = w - y + 1
		} else {
			// different colors: a black ball goes back in
			b = b - x + 1
			w -= y
		}
	}
	return b > 0
}
