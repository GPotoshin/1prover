# Performance

The project target is **about 1 second per 1000 lines of verified Odin**. The current full-suite measurement is roughly **30 seconds per 1000 lines**, so there is a factor of about 30 to close. This document keeps the measurements honest: what the number includes, where the time goes, and which optimisations were tested.

## The metric

The verifier prints a line like:

```text
385.95 s, 19004 checks for 12482 lines, 30.9 s per 1000, 700.84 s of work on 2 processes at once
```

Read it as:

- **wall time** — elapsed time for the whole run at the chosen parallelism;
- **checks** — Z3 queries and real-Odin runs attempted;
- **lines** — lines of Odin containing the clauses, not a normalised “difficulty” measure;
- **s per 1000** — wall time divided by lines;
- **work** — sum of process time across workers; on 2 jobs it can exceed wall time.

This metric is dominated by a small number of hard queries. It is useful for regression tracking, not for judging the median experience. Always report the distribution as well.

## Current full-suite numbers

Two full runs are preserved:

| Run | Files | Procedures and lemmas | Proved | Not proved | Wall | Lines | s/1000 | Work |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| before `ff_old_a` fix | 205 | 962 | 742 | 206 | 381.11 s | 11144 | 34.2 | 685.92 s |
| after `ff_old_a` fix | 217 | 996 | 775 | 207 | 385.95 s | 12482 | 30.9 | 700.84 s |

The fix added 12 files and 1338 lines while reducing the per-line figure; the new positive test itself proves in 580.9 ms. Both runs have `2 not verified`, `9 found`, and no `_wrong … proved`.

Other fixed costs in the second run:

- find files: 54.5 ms;
- load files: 1.89 s;
- prove: 384.00 s;
- clean the cache: 0.5 ms.

File discovery and loading are negligible. Proof search is the whole problem.

Slowest single procedure: `test/toccata/base64/base64.odin:72: decode`, **40.63 s**, not proved. Slowest check in the same file: `decode_encode`, 6.84 s.

## Distribution: the average hides the tail

From the per-procedure timings in the archived full log (846 timed procedures; some trusted or query-free entries have no timing):

| Group | Count | Total | Median | p90 | p99 | Max |
|---|---:|---:|---:|---:|---:|---:|
| proved | 648 | 274.2 s | 37 ms | 1.00 s | 6.03 s | 15.07 s |
| not proved | 198 | 361.0 s | 249 ms | 1.44 s | 29.5 s | 40.63 s |

Facts worth keeping:

- **Half of all proved procedures finish in 37 ms.** The common case is already fast.
- **57% of measured time is spent on procedures that are not proved.** Twelve unproved procedures exceed 10 s each. They are mostly `*_is_right` obligations in the symbolic/prover ports, plus `combination_wrong` and `decode`.
- Eleven proved procedures exceed 5 s; three exceed 10 s. They are legitimate targets, but they are not representative.
- The top 15 slow procedures include only three proved ones (`euler_sieve` 15.07 s, `cross_out` 13.30 s, `shortest_way` 12.59 s). The rest are unproved.

Implication: optimising the median is a different project from cutting the suite's wall time. The largest immediate win is to **stop spending 30–40 s on queries that will end in “not proved”**. A lower default per-check timeout, a budget-aware search, or a “give up early and report the missing fact” mode would improve the headline number without touching the fast path. Any such change must be measured against the false-proof traps, not just wall time.

## Counting sort

The modular generic proof now in `test/toccata/counting_sort` (`counting_sort_min_fast`, 11/11 normal) reports 8.86 s of work for 213 lines on the worker binary, roughly 21 s/1000 by wall time. The 11 procedures range from 9 ms to 4.32 s. The two top-level contracts prove in about 30–38 ms each; the cost is concentrated in the two write loops (`emit_counts` 4.32 s, `emit_counts_out` 4.30 s). This is the expected shape: the loop invariant over a quantified count is the hard query. The earlier modular variant (217 lines) reported 7.31–8.96 s of work; the difference is within run-to-run noise.

The reduced concrete harness proved faster but proves a much weaker claim. It must not be used as evidence that the generic contract is fast.

## What made things faster

Measured or repeatedly observed:

- **Process isolation per hard query.** A crash or Z3 hang no longer kills the run; the scheduler can move on.
- **Caching successful and failed attempts.** Re-running an unchanged file is near-instant. `-no-cache` is for acceptance runs, not everyday iteration.
- **Avoiding repeated work.** The data-oriented pass showed that compact structs alone did not help; removing duplicate formula construction and repeated solver calls did.
- **Decomposition.** A named lemma that closes a hard quantifier is usually faster than asking Z3 to find the same argument inside a large procedure. The counting-sort `count_equal_write` lemma is an example: 8.8 ms to prove, and it removes a quantified store-update search from the loop.
- **Smaller clauses.** `-hints` identifies clauses that do not change a result. Removing them reduces both solver load and maintenance.
- **Not re-checking trusted contracts.** They are assumptions by design; spending solver time on them is waste, though they still need review.

## What did not help

- **Compact or data-oriented struct layout by itself.** The experiment in `DATA_ORIENTED_PLAN.md` did not produce a speedup; the win was in avoiding repeated work, not in cache layout.
- **Simply increasing the timeout.** It changes “not proved” into “not proved after longer”, and can hide regressions in the summary.
- **Treating the per-1000 number as a score.** Adding easy lines improves it; adding one hard, valuable theorem worsens it. Track the distribution and the proof outcome together.
- **Parallelism as a substitute for pruning.** Two jobs roughly halve wall time, but work done on doomed queries is still wasted. The full run's 700.84 s of work for 385.95 s wall shows the limit of this lever.
- **One global cache shared across binaries.** Different builds can disagree about a proof; cache keys must include the binary/version. Acceptance uses `-no-cache`.

## Measurement discipline

- Record the binary, the exact command, `HOME`, and whether the cache was used. A strict run with normal `HOME` finished in 21.73 s (7 proved, 4 not); the same run with a fresh `HOME` produced no verdict in 90 s. That discrepancy is unresolved; do not compare timings across different `HOME` settings.
- Use `try.sh` with its fresh temporary `HOME` for acceptance. Use a normal `HOME` for interactive iteration.
- Run one timing-sensitive job at a time, or record `-jobs`.
- Prefer per-procedure times from the log over a single wall number when deciding what to optimise.
- Keep the raw full-run log only when it documents a regression or an unresolved failure; otherwise keep the summary line and the command.

## Next performance work, in order

1. **Bound the cost of failure.** A per-check budget that reports “no proof within X; the missing fact is …” would cut the unproved tail. Measure how many currently-unproved procedures become usefully diagnosed instead of merely slower.
2. **Profile the top proved procedures.** `euler_sieve`, `cross_out`, and `shortest_way` are legitimate 12–15 s proofs. Determine whether the cost is formula size, quantifier instantiation, or repeated solver calls.
3. **Reduce the symbolic/prover port's hard obligations.** The `*_is_right` family accounts for most of the tail. Either find the reusable lemma that closes them or mark them as known-hard with a smaller budget.
4. **Keep the fast path fast.** Half of proved procedures are already at 37 ms. Do not trade that away for a marginal improvement on the tail.
5. **Re-measure the full suite after each change** with the same command and record the new row here. The goal remains 1 s/1000 lines; today's honest figure is 30.9 s/1000, with a 37 ms median for proved procedures.
