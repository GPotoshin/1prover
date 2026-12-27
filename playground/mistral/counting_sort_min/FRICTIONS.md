# All-hints modular counting_sort variant

Derived from `playground/mistral/counting_sort_modular` by applying every recommendation in its `hints.log`: remove the `count_into` invariant and the inner `j`/`is_sorted` invariants from both write helpers. No contract or helper lemma changed. Package and run-comment names were changed to `counting_sort_min`.

The source is 210 lines with 14 lines containing `invariant`, versus 217 and 19 in the original.

## Normal acceptance

Run under `quiet.sh`:

```sh
odin run playground/mistral/counting_sort_min -thread-count:2
ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh playground/mistral/counting_sort_min
```

Runtime printed `ok`. Normal odin-prover proved **11/11**, including both full generic public contracts. Wall was **3.93 s for 210 lines = 18.7 s/1000 LOC**, with **7.69 s** of work on two processes. `count_into` took **222.8 ms**, compared with about 31 ms when its supposedly unnecessary invariant was present. `emit_counts` took 3.94 s and `emit_counts_out` 3.32 s. Full output: `try_sh.log`.

The strict `try.sh` round printed **STOPPED after a minute**. This variant is not integrated into `test/`.

## Strict-mode diagnostics and new HOME friction

A direct strict run with the normal `HOME` completed:

```sh
playground/mistral/odin-prover-f2 playground/mistral/counting_sort_min \
  -all -no-cache -jobs:2 -without:examples,lemmas -times
```

Result: **21.73 s wall, 42.54 s work, 7 proved and 4 not proved**. The six helper lemmas and `count_into` proved; `emit_counts`, `emit_counts_out`, and both public wrappers did not. Full output: `strict_direct.log`.

The same strict flags with a fresh `HOME`, no `-times`, and a 90-second process-group timeout printed only **STOPPED after 90 seconds**, with no verdict (`strict_fresh.log`). This reproduces the `try.sh` fresh-HOME timeout in a more extreme form. The cause is not yet identified; `-no-cache` is present in both runs, so this log does not justify claiming that proof cache alone explains the difference.

## Decision

Keep this variant as evidence that fewer handwritten clauses do not automatically mean faster proofs. The balanced `counting_sort_min_fast` variant retains the `count_into` invariant and had less measured work. Neither variant is integrated while the strict `try.sh` round stops.
