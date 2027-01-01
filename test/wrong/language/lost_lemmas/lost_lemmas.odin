package lost_lemmas

// 'steps_wrong' is only wrong from n = 177 on, so it takes a while until that is found. Until then other proofs can already use it, and
// every one of them has to fall with it.

/* @Verif
steps :: func(n: Zahl) -> Zahl { n <= 0 ? 0 : n == 177 ? -1000000 : steps(n - 1) + 1 }
steps_wrong :: lemma(n: Zahl) { ensures steps(n) >= 0 }
*/

/* @Verif trusted requires n >= 0 ensures result == steps(n) */
step :: proc(n: int) -> int { return n < 177 ? n : -1000000 + n - 177 }

// With the invariant written out it can only be proved with the wrong lemma
/* @Verif requires n >= 0 && n < 1000 ensures result >= 0 */
written_wrong :: proc(n: int) -> int {
	total := 0
	/* @Verif invariant total >= 0 */
	for i in 0..<n do total = min(total, step(i))
	return total
}

/* @Verif requires n >= 0 && n < 1000 ensures result >= 0 */
last_wrong :: proc(n: int) -> int {
	last := 0
	for i in 0..<n do last = step(i)
	return last
}

/* @Verif requires n >= 0 && n < 1000 ensures len(a) == 0 || result >= 0 */
first_wrong :: proc(a: []int, n: int) -> int {
	last := step(n)
	i := 0
	for i < n { last = step(i); i += 1 }
	return last
}

// total >= 0 is a guess, and only right with the wrong lemma
/* @Verif requires n >= 0 && n < 1000 ensures result >= 0 */
sum_wrong :: proc(n: int) -> int {
	total := 0
	for i in 0..<n do total += step(i)
	return total
}
