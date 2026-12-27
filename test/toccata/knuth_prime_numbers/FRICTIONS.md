# What was in the way
Notes from porting [knuth_prime_numbers](https://toccata.gitlabpages.inria.fr/toccata/gallery/knuth_prime_numbers.en.html). `lemma_exists_prime` is proved; `bertrand_postulate`, `test`, `prime_numbers` are **not proved**.

- **`bertrand_postulate: maybe what it says isn't always true`** — it is Why3's `axiom`, so there is no proof of it to port, and odin-prover can only report that it is an assumption. `trusted` would mark it, but *"expected requires, ensures, decreases, use, assert or '}', got 'trusted'"*: `trusted` is a clause of a procedure, not of a lemma.
- **`test: maybe the call of test breaks its 'requires n < 2 * p[j - 1]'`** — the step to `n + 2` needs Why3's `assert { prime !n }` before it, which is a `lemma` here and not a call the prover chains.
- **`prime_numbers: maybe 'invariant no_prime_in(p[j - 1], n)' isn't kept by an iteration`** — it needs `first_primes p j` to unfold through `p[j] <- n`, which the whole `no_prime_in`/`prime` quantifier nest at every step does not do. This file also costs 200-900 s, so it can hit a per-check budget and make the run exit 1 with nothing but "not proved" in it.
