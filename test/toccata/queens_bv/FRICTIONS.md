# What was in the way

Notes from porting [queens_bv](https://toccata.gitlabpages.inria.fr/toccata/gallery/queens_bv.en.html): N-queens with bit vectors. The code and the clauses are here; the proof is not.

- `NOT PROVED in t`: the invariant `f >= 0` is not kept by an iteration. The loop iterates over set bits of `e` and accumulates `f += t(...)`; the proof cannot show the recursive call returns a non-negative value because `t`'s own postcondition `ensures result >= 0` is not yet proved.
- `NOT PROVED in queens`: the return breaks `ensures result <= 1 << 24`. This upper bound on the number of N-queens solutions is a combinatorial fact that Why3 proves separately; no clause here states it.
- The bit-vector predicates (`free_columns`, `left_attacked`, `right_attacked`) are stated but the connection between the masks `a`, `b`, `c` and the array `at` is not proved — that connection is what Why3 carries in ghost fields with an invariant.
- What it would need: the mask-to-array invariant proved as a separate lemma, and the combinatorial upper bound on solutions stated as an axiom or proved outside odin-prover.
