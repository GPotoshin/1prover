# What was in the way

Notes from porting `verifythis_2017_odd_even_transposition_sort`. The lemma `odd_even_sorted` is **proved** (the two
halves do give a sorted array); the sort itself is **not proved**.

- **The invariants about `!all_sorted -> sorted a` and about `odd_sorted(a, i)` are not kept**, odin-prover says `the invariant that is_permutation(old(a), a) isn't kept by an iteration` and reports 3 more checks. Why3 proves the same three invariants with the same code.
- **What it would need:** the termination measure of the original (`inversions a`, decreasing in every pass) as a variant, since the invariant `!all_sorted -> sorted a` is only true when the loop ends for that reason. odin-prover has no `variant` and no `inversions`, so it cannot see that the passes stop.
- `odd_even_sorted` needs nothing extra; its own check is `the invariant that is_sorted(a, 0, n)` after the two foralls, which Z3 discharges from the definitions.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2017_odd_even_transposition_sort -all -no-cache -jobs:1 -budget:20000`

- `odd_even_transposition_sort` — **not proved** — maybe 'invariant odd_sorted(a, i)' isn't kept by an iteration; maybe 'invariant !all_sorted || odd_sorted(a, len(a))' doesn't hold before the loop; maybe 'invariant even_sorted(a, i)' isn't kept by an iteration
