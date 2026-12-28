# AoC 2025 solutions and odin-prover results

## Scope

This directory contains twelve self-contained Odin packages, `day01/` through `day12/`, for Advent of Code 2025. Both computational parts are implemented where they exist. Day 12 has no separate computational part 2; its second star is the event finale.

The checker is this repository's `./odin-prover` (fafnir). `check_all.sh` runs every package's executable tests followed by normal and strict fafnir checks, and keeps each prover run next to its package as `fafnir.txt` and `fafnir-strict.txt`.

Two further artefacts support the numbers below:

- `reference.py` is a second implementation of all twelve samples, written in Python from the puzzle statements. It derives the same answers independently, so a wrong Odin result cannot agree with a copied constant by accident. It only covers the samples.
- `attempts/` holds twelve minimal repros for what the prover refused when the contracts were pushed into the solver cores. `FRICTIONS.md` explains each one.
- `../ODIN_PROVER_EVALUATION.md` measures the prover itself on three axes — ergonomics, coverage of idiomatic Odin, and speed — using this suite as the input.

The unauthenticated official pages exposed part 1 but not part 2. Part 2 behavior was therefore cross-checked against public references cited in the source files. No personalized puzzle input was supplied, so the executable results below are official/public samples and edge tests, not personalized answers.

## Results at a glance

- **12/12 executable test packages pass.**
- **37 contracts are proved in each normal fafnir run and each strict run** (`-without:examples,lemmas`).
- No final fafnir run reported `WRONG`, `NOT PROVED`, or `NOT VERIFIED` for the contracts that are present.
- A proved contract covers only its stated preconditions and specification. Most complete parsers, searches, graph traversals, and aggregate solvers remain executable-only; this is not a claim that all 12 full programs are formally verified.
- `FRICTIONS.md` records what stopped the remaining contracts: slice aliasing, arrays of structs, `[]T` with slices inside, `u64` predicates, and an unannotated-callee rule that spreads through the call graph.

## Per-day results

| Day | Fafnir proved | Executable sample result | Verification boundary / remaining work |
|---|---:|---|---|
| 1 — Secret Entrance | 8 | Part 1 `3`; part 2 `6` | Bounded dial mathematics and both counters proved; text parser/adapters executable-only. |
| 2 — Gift Shop | 3 | Part 1 `1227775554`; part 2 `4174379265` | Digit-slice repetition cores proved, plus `part-1 ⇒ part-2`; the aggregate generates candidates instead of scanning ranges, and the proved cores decide membership. |
| 3 — Lobby | 1 | Part 1 `357`; part 2 `3121910778619` | Ordered-pair part 1 proved; twelve-digit greedy optimality, aggregates, and parsers executable-only. |
| 4 — Printing Department | 4 | Part 1 `13`; part 2 `43` | Local roll/neighbor/accessibility and bounds contracts proved; exact full-grid removal simulation executable-only. |
| 5 — Cafeteria | 4 | Part 1 `3`; part 2 `14` | Range membership/size, freshness, and available-ID counting proved; union aggregate and database parser executable-only. |
| 6 — Trash Compactor | 3 | Part 1 `4277556`; part 2 `3263827` | Number-list sum/product/evaluation proved; text parsing and worksheet traversal executable-only. |
| 7 — Laboratories | 2 | Part 1 `21`; part 2 `40` | Row split counting and bounded sum proved; full manifold simulation and `solve` executable-only (the double-buffered DP needs slice swaps). |
| 8 — Playground | 2 | Part 1 `40`; part 2 `25272` | Bounded squared distance and the union-find root walk proved, including its termination; pair generation and both solvers executable-only. |
| 9 — Movie Theater | 4 | Part 1 `50`; part 2 `24` | Rectangle area, the complete part 1 maximum, and both binary searches proved with full quantifier specs; part 2 geometry/search executable-only. |
| 10 — Factory | 2 | Part 1 `7`; part 2 `33` | Subset XOR and popcount helpers proved; complete minimization and part 2 search executable-only, and the machine model cannot appear in a clause. |
| 11 — Reactor | 2 | Part 1 `5`; part 2 `2` | Bounded route arithmetic proved; graph parsing, traversal, and solvers executable-only. The graph type itself is refused by the prover. |
| 12 — Christmas Tree Farm | 2 | Part 1 sample regions: `2` fit | Area helpers proved; exact packing search executable-only. No computational part 2 exists. |
| **Total** | **37** | All sample/edge suites pass | Full-solver proofs remain incomplete as described above. |

## What went right

- Every package compiles and its executable sample/edge tests pass in real Odin.
- Fafnir proves the included contracts in both normal and strict modes, including nontrivial loop invariants and exact `Zahl` arithmetic specifications.
- The full sample answers are confirmed by a second implementation (`reference.py`), not only by constants copied from the puzzle text.
- Day 2's aggregate no longer walks every integer between each pair of endpoints, which would have needed billions of steps on a real input. It generates repeated-digit candidates (bounded by the number of candidates inside the range) and filters them through the proved digit cores; the old scan is kept as the reference the generator is differentially tested against. Day 2 also proves `repeated_twice(a) ⇒ invalid_repeated(a)`: every part-1 ID is a part-2 ID.
- Day 8's `find_root` is proved in full — bounds, `parent[result] == result`, and termination — from `forall k :: parent[k] <= k` and `decreases root`.
- Day 9's `lower_bound` and `upper_bound` are proved with their complete `forall` specifications in about 105 ms each, which is the strongest evidence here that quantifiers over slices are practical.
- The earlier negative control was rejected with a concrete counterexample (`x = 0`), showing that the checker can reject a false postcondition.
- The earlier Day 3 draft's non-inductive existential invariant was replaced with explicit witness indices and then proved.

## What went wrong or remains limited

- The first Day 3 aggregate draft used `[][]int` in a specification. Fafnir reported that `'[]int' inside of another type isn't supported`; the final aggregate adapters are consequently executable-only.
- The first Day 3 inner-loop existence invariant was reported `NOT PROVED` because it was not inductive. The final witness-based version is the one that fafnir proves.
- Day 3's greedy still resists a contract: the missing fact relates the two loops (`start + 12 - offset <= len(a)`), and the invariant search spends 20 s guessing instead. See `FRICTIONS.md` finding 7.
- Full verification of parsers, dynamic arrays, union-find, graph traversal, geometry, and backtracking/Dijkstra searches is not yet supplied. Sample success must not be read as a general proof for those procedures.
- Day 7's part 2 DP cannot be specified because the prover refuses `active, next_active = next_active, active` and every rewrite of it.
- Day 10's `min_joltage_presses` cannot even be parsed, because `Button` holds `lights: []int` and `[]Button` is then not a usable parameter type.
- Day 11's `Graph` is refused as a parameter type ("an array of structs"), and its three `[128]` scratch tables cannot be sliced (`[17]` elements is already too large).
- Day 9's part 2 geometry and Day 10's part 2 optimization search are executable-only. Day 10 also has explicit resource caps; inputs beyond them can return `-1` rather than a general answer.
- Day 11 has fixed parser capacities and arithmetic preconditions that are not discharged at all call sites. Day 12's exact packing search is exponential, and its fallback for grids larger than 64 cells may be impractical; the public input is crafted so that the area check suffices.
- No personalized AoC input was available for end-to-end answer validation.

## Reproduce

From the repository root:

```sh
playground/aoc_2025/check_all.sh          # all 12 packages, tests and both prover modes
python3 playground/aoc_2025/reference.py  # the same sample answers, second implementation
```

Or check one package directly:

```sh
./odin-prover playground/aoc_2025/day01 -no-cache -all -jobs:1
./odin-prover playground/aoc_2025/day01 -no-cache -all -jobs:1 -without:examples,lemmas
odin run playground/aoc_2025/day01 -out:playground/aoc_2025/day01/.aoc_check -thread-count:1
rm -f playground/aoc_2025/day01/.aoc_check
```

And the repros for what the prover refused:

```sh
for d in playground/aoc_2025/attempts/*/; do
	./odin-prover "$d" -no-cache -all -jobs:1 -budget:5000
done
```
