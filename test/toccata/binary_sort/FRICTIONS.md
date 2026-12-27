# What was in the way

Notes from porting [binary_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/binary_sort.en.html). It's proved in 0.3 s with two clauses: that the result is sorted, and a
permutation of what was there. The original needs a lemma, 2 asserts and the invariants of both loops, here odin-prover finds all of that.

- **`copy(a[i + 1:k + 1], a[i:k])`** wasn't supported. Now it is, also for parts that overlap, and odin-prover knows that an element that moves to another place this way gives a permutation.
- **`-mutate` found two wrong proofs, and both were errors in odin-prover.** It "proved" the sort with `for k in 2..<len(a)`. The fact about a part of a slice that a procedure has
  changed had lost its premise, so one strategy could prove everything with it. And in proofs with products `a != b` could become `a + 2 <= b`. Both are corrected, and now there is
  a test for that: with `ensures 1 == 2` added, no theorem in `test/` may still be proved.
