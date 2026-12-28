# What was in the way
Notes from porting [mergesort_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/mergesort_array.en.html). `blit`, `merge`, `merge_using` and the two sorters are **not proved**.

- **`changing a slice without 'requires is_disjoint(dst, src)', because they may overlap, isn't supported`** — `merge tmp a` writes `a` while reading `tmp`, so every such procedure carries `requires is_disjoint(tmp, a)` now, which Why3 does not need because `permut_sub` says it.
- **`merge: the return breaks 'ensures is_permutation(tmp, a, l, r)'` with `tmp = [0,0], a = [0,1], l = 0, m = 0, r = 1`** — the ranges `tmp[0..1)` and `a[0..1)` are both `[0]`, so the clause holds for the range and only fails for the whole arrays. The clause was replaced by the same statement in `count_equal` over the ranges.
- Why3's labels (`a at N`, `a at L`) have no counterpart, so the `permut_sub` claims between steps are gone. The file costs over 300 s and hits a per-check budget.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/mergesort_array -all -no-cache -jobs:1 -budget:20000`

- `bottom_up_mergesort` — **not proved** — maybe 'invariant is_permutation(old(a), a)' isn't kept by an iteration
- `merge` — **not proved** — maybe the return breaks 'ensures forall v: Zahl :: count_equal(a, v, l, r) == count_equal(tmp, v, l, m) + count_equal(tmp, v, m, r)'
- `merge_using` — **not proved** — maybe the call of merge breaks its 'requires is_sorted(tmp, m, r)'
- `mergesort_rec` — **not proved** — maybe the call of merge_using breaks its 'requires is_sorted(a, l, m)'
- `natural_mergesort` — **not proved** — maybe 'invariant is_permutation(old(a), a)' isn't kept by an iteration; maybe an iteration makes nothing smaller
- `top_down_mergesort` — **not proved** — it relies on mergesort_rec, and that isn't proved
