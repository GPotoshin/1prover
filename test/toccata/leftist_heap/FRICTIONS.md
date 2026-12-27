# What was in the way

Notes from porting [leftist_heap](https://toccata.gitlabpages.inria.fr/toccata/gallery/leftist_heap.en.html). `is_empty`, `rank`, `make_n` are proved; `merge`, `insert`, `find_min`, `delete_min` are **not proved**.

- **`merge`: `the call of make_n breaks its 'requires leftist_heap(l)'`** — Why3 has `let rec lemma root_is_miminum` for exactly this, so the leftist property of the recursive result has to be carried; the invariant that would do it is `leftist_heap` of the two subtrees after `make_n` re-orders them, which is the case analysis odin-prover does not find.
- **`find_min` needs the same lemma**: `is_minimum(result, h)` follows from `is_heap` only by induction over the tree, and `forall e :: mem(e, h) ==> x <= e` is the step it stops at.
