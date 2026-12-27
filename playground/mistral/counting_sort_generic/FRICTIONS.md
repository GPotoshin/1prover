# What was in the way

Restoration of the generic recursive-count port of [counting_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/counting_sort.en.html),
mirror source: https://github.com/kit-ty-kate/why3/blob/master/examples/counting_sort.mlw. All elements are known to be in 0..<k, so the
algorithm counts how often each value occurs and then writes each value as often as it was counted.

**What this version is.** The generic recursive-count formulation: recursive `count` (the original's numeq) and `numlt` preds, one combined
count invariant per write loop, and the `is_count_equal`/`eqlt`/`numlt_bound`/`numlt_all`/`numlt_none` lemmas. Both procedures keep the full
contract — `ensures is_sorted(...) && is_permutation(...)`. The out-of-place `counting_sort` carries the acceptance-required
`requires ... is_disjoint(a, b)` but no loop invariants; `in_place_counting_sort` carries the full invariant set. This is NOT the reduced
concrete-harness variant and NOT the bridge (`count_equal_zero`) / `use`-directive / assert experiments.

**What was ported.** Both procedures. The WhyML constant `k` is a parameter `k: int` (as in the `all_distinct` port). `main()` runs the
original's harness (k = 2, [0,1,0] -> [0,0,1]), 11 edge cases, and a cross-check of both variants against `slice.sort` on 30 deterministic
slices.

**Odin result.** `odin check playground/mistral/counting_sort_generic -thread-count:2` passes. (Runtime `odin run` printed `ok` for this same
source when it lived in the staging folder; not re-run here per the restoration-only instruction.)

**Clauses and LOC.** `counting_sort.odin` is 173 lines. Handwritten clauses: 3 preds (`k_values`, `count`, `numlt`), 5 lemmas
(`is_count_equal`, `eqlt`, `numlt_bound`, `numlt_all`, `numlt_none`), and loop invariants on `in_place_counting_sort` (1 counting-loop, 4
outer, 4 inner). The combined count invariant makes the "no written element equals the current v" fact fall out of the outer invariant at
inner entry, so no separate zero lemma is needed.

**odin-prover result (best measured, via `-only:in_place_counting_sort -no-cache -jobs:2`, on the identical source in the staging folder).**
Every check proved except one: index bounds at `a[j] = v`, all loop invariants (base and inductive), the final `assert(j == len(a))`, and
`ensures is_sorted(a)` all proved. The single remaining failure is `ensures is_permutation(old(a), a)` at the return. Timings were 91-106 s
wall under heavy contention from concurrently running full-suite jobs (load 2.4-8.6 on 8 cores), exceeding try.sh's 60 s/run limit, so full
`try.sh` reported STOPPED. Re-measure on an idle machine.

**Precise blocker.**
1. *is_permutation instantiation:* the built-in `is_permutation` fact wants `count_equal` equalities at each element; the invariant states
   them with the range-restricted recursive `count` (`forall f in 0..<k`), and chaining range-restricted `count` -> `is_count_equal` ->
   built-in fact is too hard for Z3. `heap_sort` proves the same contract with an UNRESTRICTED `forall e: int :: count_equal(...)` invariant,
   but an unrestricted `count_equal` invariant is unprovable here for values outside [0,k) because odin-prover has no built-in link from "no
   element equals e" to "count_equal == 0".
2. *Speed:* the near-complete `in_place` proof exceeds try.sh's 60 s/run limit under contention, and `counting_sort` still needs its own
   invariants.

**To finish (for whoever continues).** Give `counting_sort` the analogous invariants (about b, with a unmodified so no `old()`), and close the
`is_permutation` gap — e.g. a bridging lemma `counts_give_permutation` (same length + both k_values + count_equal agreement on [0,k) ==>
is_permutation) proved in isolation and applied at the return, or an unrestricted count_equal endpoint invariant plus a "count_equal == 0 when
no element equals e" link. Then use `-hints` to drop redundant invariants and get under 60 s. No failed check was deleted; both `ensures`
contracts are retained in full.

**Restoration note.** Reconstructed into this new folder from the author's session context after the staging file
(`playground/mistral/toccata-next/counting_sort/`) was overwritten with the reduced concrete-harness variant. Two deliberate, cosmetic
deviations from the staging original: the package is named `counting_sort_generic` to match this folder (Odin convention; avoids collision
with the staging package), and the `odin run` path comment points here. No clause, invariant, lemma, or contract was changed.
