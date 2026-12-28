# What was in the way

Notes from porting [counting_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/counting_sort.en.html), mirror source:
https://github.com/kit-ty-kate/why3/blob/master/examples/counting_sort.mlw.

**Runtime port.** Both procedures are present: `counting_sort` sorts `a` into `b`, and `in_place_counting_sort` counts before overwriting `a`.
`main()` checks the original `[0,1,0]` harness, 11 edge cases, and 30 deterministic slices against `slice.sort`, including sortedness,
permutation by equality with the sorted result, and that the out-of-place version leaves `a` unchanged. `odin check` and `odin run` pass.

**Formal scope, explicitly limited.** The intended generic contracts are described in comments above the procedures: out-of-place needs `0 < k`,
`k_values(a,k)`, equal lengths and `is_disjoint(a,b)`, and both versions intend sortedness and permutation. Those generic obligations are
**not formally claimed here**. The only `@Verif` block is on `harness`, a straight-line trace of the original concrete `[0,1,0]` example,
using one multiline comment. This is a reduced formal scope and concrete evidence only, not a claim that the generic proof succeeded.

**Attempts and exact blockers.** The minimal clauses left bounds, `j == len(a)`, sortedness and permutation unproved. The original
numeq/numlt invariants plus five lemmas proved most checks but left the inner count base case and exceeded `try.sh`'s 60 s limit. A recursive
`count` with combined invariants reduced this to the final `is_permutation` link, at 91–106 s under contention. `counts_give_permutation`
was then proved independently in 49.4 ms, but explicit attempts to chain the counting-loop exit facts and `is_count_equal` to its premises
still left the final count equality unproved at 108–120 s. Bounding the formal precondition to `k <= 4` did not help (120.76 s). The bridge
and bounded-domain approaches were stopped after repeated failures; no failed generic check is hidden by this file.

**Open obligations.** A future proof still needs a cheap connection from the counting-loop exit facts to `count_equal` agreement for every
value in `0..<k`, followed by `counts_give_permutation`, and the analogous out-of-place invariants. Runtime tests cover both properties now;
the generic formal obligations remain open. The verifier also printed five `dynamic_map_internal.odin: panic: unable to insert into a map`
lines during the long diagnostic runs; that separate issue is recorded in `playground/mistral/AUDIT.md` and was not used to justify a proof.

**Reduced-harness attempts and current state.** Statement-local multiline `@Verif assert` blocks were ignored with two warnings. A multiline postcondition above `harness` was recognized, but slice literals were unsupported; `make` plus assignments then failed because odin-prover would not inline a loop in a procedure without clauses. A self-contained concrete harness avoided inlining but still failed its postcondition and bounds at 19.76 s, and the stricter pass stopped after 60 s. A fresh `-only:harness -hints` run also failed at 20.12 s, still reporting that the return could break `ensures a0 == 0`, with index bounds and two more checks unproved.

**Accepted reduced result — straight-line concrete trace only.** Replacing the loops with the explicit three-count/three-write trace makes the single `harness` postcondition prove in **41.6 ms**. `odin run` prints `ok`; the full staging-folder `try.sh` run takes **90.4 ms for 138 lines (0.7 s/1000 LOC)** and reports **1 right and proved, 0 false and not proved, right but not proved: none**, including `-without:examples,lemmas`. The proved postcondition is exactly `a0 == 0 && a1 == 0 && a2 == 1 && c0 == 2 && c1 == 1 && j == 3` for the concrete `[0,1,0]` trace. **Generic sortedness and permutation contracts remain unproved and are not tagged `@Verif` in this reduced port.** The complete attempt log, including the five `dynamic_map_internal.odin` map-insertion panics per long diagnostic run, is in `playground/mistral/AUDIT.md`.

- **`examples.odin`**: the runnable check (`main` and the helpers only it needs) lives in `examples.odin`, so `counting_sort.odin` is the port and its clauses only. `odin run test/toccata/counting_sort` exits 0 and `odin check` sees nothing but the verified code.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/counting_sort -all -no-cache -jobs:1 -budget:20000`

- `counting_sort` — **not proved** — it relies on emit_counts_out, and that isn't proved
- `emit_counts_out` — **not proved** — proof search reached the 20000 ms work budget; 'invariant forall f in 0..<k :: count_equal(b, f, 0, j) == (c[f] if f < v else (i if f == v else 0))' isn't kept by an iteration

## Search with a 5,000 ms budget on 28 December

At the start of the loop in `emit_counts`, the write position `j` must
equal `count_below(old(a), v, len(a))`. The missing step connects the
starting position with the count in the original array.
