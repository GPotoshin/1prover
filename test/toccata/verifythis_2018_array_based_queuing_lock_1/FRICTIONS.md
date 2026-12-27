# What was in the way

Notes from porting `verifythis_2018_array_based_queuing_lock_1`, the array-based queuing lock. The ticket helpers are
proved; `step`, the state machine of the threads, is not.

- **`bounded_int` is `private { ghost bmodel }` with an invariant, and the proof of the original is `mod` arithmetic on it** (`v2 = n * q + v0`). There is no ghost state in odin-prover, so the ticket is an `int`, and `modn`/`tinc` only say `0 <= result && result < n`.
- **`%` needs a guard in the code, not a requires**: with only `requires 0 < n`, `v % n` gave `there is a division by zero`, so `modn` and `tinc` check `if n <= 0`.
- **Every pair of slices that a procedure writes needs `is_disjoint`**: odin-prover says `changing a slice without 'requires is_disjoint(state, tick)', because they may overlap, isn't supported`; `step` now has the six pairs in its requires, plus `forall i :: 0 <= tick[i] && tick[i] < n` for the ticket tables.
- **`while true` with eight invariants**: the original's main loop keeps the state machine together (`state`, `tmap`, `pass`, `next`, `current`). Only the bounds of `next` and `current` are stated here; the rest would need the invariant of a ghost model of every thread.
