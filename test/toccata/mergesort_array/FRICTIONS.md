# What was in the way
Notes from porting [mergesort_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_array.en.html). `blit`, `merge`, `merge_using` and the two sorters are **not proved**.

- **`changing a slice without 'requires is_disjoint(dst, src)', because they may overlap, isn't supported`** — `merge tmp a` writes `a` while reading `tmp`, so every such procedure carries `requires is_disjoint(tmp, a)` now, which Why3 does not need because `permut_sub` says it.
- **`merge: the return breaks 'ensures is_permutation(tmp, a, l, r)'` with `tmp = [0,0], a = [0,1], l = 0, m = 0, r = 1`** — the ranges `tmp[0..1)` and `a[0..1)` are both `[0]`, so the clause holds for the range and only fails for the whole arrays. The clause was replaced by the same statement in `count_equal` over the ranges.
- Why3's labels (`a at N`, `a at L`) have no counterpart, so the `permut_sub` claims between steps are gone. The file costs over 300 s and hits a per-check budget.
