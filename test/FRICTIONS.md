# Loose Odin examples

## Recheck on 29 December 2026

Both `max` procedures now prove their own contracts. The one in `test.odin` returns an input at least as large as both arguments. The reporting regression in `playground/opus_codex/review/check_reporting.py` reproduces the old false claim.

## Recheck on 28 December 2026

`twoSum` now searches a map of earlier indices for the machine-integer complement. This preserves the wraparound semantics of the original contract and proves that the two returned indices are ordered and in bounds. The old sorting helper `pair_less` is no longer needed. Native tests include both signed endpoints. The separate `max` counterexample remains reproducible.

## Counterexamples from the earlier 28 December sweep

- In `test.odin`, `max` promises that the larger value always equals the first argument. With `a = -1` and `b = 0`, the result is 0. The separate `max.odin` declares a different contract with the same procedure name. Both must appear in the report.
- In `two_sum.odin`, `twoSum` accepts `[min(int), min(int), 0]` and target 0 because the first two elements add to zero under machine wraparound. It returns `[0, 0]`, violating the distinct-index requirement. A mathematical two-pointer proof needs bounds on the sums used to order the search, or code that compares them in a wider type.
