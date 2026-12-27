# `ff_old_a` isolation — 2026-12-26

Binary: `playground/mistral/odin-prover-f2`. Each odin-prover run used a fresh `HOME`, `-all -no-cache -jobs:2 -times`, and a 30-second process-group timeout. All three packages pass:

```sh
odin check FOLDER -no-entry-point -thread-count:2
```

The first check omitted `-no-entry-point` and therefore reported only `Undefined entry point procedure 'main'`; that initial log is preserved as `ff_old_isolation_initial.log`. The complete corrected output is `ff_old_isolation.log`.

## Variants and results

All variants have the same writing loop and `invariant j <= len(a)`. They differ only in the ghost contract:

| Folder | `old(a)` in quantified `requires` | `old(a)` in quantified `ensures` | Result |
| --- | --- | --- | --- |
| `ff_old_requires` | yes | no (`ensures 0 == 0`) | **proved**, 289.5 ms; no codegen error |
| `ff_old_ensures` | no (uses `a`) | yes | **WRONG**, 2.49 s, with counterexample `a = [1,1,9223372036854775807,1,1]`, `c=[0]`, `k=1`, then `a=[0,0,0,0,0]`; no codegen error |
| `ff_old_both` | yes | yes | **NOT PROVED**, 2.01 s: `it couldn't be tried: Odin says: Undeclared name: ff_old_a` |

The `ff_old_ensures` counterexample is legitimate: the loop overwrites `a` with zeroes, so its count-preservation postcondition is false. The important diagnostic point is that this variant does **not** produce `ff_old_a`.

## Correct narrowing

The codegen bug requires the **combination** of:

1. `old(a)` under the quantified `requires` that mentions `count_equal`;
2. `old(a)` under the quantified `ensures`;
3. the writing loop/context in the repro.

It is not caused by quantified `old(a)` in `ensures` alone, and it is not caused by `old(a)` in `requires` alone. This refines item 3 of `counting_sort_modular/FEEDBACK.md` and the earlier attempt note in its `FRICTIONS.md`. The working modular proof avoids the combination by using `a`, not `old(a)`, at procedure entry in `requires`.

## Files

- `ff_old_requires/ff_old_repro.odin`
- `ff_old_ensures/ff_old_repro.odin`
- `ff_old_both/ff_old_repro.odin`
- `ff_old_isolation.log` — corrected complete commands/output
- `ff_old_isolation_initial.log` — initial missing-`-no-entry-point` check

No verifier source was edited and no claim from these diagnostic folders is integrated into `test/`.
