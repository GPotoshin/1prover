# What was in the way

Notes from porting [pigeonhole](https://toccata.gitlabpages.inria.fr/toccata/gallery/pigeonhole.en.html): n values in m < n places, so two of them are the same. @RESULT@

- The walk itself is fine (`-only:pigeonhole` proves the array access and the loop invariant once the bounds are in a pred: `inside :: pred(f: []int, m: Zahl) -> bool { forall k in 0..<len(f) :: 0 <= f[k] && f[k] < m }`. With the same `forall` written directly in a `requires`, odin-prover said `maybe an index of 'f' is out of bounds` and knew the fact only `up to i`).
- What is missing is the end: `pigeonhole.odin:37: NOT PROVED in pigeonhole: maybe the return breaks 'ensures 0 <= i1'` and `... 'ensures i1 < i2'`. Why3 ends in `absurd`, from a ghost set of size n inside a set of size m; Odin needs a value to return, so the two `return -1, -1` fallbacks need exactly that counting argument to be shown unreachable.
- It would need either a lemma about the size of a set of values seen so far, or a way to tell odin-prover that a branch is unreachable.
