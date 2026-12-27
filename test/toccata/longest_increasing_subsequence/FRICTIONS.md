# What was in the way

Notes from porting [longest_increasing_subsequence](https://toccata.gitlabpages.inria.fr/toccata/gallery/longest_increasing_subsequence.en.html). Both procedures are proved, but only because the content of the Why3 specification could not be written down.

- **The witness is unreachable.** Why3 states `ensures liss s w` with `s` the ghost subsequence; that needs `exists s :: iss(s, w) && len(s) == n` and odin-prover answers **`NOT VERIFIED in liss_from: parameter 1 of 'iss' has to be 's: []int', but 's' is '[]int'`** — a pred applied to a slice bound by an existential is refused, and the two types in the message are the same one. Written `exists s: []int ::` instead it says **`'int' isn't a type that can be used here`** and **`'s' needs the types of its parameters`**. So the clauses that remain are the length bounds, not the longest-increasing-subsequence statement.
