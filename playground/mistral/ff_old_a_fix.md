# Fix: `old(x)` in `requires` generated an undeclared clone

## Symptom

A procedure with quantified `old(values)` in both `requires` and `ensures` failed its run-based checks with:

```text
it couldn't be tried: Odin says: Undeclared name: ff_old_a
```

This was reported from the counting-sort proof and narrowed in `ff_old_isolation.md`. It is a generated-run bug: the clauses were true or false independently of the missing name, but odin-prover could not test them.

## Root cause

There were two independent code-generation paths:

1. **Wrapper entry check.** `runs.odin` wrote the `requires` check into the wrapper before writing `ff_old_a := ff_clone(a)`. The clone was only needed for postconditions and body clauses, but the emitted `requires` nevertheless referred to it.
2. **Test-input generation.** `write_test` generated the same `requires` for candidate inputs but never emitted a clone. A `requires` runs before any mutation, so no clone is semantically needed there at all.

A first one-line reordering fixed the wrapper but left the test path failing at a different generated line. That intermediate failure is why the final fix covers both paths.

## Fix

- `code_of_clauses.odin:416` — in `code_of_call`, `old(x)` inside a `requires` now resolves directly to `x`. Before the procedure runs, they are the same value.
- `runs.odin:511` — `g.in_requires` is set while the wrapper's `requires` checks are generated, so they take the direct-value path.
- `runs.odin:564` — `write_test` clears stale old-value names before generating a candidate input. Its checks need no cloned values.

No verifier semantics changed: postconditions, loop invariants, and body uses of `old(x)` still clone as before. New identifiers and regression names are descriptive.

## Verification

| Check | Result |
| --- | --- |
| `ff_old_both` before fix | NOT PROVED, 2.01 s, `Undeclared name: ff_old_a` |
| `ff_old_both` after fix | **WRONG with a real counterexample**, 2.56 s; no codegen error |
| `ff_old_requires` after fix | **proved**, 479.3 ms |
| `ff_old_ensures` after fix | **WRONG with the same legitimate counterexample**, 3.07 s |
| `ff_old_both_true` normal | **proved**, 282.9 ms |
| `ff_old_both_true` strict | **proved**, 161.5 ms |
| `try.sh test/old_in_requires` | **1 proved**, 404.6 ms, strict round clean |
| `test/wrong/old_in_requires.odin` normal | **WRONG**, 1.74 s |
| `test/wrong/old_in_requires.odin` strict | **NOT PROVED**, 1.36 s |
| `playground/type_audit/check.sh /tmp/odin-prover-ffold-mistral` | **all 72 verdicts pass** |
| Full `test/` with the patched binary | 217 files, 996 procedures/lemmas: **775 proved, 207 not proved, 2 not verified, 9 found**; exit 1 because proofs remain unproved; **no `_wrong … proved`** |

The full run proves `test/old_in_requires` in **580.9 ms** and rejects `test/wrong/old_in_requires.odin` with the expected counterexample at 1.44 s. Its summary is in `HISTORY/evidence/2026-12-26-full-test-summary.md`; the raw log is archived at `playground/logs/archive/2026-12-26/logs/full-ffold-test.log`. The file/procedure totals include other tree additions since the earlier baseline, so the change in totals is not a speed or regression comparison by itself.

Regression tests added:

- `test/old_in_requires/old_in_requires.odin` — the true shape that failed before the fix.
- `test/wrong/old_in_requires.odin` — the false shape, which must stay rejected.

The true regression is the important one: before the fix odin-prover could not build its generated run; after the fix it proves normally and without examples or lemmas.

## Build and logs

Test binary:

```sh
odin build . -extra-linker-flags:"-lc++" -debug -out:/tmp/odin-prover-ffold-mistral
codesign -s - -f /tmp/odin-prover-ffold-mistral
```

Focused logs are in `ff_old_requires/`, `ff_old_ensures/`, `ff_old_both/`, `ff_old_both_true/`, `old_in_requires_try.log`, and `type_audit_ffold.log`. `./odin-prover` and `playground/mistral/odin-prover-f2` were not replaced. No commit was made.
