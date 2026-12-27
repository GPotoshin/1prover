# What was in the way

Notes from porting [the amortized queue](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_aqueue.en.html). It was a test: did the last changes make it easier to port the
next program? **They didn't, at first: none of the 5 procedures was proved.** Now all are, with 4 `requires`, 5 `ensures` and 2 invariants of the type, and nothing that only helps
the proof. Why3 has 3, 5 and 1.

It takes 0.46 s, or 0.05 s once odin-prover knows how. The old queue in `amortization` had needed four lemmas and a loop invariant by hand. Without them it's proved now as well.

## Solved in odin-prover

1. **Invariants of generic types were ignored.** `Queue(int)` had none of what was written above `Queue($T)`.
2. **No guess for a loop that builds a list.** What the loop has built so far and what is left of the input together make the result. That is tried now for every recursive pred with a second parameter.
3. **Lemmas were only invented for lemmas.** A procedure whose proof gets stuck asks for them too. 5 are found here, like `length(turned(a, b)) == length(joined(a, b))`.
4. **Proving the inventions took 14 s.** Most of it was Z3 looking for the right order of steps. Lemmas that are equations are proved by rewriting now, in some milliseconds, see `rewriting.odin`.
5. **A found lemma that needs others was lost** when the proof ran again after a change, and with it the proof.

## My own mistake

`front_count + back_count` can overflow. Why3 calculates with exact numbers there and doesn't need to know. That is the fourth `requires`.
