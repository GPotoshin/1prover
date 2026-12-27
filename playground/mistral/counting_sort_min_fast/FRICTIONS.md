# Balanced hint-minimized modular counting_sort

Derived from the independently verified `playground/mistral/counting_sort_modular` source. This variant removes only the four inner-loop invariants that `-hints` marked unnecessary, and **keeps** the `count_into` invariant because removing it made that procedure about 7× slower.

## Exact change

Removed from each inner write loop:

```odIN
invariant j == count_below(old(a), v, len(a)) + i // use a instead of old(a) in emit_counts_out
invariant is_sorted(a, 0, j)                     // use b instead of a in emit_counts_out
```

The source is 213 lines with 15 lines containing `invariant`, versus 217 lines and 19 in the modular original. Package and run-comment names were changed to `counting_sort_min_fast`; no contract, helper lemma, outer invariant, or remaining inner invariant changed.

## Verified result

Command, run under `quiet.sh` with no competing proof work:

```sh
odin run playground/mistral/counting_sort_min_fast -thread-count:2
ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/counting_sort_min_fast
```

- Runtime: `ok` (original harness, 11 edge cases, and 30 deterministic cross-checks against `slice.sort`).
- Normal odin-prover: **11/11 proved**, including both full generic public contracts.
- Wall: **3.74 s for 213 lines = 17.6 s/1000 LOC**; work: **7.27 s** on two processes.
- Slowest procedures: `emit_counts` 3.81 s, `emit_counts_out` 3.23 s, `count_into` 31.3 ms.
- Strict `try.sh` round: **STOPPED after a minute**. Therefore this is not integrated into `test/`.

Full output: `try_sh.log`.

## Comparison

| Variant | Lines | Invariant lines | Normal wall/LOC | Work | Strict `try.sh` |
| --- | ---: | ---: | ---: | ---: | --- |
| `counting_sort_modular` | 217 | 19 | 17.4 s/1000 | 7.34 s | STOPPED after 60 s |
| `counting_sort_min_fast` | 213 | 15 | 17.6 s/1000 | 7.27 s | STOPPED after 60 s |
| `counting_sort_min` (all five hints) | 210 | 14 | 18.7 s/1000 | 7.69 s | STOPPED after 60 s |

This balanced variant has the least measured work and four fewer handwritten invariants than the original; the wall/LOC difference from the original is small enough to treat as noise. The all-hints variant has fewer clauses but is slower, chiefly because `count_into` took 222.8 ms instead of about 31 ms.

## Isolating the strict blocker

Two additional fresh-HOME runs separated the flags (`without_isolation.log`):

- `-without:examples` with automatic lemmas still available: **11/11 proved**, **4.08 s wall = 19.2 s/1000 LOC**, 7.89 s work. Examples are not needed for the normal proof.
- `-without:lemmas` with examples still available: **7 proved, 4 not proved**, **54.67 s wall = 256.7 s/1000 LOC**, 71.90 s work. `emit_counts` took 34.13 s and `emit_counts_out` 37.59 s; both wrappers then failed as dependencies. Even 8,115 and 5,446 successful runtime runs did not close the respective inner `count_equal` invariant steps.

Thus examples cannot replace the helper lemmas. The combined strict timeout is specifically a lemma-availability problem, which is why no further invariant search was launched and why the explicit-`use` question is recorded for Opus.
