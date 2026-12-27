# What was in the way

Notes from porting [fenwick](https://toccata.gitlabpages.inria.fr/toccata/gallery/fenwick.en.html): the sums of ranges in a list whose numbers can change. @RESULT@

- **The original has a ghost field for the number of leaves.** It is `(len + 1) / 2`, so here the tree is only a slice.
- **Two overflows that odin-prover found in my port:** `2 * to` in a lemma, and the sums inside of `query`. So the clauses calculate with `Zahl`, and there is a limit for the numbers.
