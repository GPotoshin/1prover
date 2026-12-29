# Recheck on 29 December 2026

The current audit proves 19 of 25 declarations. `assoc_mul` was sensitive to the search budget when stated as one Boolean equality. The same preconditions and two implications, one in each direction, proved in three focused runs and in the full package. The remaining six searches are inconclusive. See the [audit](../../STATUS.md) for individual results.

# What was in the way

Notes from porting [kleene_algebra](https://toccata.gitlabpages.inria.fr/toccata/gallery/kleene_algebra.en.html): the algebra, then the relation instance it ends with as boolean matrices. 23 of 25 are proved, including `add`, `mul`, `power`, `sum_pow`, `star` and the equations of SemiRing and Dioid.
- **`star_unfold_left`: `NOT PROVED ... maybe what it says isn't always true`** on the check `ensures le(xs, st, n)`. `x * !x` reaches `x^(n+1)` while the closure stops at `x^n`, and taking the last back needs the pigeonhole `star` is built on: a walk of n+1 edges passes a vertex twice, so its cycle can be left out. That is an induction on a length hidden inside an `exists`. `star_unfold_right` misses the same argument for `!x * x`.
- **A relation could not be a struct**: *"'Rel', because it has the field 'entries' of a type that can't be in a struct (like a slice), isn't supported"*, so it is a flat `[]bool` with `n` beside it, and that then needs `small(n)` or *"maybe the length of a new slice is negative"*.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/kleene_algebra -all -no-cache -jobs:1 -budget:20000`

- `assoc_mul` — **not proved** — maybe what it says isn't always true
- `mul` — **not proved** — proof search reached the 20000 ms work budget; an index of 's1' is out of bounds; an index of 's2' is out of bounds
- `power` — **not proved** — it relies on mul, and that isn't proved
- `star` — **not proved** — it relies on mul, and that isn't proved
- `star_unfold_left` — **not proved** — maybe what it says isn't always true
- `star_unfold_right` — **not proved** — maybe what it says isn't always true
- `sum_pow` — **not proved** — it relies on power, and that isn't proved
