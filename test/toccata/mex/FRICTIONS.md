# What was in the way

Notes from porting [mex](https://toccata.gitlabpages.inria.fr/toccata/gallery/mex.en.html): the smallest non-negative number that is not in the array. @RESULT@

- `mex` is only missing the pigeonhole step: `mex.odin:51: NOT PROVED in mex: maybe the return breaks 'ensures !mem(result, a)'`. Why3 ends the walk with `pigeonhole (n+1) n ...`; odin-prover has no lemma to apply there, and the counting argument (n + 1 values in n places) is what the clause needs.
- `mex_in_place` needs the same, one step further on: `mex.odin:87: NOT PROVED in mex_in_place: maybe the return breaks 'ensures forall x in 0..<result :: mem(x, old(a))'`. From `is_permutation(old(a), a)` and `forall j in 0..<i :: a[j] == j` it has to see that a fixed point of a permutation of the array is the whole array, which is an induction over the positions.
- Both are slow (57 s and 165 s) because the invariants quantify over all values, and `idx` is an array here where Why3 keeps it in a ghost function.
