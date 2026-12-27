# Conversion boundary audit

26 December 2026. This suite uses a fresh debug build of odin-prover and compiled Odin assertions for the machine-arithmetic cases.

## What is checked

[check.odin](check.odin) has 20 verdicts: eight positive controls and twelve deliberately false claims whose names end in `_wrong`.

- **Lemma and pred application:** a `Nat` lemma must not make an arbitrary `int` nonnegative; subtraction on a `Nat` can be negative; a `Zahl` lemma must not hide `int` overflow; a pred taking `Nat` must not accept `x - 1` when `x = 0` without a domain guard.
- **Stored `Nat`:** positive and negative controls cover a `Nat` field in a struct and a `Nat` element in a list, including construction from an `int` with and without a nonnegative precondition.
- **Machine arithmetic:** `u8(200) + 100` wraps to 44, not 300. The clause-level and procedure-level forms are both checked.
- **Floats:** converting `f32(0.1)` to `f64` does not produce exact real 0.1. Odin checks the inequality; odin-prover proves the positive control and does not prove the exact-value claim. The false float claim cannot be tried by the exact-real runner, which is a coverage limitation rather than a proof.
- **Transmute:** same-width `u32` to `i32` preserves bits, so `0xffff_ffff` becomes `-1`, not `1`. Odin checks the result directly.

## Results

The normal run, `-without:examples`, and `-without:examples,lemmas` each produced eight proved positive controls and twelve unproved false claims. No `_wrong` name was proved in any of the three runs. The suite is included in [../check.sh](../check.sh).

This is a focused soundness audit, not a claim that every conversion or float operation is supported.
