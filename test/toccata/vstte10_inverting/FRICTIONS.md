# What was in the way

Notes from porting [vstte10_inverting](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_inverting.en.html): inverting an injection, and the variant that builds the second array.

- odin-prover says `NOT PROVED in inverting: maybe the return breaks 'ensures injective(b, n)'` (and the same for `inverting2`), with `5046 runs of the code don't break it, so it may be right and only need another clause`.
- What it needs: `injective a n` and `range a n` together say `a` is a permutation of `0 ..< n`, so every position of `b` is written by some `i`. That is Why3's `MapInjection`; here it is a pigeonhole over `forall i in 0..<n :: 0 <= a[i] && a[i] < n`, and no clause turns the two into "a takes every value below n".
- The step as a lemma was tried and is itself unproved: `NOT PROVED in is_surjective: maybe what it says isn't always true` for `ensures forall i in 0..<n :: exists k in 0..<n :: a[k] == i`, `20000 runs of the code don't break it`. So it is left out rather than carried as an unproved assumption.
