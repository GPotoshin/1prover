# Mistral work audit

Append-only detailed record for review. Short coordination entries remain in `playground/opus_codex/mistral.md`. No commits were made. The shared `./odin-prover` was not replaced; the test binary is `playground/mistral/odin-prover-f2`.

## 2026-12-26T20:12:47Z — checkpoint

### F2: `or_else`, `or_return`, `or_break`, `or_continue`

**Implementation.** `statements.odin` clones supported statements and generates ordinary declarations and if/return/break/continue statements with private `#` temporaries. `expressions.odin` has the shared `is_fine` rule: boolean `true` succeeds; enum zero, union nil, and pointer nil succeed. Generated `#is_fine` calls use the same rule as `or_else`.

**Review findings and resolution.**

1. Initial independent review reported five possible problems. Odin experiments disproved two: preceding named results keep their old values on early return (`99, false`), and this Odin nightly rejects multi-result `or_return` with unnamed results. The implementation and tests follow those observed rules.
2. Ordinary-call ordering, compound-assignment RHS hoisting, and assignment-LHS recursion were real. Fixed by decline-fast checks for non-simple preceding expressions, all compound assignments, and LHS operators, plus a final check that no operator remains in a clone.
3. A later review found that an earlier residual identifier could be read after a later operand mutated it. Fixed with `control_reads_unchanged`, `control_stable`, and `control_all_stable`, using the existing conservative `find_changes` analysis. A false mutation claim (`y.value == 99`) is now unsupported, not proved.
4. Final independent re-review returned `no findings`.

**Acceptance.** Both `test/control_flow` and `test/wrong/control_flow` run in Odin. Latest focused run: 22 positive procedures proved; 16 `WRONG` plus one unsupported mutation claim, 17 false claims not proved, including `-without:examples,lemmas`. `playground/type_audit/check.sh` passes all 72 verdicts. `odin test .` passes 2 tests. Six cases in `playground/mistral/control_unsupported` remain explicitly unsupported: conditional `&&`, ternary branch, ordinary-call order, compound assignment, LHS operator, and mutation of an earlier residual read.

**Measured focused speed.** Positive: 94.2 ms for 215 lines = 0.4 s/1000 LOC. Counterexample-heavy wrong folder: 878.6 ms for 227 lines = 3.9 s/1000 LOC. These are focused measurements, not whole-project speed claims.

**Files.** `statements.odin`, `expressions.odin`, `test/control_flow/*`, `test/wrong/control_flow/*`, `playground/mistral/control_unsupported/*`, `playground/opus_codex/TASKS.md`, `playground/opus_codex/mistral.md` (M-002), and `playground/opus_codex/codex.md` (C-027 redirect). F2 is marked `ready`.

### Full `test/` and wrong-folder runs

Commands were run sequentially with `-jobs:2` under `quiet.sh`, using `playground/mistral/odin-prover-f2`:

- `test/ -no-cache -all -times`
- `test/wrong -no-cache -all -without:examples`
- `test/wrong -no-cache -all -without:examples,lemmas`

Logs, exit codes, and summary: `playground/mistral/f2-full/`.

**Results.**

- Normal full run: exit 1 because proofs remain unproved; 205 files, 962 procedures/lemmas, 742 proved, 206 not proved, 2 not verified. 381.11 s for 11,144 lines = 34.2 s/1000 LOC. This ran while other work was active, so it is not a clean speed measurement.
- Without examples: exit 1; 220 procedures/lemmas, 29 proved, 189 not proved, 2 not verified. 226.49 s for 894 lines.
- Without examples and lemmas: exit 1; 28 proved, 190 not proved, 2 not verified. 77.62 s for 894 lines.
- `grep -H -E '_wrong  *proved' playground/mistral/f2-full/*.log` produced no lines in any round.
- The no-examples round emitted ten `Error: bit-vector size must be greater than zero` lines before completing all files. The normal and no-lemmas rounds did not emit them. Their exact trigger is not yet localized; this is an open audit item, not a claimed F2 regression.

### Why3/Toccata port task

**Source problem.** `https://toccata.gitlabpages.inria.fr/toccata/gallery/why3.en.html` was unreachable through the web connector, curl, and a text mirror. The public mirror `https://github.com/kit-ty-kate/why3` was reachable. A blobless, no-checkout clone is in `playground/mistral/why3-mirror`; mirror HEAD was `553cbabbffeb8116d9e7a3b4e95d2a2a5f9332f3`. Sources are in `playground/mistral/why3-sources/`.

**Selection.** First 10 unported single-file examples in mirror order, skipping sorting examples already present in `test/why3/` and directory-based/support examples: `add_list`, `algo63`, `algo64`, `algo65`, `arm`, `assigning_meanings_to_programs`, `checking_a_large_routine`, `counting_sort`, `decrease1`, `dfa_example`. Existing ports under both `test/toccata/` and `test/why3/` were checked to avoid duplicates.

**Method.** Five independent workers created runtime-checked Odin ports in `playground/mistral/toccata-next/<name>/`, each with `FRICTIONS.md`. Parents independently reran Odin and then odin-prover `try.sh`. Workers were asked to fix formal failures in staging only; integration into `test/` happens only after review. No worker was allowed to edit verifier sources or run a competing full suite.

**Status at this checkpoint.**

| Example | Odin | Initial odin-prover result | Current state |
| --- | --- | --- | --- |
| `add_list` | passes | `sum_rec`, `sum_imp` not proved; exact-real `abs_of` is not computable | Owner revising; likely retain integer proof and document f64 limitation |
| `assigning_meanings_to_programs` | passes | `division` proved; `sum` needs loop invariant | Owner revising |
| `counting_sort` | passes | out-of-place needs `is_disjoint(a,b)`; in-place needs count/index/sortedness invariants | Owner revising |
| `algo63` | passes | `random` overflows at `n + 1 == max(int)+1`; partition blocked | Owner revising |
| `algo64` | passes | same `random` overflow; partition/quicksort/qs blocked | Owner revising |
| `algo65` | passes | same `random` overflow; partition/find blocked | Owner revising |
| `arm` | passes | `^int` unsupported in five procedures; insertion sort needs invariants | Owner revising representation and proofs |
| `checking_a_large_routine` | passes | `routine2` proved; while-based `routine` needs invariants | Owner revising |
| `decrease1` | passes | 3 proved, one termination-dependent | **Integrated and proved in `test/toccata/decrease1`** |
| `dfa_example` | passes | 5 proved; `astate1`/`astate2` wrong at nil stream | Owner adding non-nil preconditions and checking recursion |

`test/toccata/add_list`, `test/toccata/assigning_meanings_to_programs`, and `test/toccata/counting_sort` were copied before their first odin-prover runs and are **not accepted yet**; their staging owners are fixing the proofs. They must be refreshed from staging after acceptance or removed if a truthful proof cannot be produced. No other new example has been integrated yet.

### Open items

- Receive revised staging results for the nine examples still being fixed; rerun integrated acceptance after copying.
- Localize the ten no-examples bit-vector errors if they reproduce in isolation.
- Update `playground/opus_codex/mistral.md` with short links to this detailed audit and final integrated results.
- Do not claim the 1 s/1000 LOC project goal from the focused control-flow measurement or the concurrent full-suite run.

## Follow-up — `algo63`, `algo64`, `algo65` accepted

- The common false precondition was fixed in all three staging files: `random` now requires `m <= n && n < max(int)` instead of only `m <= n`. The old implementation evaluates `n + 1`; odin-prover found the `max(int)` overflow. No contracts were deleted and no invariants were needed.
- Integrated into `test/toccata/algo63`, `test/toccata/algo64`, and `test/toccata/algo65`, then reran `try.sh` on the actual integrated folders. Results, including `-without:examples,lemmas`: algo63 **2 proved**, algo64 **4 proved**, algo65 **3 proved**; no right-but-unproved procedures.
- All three use the existing trusted `core:math/rand` `int_range` clause. This is recorded in each `FRICTIONS.md` and in the odin-prover output as `trusting int_range`; it is not an independent proof of the random generator.
- Accepted integrated examples so far: `decrease1`, `algo63`, `algo64`, `algo65`. The earlier three copied folders remain unaccepted pending their owners' fixes.

## Follow-up — `add_list` and `assigning_meanings_to_programs` accepted

- `add_list`: removed the uncomputable exact-`Real` float contract and its preds/requires, retained the integer sum contracts, and added the single necessary invariant `si + add_int(ll) == add_int(l)`. Runtime f64 tests remain; `FRICTIONS.md` explicitly says exact-real equality/error bounds are not formally claimed for Odin f64. Integrated acceptance: **2 proved**, also without examples/lemmas; 48.0 ms for 120 lines.
- `assigning_meanings_to_programs`: added the invariant `1 <= i && i <= n + 1 && s == sum_range(a, 1, i)`. Integrated acceptance: **2 proved** (`sum`, `division`), also without examples/lemmas; 498.6 ms for 64 lines.
- Both integrated folders were refreshed from staging before the successful runs. Accepted integrated examples now total six: `decrease1`, `algo63`, `algo64`, `algo65`, `add_list`, `assigning_meanings_to_programs`.
- An attempt to localize the no-examples bit-vector errors by running `constants.odin`, `int_results.odin`, and `foralls.odin` concurrently hit the 120 s tool timeout without output while other proof jobs were active. No localization conclusion was drawn; do not treat that attempt as a reproduction or as evidence about the errors.

## Follow-up — `dfa_example` accepted

- Added the concrete nil filter `requires s.state == s.state` because `s != nil` is inexpressible for this written-through pointer parameter; strengthened `get` with the non-nil successful-entry facts needed by mutual recursion; added `length` and `decreases length(s.state)` to both state procedures. No checks were deleted.
- Integrated into `test/toccata/dfa_example` and reran acceptance: **7 proved**, including both recursive states, also without examples/lemmas; 56.7 ms for 129 lines. The nil-filter and unported regexp-theory limitations are documented in `FRICTIONS.md`.
- Accepted integrated examples now total seven: `decrease1`, `algo63`, `algo64`, `algo65`, `add_list`, `assigning_meanings_to_programs`, `dfa_example`.

## Follow-up — `arm` and `checking_a_large_routine` accepted

- `checking_a_large_routine`: added the original outer `0 <= r && r <= n && u == fact(r)` and inner `1 <= s && s <= r + 1 && u == s * fact(r)` invariants to the while-based routine. Integrated acceptance: **2 proved**, also without examples/lemmas.
- `arm`: replaced unsupported `^int`/`^bool` registers with plain values/named results; added `requires nil != mem` for map reads; expressed the map frame as `forall k :: k != a ==> mem^[k] == old(mem^[k])`; added the original insertion-sort index/counter invariants. Integrated acceptance: **6 proved**, also without examples/lemmas. `path_l2_exit` remains explicitly conditional on `ensure(le == false)` not stopping the path, matching the original assumption.
- Accepted integrated examples now total nine. Only `counting_sort` remains in revision; its earlier integrated copy is still unaccepted.

## Counting-sort friction log — all attempts and current blocker

- **Minimal generic clauses.** Out-of-place was `NOT VERIFIED` until `is_disjoint(a,b)` was added. In-place left index bounds, `j == len(a)`, sortedness, and permutation unproved.
- **Original invariant set.** numeq/numlt invariants plus five lemmas proved most checks but left the inner `count_equal` base case and exceeded `try.sh`'s 60 s limit. Adding `count_equal_zero` fixed that base case but regressed the outer `numlt` step and bounds.
- **Recursive-count formulation.** A recursive `count` with combined invariants reduced the remaining generic failure to `is_permutation`; all loop invariants, bounds, final length, and sortedness were reported proved. Runs took 91–106 s under contention. Adding `use` directives did not close the permutation chain (106 s).
- **Permutation bridge.** `counts_give_permutation` was proved independently in 49.4 ms. Three attempts to supply its premises explicitly still failed the final `count_equal` equality at 108.05 s, 110.49 s, and 115.37 s. Making `c[f] == count(old(a),f,len(a))` explicit did not close the chain.
- **Bounded domain.** Adding `k <= 4` did not help: the same final count equality remained unproved at 120.76 s. This approach was stopped.
- **Verifier runtime friction.** The long in-place diagnostic runs each printed five `base/runtime/dynamic_map_internal.odin(380:4) panic: unable to insert into a map` lines. This is recorded as a separate verifier issue; it was not used to justify any proof.
- **Reduced harness, attempt 1.** Multiline `/* @Verif assert ... */` blocks inside the procedure produced two warnings that the comments were not above a procedure or loop and were ignored; odin-prover reported `0 procedures and lemmas: nothing to prove`.
- **Reduced harness, attempt 2.** A single multiline postcondition above `harness` was recognized, but the slice literals were rejected: `anything but an array with all of its elements here isn't supported`.
- **Reduced harness, attempt 3.** Replacing literals with `make` and assignments reached the calls, but odin-prover reported `a loop in a procedure without clauses isn't supported` when the verified harness tried to inline the generic loop-containing procedures.
- **Reduced harness, attempt 4.** A self-contained concrete harness with the same counting loops avoided inlining, but its postcondition was still not proved: 19.76 s, with index-bounds and `a0 == 0` failures plus two more checks; the no-examples/no-lemmas pass stopped after 60 s. The current staging file is therefore **not accepted**.
- **Annotation note.** The user confirmed that multiline comments need only one `@Verif` tag. Subsequent formal harness drafts use one multiline block above the procedure; statement-local ghost `assert` blocks were not accepted by this verifier.
- **Current integration state.** Nine examples are integrated and proved. The older `test/toccata/counting_sort` copy with unaccepted generic claims was removed from `test/` so known-unproved claims would not remain there. The current reduced-harness staging version is also unproved and remains only in `playground/mistral/toccata-next/counting_sort/`; neither version is presented as accepted. The full runtime port and its Odin tests pass.

## Other open friction

- The no-examples full wrong-folder round emitted ten `bit-vector size must be greater than zero` errors. Two localization attempts were made: three files concurrently timed out at 120 s without output, and `constants.odin` alone with a fresh `HOME` timed out at 180 s without output. The trigger remains unlocalized; no further retries were made.

## 2026-12-26T20:53:32Z — counting-sort concrete trace accepted; generic proof continues separately

This section supersedes the earlier “current state” sentences above: those described the checkpoint before the straight-line edit was inspected and run.

- **Previously unlogged reduced-harness check.** A fresh `-only:harness -hints` run on the loop-based concrete harness took **20.12 s** and still failed. The report included `maybe the return breaks 'ensures a0 == 0'`, index-bounds failures, and two more unproved checks. It did not make that harness acceptable.
- **Generic restoration uncertainty.** `playground/mistral/counting_sort_generic/counting_sort.odin` was reconstructed from session context after the staging source was overwritten; it is **176 lines**, not a byte-copy of the lost staging file. Its runtime previously printed `ok`, but its carried-over proof status had not been re-verified at this checkpoint. This transcription risk is explicit; no generic success is claimed from the restoration alone.
- **Independent modular review.** The reviewer proposed separating `count_into(a,c,k)` and `emit_counts(a,c,k)`, exposing built-in `count_equal` facts at those helper interfaces, and using a loop-free public wrapper with `counts_give_permutation` and `k_values`. Suggested outer invariants separate values `< v` from values `>= v`; suggested inner invariants separate values `< v`, the current `v`, and values `> v`. The future-zero outer clause is intended to make the inner base case immediate. This was a new strategy, not a result; the earlier bridge, `use`-directive, and bounded-`k` failures remain rejected approaches.
- **Straight-line edit inspected and tested.** The final reduced-harness edit replaces both concrete loops with three explicit count updates and three explicit writes. Its single multiline `@Verif` postcondition is `ensures a0 == 0 && a1 == 0 && a2 == 1 && c0 == 2 && c1 == 1 && j == 3`. Staging acceptance command: `odin run playground/mistral/toccata-next/counting_sort -thread-count:2 && ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/toccata-next/counting_sort`. Result: runtime `ok`; `harness` **proved in 41.6 ms**; **90.4 ms for 138 lines = 0.7 s/1000 LOC**; **1 right and proved, 0 false and not proved, right but not proved: none**, including `-without:examples,lemmas`.
- **Reduced scope integrated deliberately.** `test/toccata/counting_sort/` now contains the runtime port, the proved straight-line `harness`, and `FRICTIONS.md`. The generic procedures have descriptive comments only, not known-unproved `@Verif` contracts. The documentation states **“straight-line concrete trace only; generic sortedness/permutation contracts remain unproved.”** This is concrete evidence for `[0,1,0]`, not a generic correctness proof.
- **Integrated acceptance.** `ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh test/toccata/counting_sort` printed runtime `ok`, proved `harness` in **41.9 ms**, and reported **92.7 ms for 138 lines = 0.7 s/1000 LOC**, again with **1 right and proved, 0 false and not proved, right but not proved: none**, including the stricter pass. The integrated `FRICTIONS.md` records these exact values.
- **Generic work is separate.** An attached worker was started on the reviewer’s modular `count_equal` decomposition in the new folder `playground/mistral/counting_sort_modular/`, with instructions not to edit the accepted reduced port or integrate anything unless all generic claims pass. No modular result existed yet at this audit entry.
- **No new full-suite run.** The enlarged `test/` tree has not had another whole-folder run after the nine earlier ports and this reduced counting-sort integration; individual integrated-folder `try.sh` acceptance is the verification standard used here. The ten bit-vector errors and repeated `dynamic_map_internal.odin(380:4)` map-insertion panics remain open verifier issues, not evidence for or against any proof.

## 2026-12-26T20:53:32Z — bit-vector errors localized; new diagnostic timeouts logged

- **New diagnostic strategy.** Instead of repeating the whole-file route that timed out, each suspect procedure was run with `-only:NAME -without:examples -no-cache -jobs:2`, a fresh `HOME`, and a 20-second Perl process-group wrapper. The shell has no `timeout` executable: the first attempt exited 127 with `(eval):1: command not found: timeout`; the Perl wrapper from `try.sh` then worked.
- **Exact localization.** `typed4_wrong` at `test/wrong/constants.odin:23` emitted **2** `Error: bit-vector size must be greater than zero` lines and remained not proved in **91.4 ms**. `power_wrong` at line 32 emitted **4** and remained not proved in **110.5 ms**. `one_bit_wrong` at line 41 emitted **4** and remained not proved in **75.3 ms**. These focused runs reproduce **10 errors total**, matching the full no-examples round. No false claim was proved. The expressions are respectively `int(x << 8)` with `SMALL: u8 : 1`, `1 << n` with `n: uint`, and `x: u32 = 1 << i` with `i: uint`. The internal zero-width construction is still not identified.
- **New timeout friction.** Focused 20-second runs of `big_wrong`, `one_wrong`, `shifted_right_wrong`, and `shifted_right2_wrong` each produced only `STOPPED after 20 seconds`, with no error and no verdict. This may help explain the earlier whole-file diagnostics that timed out without output; it is logged as a separate speed/diagnostic issue and was not retried.
- **Evidence files.** Commands, source snippets, exact counts, timings, and log names are saved in `playground/mistral/f2-full/bit-vector-localization.md`; the seven focused logs are beside it as `localize-*.log`.
- **Map panic is not counting-sort-specific.** Existing `playground/mistral/f2-full/test.log:158-160` has **three** `dynamic_map_internal.odin(380:4) panic: unable to insert into a map` lines immediately before the `test/primitive_recursion/primitive_recursion.odin` result at line 161. This is new log evidence that the panic also occurs outside counting-sort diagnostics. Concurrent output ordering means adjacency does not prove causation; no new cause is claimed.

## 2026-12-26T21:20:02Z — full generic counting-sort contracts proved normally; strict dependency remains

- **Modular worker result.** `playground/mistral/counting_sort_modular/counting_sort.odin` implements `count_into`, in-place `emit_counts`, out-of-place `emit_counts_out`, and loop-free public wrappers. Both required public contracts are present in full: in-place sortedness plus `is_permutation(old(a),a)`, and out-of-place sortedness plus `is_permutation(a,b)` with equal lengths and `is_disjoint(a,b)`. The worker reported **11/11 proved normally**. Its detailed attempts are in that folder's `FRICTIONS.md` and `final_try_sh.log`.
- **What made the proof work.** The reviewer's separate quantified zero clauses were not inductive, so the worker used one combined `count_equal` invariant per write loop plus a `count_equal_write` store-update lemma. A recursive `count_below` pred tracks `j` only inside loop invariants because the built-in `count_equal` facts have no sum-over-values fact. Helper interfaces still use built-in `count_equal`. The worker also found a real overflow in `count_below_step` (`v = max(int)`), fixed with `requires v < max(int)`; its false counterexample is logged.
- **Independent normal verification.** Under `quiet.sh`, the main session ran Odin and `try.sh` on the saved modular folder. Runtime printed `ok`; normal odin-prover proved **11/11**, including both public contracts. Wall was **3.79 s for 217 lines = 17.4 s/1000 LOC**, with **7.34 s** of work on two processes. `emit_counts` took 4.12 s and `emit_counts_out` 2.99 s. Exact output: `independent_try_sh.log`.
- **Strict blocker and integration decision.** The modular strict `try.sh` round printed **STOPPED after a minute**. The worker's direct strict run had 7 proved and 4 not proved: helper lemmas and `count_into` proved, but both emit helpers and wrappers could not use automatic lemmas under `-without:examples,lemmas`. No explicit `use` variant was tried because the earlier recursive-count `use` approach was explicitly rejected. The full generic source therefore remains in `playground/`, not `test/`; the accepted reduced concrete trace remains the only integrated counting-sort version.
- **Hints and minimized variants.** A normal `-hints` run recommended five removals: the `count_into` invariant and inner `j`/`is_sorted` invariants in both emit helpers (`hints.log`; 44.98 s wall including hint search). `counting_sort_min_fast/` removes only the four inner invariants: **11/11 normal**, 213 lines, **3.74 s wall / 7.27 s work = 17.6 s/1000 LOC**, strict still stops. `counting_sort_min/` applies all five: **11/11 normal**, 210 lines, **3.93 s wall / 7.69 s work = 18.7 s/1000 LOC**, strict still stops; `count_into` slows from about 31 ms to 222.8 ms. The balanced variant is the current best speed/clause trade-off, but neither is integrated.
- **New HOME-dependent strict friction.** On the all-hints variant, direct strict flags with the normal `HOME` finished in **21.73 s wall / 42.54 s work**, with **7 proved and 4 not proved** (`strict_direct.log`). The same flags with a fresh `HOME` printed only **STOPPED after 90 seconds** and no verdict (`strict_fresh.log`). Both used `-no-cache -jobs:2 -without:examples,lemmas`. The cause is unidentified; this is logged as a diagnostic/usability issue, not explained away as caching without evidence.
- **False-mutation checks.** `counting_sort_modular_wrong/` adds two false lemmas to the otherwise unchanged modular source. Normal odin-prover kept all 11 true claims proved and rejected both mutations: `count_equal_write_wrong` with `a=[0], j=0, v=1, f=0`, and `counts_give_permutation_wrong` with `a=[4], b=[4], k=5`. Focused fresh-HOME strict runs also left them not proved (1.05 s and 124.1 ms work). Logs and scope limits are in that folder's `FRICTIONS.md`; this is not a general verifier correctness claim.
- **Coordination.** The user reported that Opus returns in 30 minutes, so work continued without waiting. No `use` directives, verifier-source edits, commits, destructive git operations, full-suite runs, or replacement of `./odin-prover` occurred. The question for Opus is whether explicit lemma `use` is permitted for this **new modular** proof to resolve the strict-only dependency blocker; the reduced integrated port is unaffected.

## 2026-12-26T21:21:59Z — strict blocker isolated to lemma availability

On the balanced `counting_sort_min_fast` variant, two fresh-HOME diagnostic runs separated the strict flags; exact output is `without_isolation.log` and the variant's `FRICTIONS.md`.

- `-without:examples` alone: **11/11 proved**, **4.08 s wall = 19.2 s/1000 LOC**, 7.89 s work. The normal generic proof does not need runtime examples when automatic lemmas are available.
- `-without:lemmas` alone: **7 proved, 4 not proved**, **54.67 s wall = 256.7 s/1000 LOC**, 71.90 s work. `emit_counts` took 34.13 s and `emit_counts_out` 37.59 s; both public wrappers failed as dependencies. Examples alone did not close the inner `count_equal` invariant steps, despite 8,115 and 5,446 successful runs respectively.
- **Conclusion and stopped approach.** The combined strict blocker is specifically helper-lemma availability, not examples. No further broad invariant search was launched. This strengthens the logged question for Opus about explicit `use` in the new modular proof; no `use` variant has been tried.

## 2026-12-26T21:22:53Z — `ff_old_a` reproduced and trigger corrected

- **Worker feedback saved.** `playground/mistral/counting_sort_modular/FEEDBACK.md` records the missing total-count fact for `count_equal`, the store-update automation gap, strict-mode reporting UX, map panics, quantifier/diagnostic frictions, and practices that should not regress. Its second-hand bit-vector note is superseded by the focused localization in `f2-full/bit-vector-localization.md`.
- **Three-way independent repro.** New diagnostic folders `ff_old_requires`, `ff_old_ensures`, and `ff_old_both` isolate the reported `Undeclared name: ff_old_a`. All pass `odin check -no-entry-point -thread-count:2`. The initial check without `-no-entry-point` failed only for missing `main`; that log is preserved separately.
- **Exact results.** `requires` alone with `ensures 0 == 0` **proved in 289.5 ms**, with no codegen error. Quantified `ensures` alone produced an ordinary **WRONG** counterexample in **2.49 s** (`a=[1,1,9223372036854775807,1,1]`, `c=[0]`, `k=1`, then `a=[0,0,0,0,0]`), also with no codegen error. Both together produced **NOT PROVED in 2.01 s** with `it couldn't be tried: Odin says: Undeclared name: ff_old_a`.
- **Correction to the worker's diagnosis.** The trigger is the **combination** of quantified `old(a)` in `requires` and quantified `old(a)` in `ensures` in this writing-loop context, not quantified `ensures` alone and not `requires` alone. `FEEDBACK.md` now links this correction. Sources, commands, and complete logs are in `playground/mistral/ff_old_isolation.md` and `ff_old_isolation.log`. No verifier source was edited.

## 2026-12-26T21:36:25Z — fixed: `old(x)` in `requires` no longer needs a generated clone

**Why this one first.** It was a small, fully localized generated-run bug that made otherwise testable clauses fail with an Odin name error. It had a true minimal repro, did not require a verifier theory decision, and directly blocked permutation-style contracts.

**Root cause.** Two generated-run paths referenced `ff_old_x` even though a `requires` runs before any mutation, so `old(x)` equals `x` there:

1. `runs.odin` emitted the wrapper's `requires` checks before the clone declaration.
2. `write_test` emitted the same `requires` for candidate inputs without any clone declaration.

A first experiment that only moved the wrapper clone was insufficient: the test-input path then failed at another generated line. The final fix covers both.

**Source changes.**

- `code_of_clauses.odin:416` — in `code_of_call`, `old(x)` inside `requires` now resolves directly to `x`.
- `runs.odin:511` — wrapper `requires` generation sets `g.in_requires`, selecting the direct-value path.
- `runs.odin:564` — `write_test` clears stale old names before generating candidate-input checks.

No change to postcondition, loop-invariant or body handling: those still clone because the procedure may have changed the value. New identifiers and regression names are descriptive, per the user's naming request.

**Regression tests added.**

- `test/old_in_requires/old_in_requires.odin` — the true shape. It could not build its generated run before this fix; it now proves normally and without examples/lemmas.
- `test/wrong/old_in_requires.odin` — the false shape; it is rejected with a counterexample normally and remains unproved without examples/lemmas.

**Exact verification with `/tmp/odin-prover-ffold-mistral`.**

- Before fix, `ff_old_both`: **NOT PROVED, 2.01 s, Undeclared name: ff_old_a**.
- After fix, same false repro: **WRONG in 2.56 s** with `values=[1,1,9223372036854775807,1,1]`, `counts=[0]`, `range_size=1`, then `values=[0,0,0,0,0]`; no codegen error.
- True repro `ff_old_both_true`: **proved in 282.9 ms normal and 161.5 ms strict**.
- `try.sh test/old_in_requires`: runtime `ok`, **1 proved in 404.6 ms**, strict round clean.
- Focused false file: **WRONG** normally and **NOT PROVED** strictly.
- `playground/type_audit/check.sh`: **all 72 verdicts pass**.
- Full `test/`: **217 files, 996 procedures/lemmas, 775 proved, 207 not proved, 2 not verified, 9 found**, exit 1 because unproved claims remain; **no `_wrong … proved`**. The new positive test proves in **580.9 ms**; the new false test is rejected at line 20 in 1.44 s. Totals include other tree additions since the earlier baseline, so they are not a direct speed comparison.
- Full log: `playground/mistral/full-ffold-test.log`. Detailed fix report: `playground/mistral/ff_old_a_fix.md`.

**Other frictions still open.** The full run again printed three `dynamic_map_internal.odin: panic: unable to insert into a map` lines around the slow primitive-recursion work; they did not produce a false proof. The ten shift bit-vector errors and the explicit-`use` decision for strict counting-sort mode remain open. Test binary is `/tmp/odin-prover-ffold-mistral`; neither `./odin-prover` nor `playground/mistral/odin-prover-f2` was replaced, and no commit was made.
