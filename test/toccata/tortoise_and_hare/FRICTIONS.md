# What was in the way

Notes from porting [tortoise_and_hare](https://toccata.gitlabpages.inria.fr/toccata/gallery/tortoise_and_hare.en.html): Floyd's cycle detection. The code and the clauses are here; the proof is not.

- `x_loop` is **proved** (the loop that computes `x n` by iteration).
- `NOT PROVED in first_meeting_index`: the invariant `n <= len(next) + 1` is not kept by an iteration. The bound on `n` depends on the pigeonhole principle (within `len(next)` steps the tortoise and hare must meet), which is not stated as a clause.
- `NOT PROVED in tortoise_and_hare`: an index of `next` is out of bounds. The second loop walks `xi = next[xi]` and `xni = next[xni]`; the proof cannot show these stay within `0..<len(next)` because `is_onto(next)` is a `requires` of the procedure but is not propagated into the loop invariant.
- What it would need: the pigeonhole bound on the first meeting (why `n <= len(next)`), and the `is_onto` invariant carried through both loops.
