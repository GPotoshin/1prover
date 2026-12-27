# Feedback from Advent of Code 2026 formalisation

## What worked

- odin-prover proved the waypoint distance bound, barcode period bounds, accumulator-step contracts, and exact trace-shape lookup contracts without manual proof code.
- The counterexample for the microwave divider immediately exposed a missing zero-divisor case. The operation now needs an explicit validity precondition or a safe fallback.
- Keeping the puzzle algorithms as ordinary Odin procedures and the contracts in a separate `.odin-prover` file leaves the solver code readable while still attaching proofs to real procedures.

## What would make this workflow smoother

- **Loop invariants need a clearer authoring path.** For the square counter and waypoint total, odin-prover needs facts relating loop progress to accumulated work. The line-level `.odin-prover` anchor format was hard to map to the loop, and invalid anchors only became clear after running the verifier.
- **Bounded indexing proofs need better arithmetic propagation.** The square counter has dimensions capped at 1000 and a row-major slice length precondition, yet odin-prover still reports overflow as a possible cause for products and indices. Carrying these simple bounds into loop checks would make array algorithms easier to verify.
- **Long loop proofs need better cost controls.** The AoC package is isolated from odin-prover’s root package, but proofs over nested dynamic-array loops still ran for tens of seconds, and the Day 12 proof needed to be stopped after more than a minute. A proof budget or an early summary of unresolved bounds would make these experiments easier to steer.
- **A strings layer would help input parsing.** `core:strings` is useful for splitting puzzle input into lines and tokens, but the verified algorithm layer currently avoids it. Qualified calls such as `strings.has_suffix` fail in clauses, which also makes it harder to state contracts over parsed strings. Supporting string operations and qualified calls would let the formalised solution include parsing rather than begin after parsing.
- **The personal puzzle input is not public.** The folder uses original small check cases and algorithm functions that accept parsed values. Add the user’s own input files locally to compute their answers; do not check those inputs into a shared/public repository.

## Current status

The Odin examples pass. odin-prover proves several small contracts, including the waypoint bound, barcode period range, accumulator behavior, and room-shape masks. It still cannot establish the square counter’s multiplication/index bounds and nonnegative accumulator from the current contracts. odin-prover caught the microwave divide-by-zero edge case; the implementation now guards nonpositive divisors.
