package amortization

/*
The proof of https://toccata.gitlabpages.inria.fr/toccata/gallery/amortization.en.html by Jean-Christophe Filliâtre,
after chapter 5 of Okasaki's "Purely Functional Data Structures": a queue where one operation can be slow, but where all
of them together are fast, because the earlier ones have saved the credits that pay for it.

Here a queue is nothing but its size and its credits, like in the original. queue.odin has a real one.
*/

/* @Verif
ghost clock: Zahl // the steps so far
*/

/* @Verif
invariant 0 <= credits && credits <= size
*/
Queue :: struct {
	size, credits: int,
}

/* @Verif
ensures q.size == 0 && q.credits == 0
*/
empty :: proc() -> (q: Queue) { return Queue{} }

/* @Verif
requires q.size < max(int)
ensures r.size == q.size + 1 && r.credits == q.credits + 1
ensures clock == old(clock) + 1
*/
push :: proc(x: int, q: Queue) -> (r: Queue) {
	// @Verif ghost clock += 1
	return Queue{q.size + 1, q.credits + 1}
}

// Every credit that is used up pays for a step. The original has r.credits - q.credits, but then the clock goes back, and even n steps
// for these 2*n operations could be proved below. As in queue.odin it takes up to 3*n steps.
/* @Verif
requires q.size > 0
ensures r.size == q.size - 1 && r.credits <= q.credits
ensures clock == old(clock) + 1 + q.credits - r.credits
*/
pop :: proc(q: Queue) -> (x: int, r: Queue) {
	r = Queue{q.size - 1, min(q.credits, q.size - 1)}
	// @Verif ghost clock += 1 + q.credits - r.credits
	return 0, r
}

/* @Verif
requires n >= 0
ensures clock <= old(clock) + Zahl(3) * n
*/
client :: proc(n: int) {
	q := empty()
	for k in 0..<n do q = push(42, q)
	for k in 0..<n do _, q = pop(q)
}
