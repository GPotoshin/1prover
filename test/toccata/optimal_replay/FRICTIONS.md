# What was in the way

Notes from porting [optimal_replay](https://toccata.gitlabpages.inria.fr/toccata/gallery/optimal_replay.en.html): the distance from 0 to every point, when each one can be reached from a range of the ones before it. @RESULT@

- The distances are an inductive predicate in Why3 (`inductive path int int`), here the recursive preds `reaches` and `distance`. What the whole proof rests on is an induction: `optimal_replay.odin:43: NOT PROVED in distance_all: maybe 'invariant forall k in 1..<i :: g[g[k]] < f[k] && f[k] <= g[k] && g[k] < k && 0 < d[k] && d[k] == d[g[k]] + 1' isn't kept by an iteration`, with `3 more checks of distance_all aren't proved`.
- The one that carries the meaning is the last: `the return breaks 'ensures forall k in 0..<n :: distance(f, d[k], k)'`. Every point below i is optimal and the walk back through `g` gives a path one longer than the best of f(i)..i-1; that step is what odin-prover cannot do without a lemma about `reaches`.
- `optimal_replay.odin:75: NOT PROVED in replay: maybe the return breaks 'ensures distance(f, result, n - 1)'` follows from it, and `:43` also says `it is proved if this doesn't overflow: 'count + d[i - 1]' ...`, although `requires` already says `n <= max(int) / 4`.
- Why3 has `n` as an abstract constant and `f` as an abstract function; here they are `n: int` and `f: []int`, which is why the clauses also carry `len(f) == n` and `is_disjoint`. It takes 520 s of work, so this is the slowest folder of the batch.
