# pigeonhole

[pigeonhole](https://toccata.gitlabpages.inria.fr/toccata/gallery/pigeonhole.en.html). N values in m < n places, so two of them are the same.

## What was in the way

- The walk itself is fine (`-only:pigeonhole` proves the array access and the loop invariant once the bounds are in a pred: `inside :: pred(f: []int, m: Zahl) -> bool { forall k in 0..<len(f) :: 0 <= f[k] && f[k] < m }`. With the same `forall` written directly in a `requires`, 1prover said `maybe an index of 'f' is out of bounds` and knew the fact only `up to i`).
- It would need either a lemma about the size of a set of values seen so far, or a way to tell 1prover that a branch is unreachable.
