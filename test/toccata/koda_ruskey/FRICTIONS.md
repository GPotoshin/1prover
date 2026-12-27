# What was in the way
Notes from porting [koda_ruskey](https://toccata.gitlabpages.inria.fr/toccata/gallery/koda_ruskey.en.html). `koda_ruskey`, `copy_from_forest` and `product` are **not proved** (1 clause is `trusted`, for `core:math/rand`).

- **`of the pred 'valid_coloring' this isn't proved: 'valid_coloring(f.right, c)', but the rest is`** — the recursive unfolding of a `pred` over a `^Forest` stops at the second subtree; Why3 gets that step from `let rec lemma sub_valid_coloring_white`.
- **`3 more checks of copy_from_forest aren't proved`** and **`2 more checks of product aren't proved`** — both are about `seq coloring` (`[][]Color`), and building a slice of slices is where the clauses stop being about one slice.
- The ghost state of the original has no counterpart: `val ghost visited: ref visited` and `val ghost map_of_array` are left out with a comment, so "each colouring exactly once" is stated over the forest and not over the sequence of what was produced.
