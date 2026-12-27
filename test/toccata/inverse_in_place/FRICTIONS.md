# What was in the way

Notes from porting [inverse_in_place](https://toccata.gitlabpages.inria.fr/toccata/gallery/inverse_in_place.en.html), algorithm I of Knuth 1.3.3, page 176. The code, the marking with -x-1 and both loops are the original's; the proof is not.

- odin-prover says `NOT PROVED in inverse_in_place: maybe 'invariant i <= m' doesn't hold before the loop` and the same for `k <= m` and `old(a)[-j - 1] == k`, each with `6049 runs of the code don't break it`; the outer invariant `forall i in 0..<len(a) :: old(a)[a[i]] == i` is reported as `never: ... isn't kept by an iteration`.
- What it needs: Why3 keeps six conjuncts in `loopinvariant`, and the ones about `olda` are about the array at *procedure* entry. Inside the inner `for`, `old(a)` in odin-prover is the array at that loop's entry, where `a[m]` is already `-1`, so the clause says something weaker than the original's.
- There is also Why3's `numof a.elts 0 n` variant, kept as `decreases numof(a, 0, n)`: it counts the non-negative entries, which the walk down an orbit lowers, and that count is over a slice that changes in the loop.
- Nothing here is a syntax problem: the `~ x` of the original is written `-x - 1` everywhere, because odin-prover has no `~` on an int.
