# What was in the way

Notes from porting [kmp](https://toccata.gitlabpages.inria.fr/toccata/gallery/kmp.en.html). Four of the six lemmas are proved; `initnext` and `kmp` are **not proved**.

- **`invariant forall k in 1..=i :: is_next(p, k, next[k])` isn't kept by an iteration** — it needs Why3's `next_is_maximal` applied inside the proof. That lemma costs 279 s here and is not proved even then, so it is left out.
- **`use next_iteration` is refused**: *"only an axiom, or a lemma from above, can be used here, like in 'use forall x: int :: name(x)'"*. The instantiated form is refused with *"parameter 1 of 'next_iteration' has to be 'p: []u8', but 'p' is '[]u8'"* — both sides of that message print the same type, which looks like a bug in `use` over slices.

## Counterexample to the initial invariant

For `p = [0, 0]`, `initnext` reaches the loop with `i = 1` and `j = 0`.
The invariant forbids a match of length one at offset one. Both bytes
are zero, so that match exists. This failure occurs before any iteration.
