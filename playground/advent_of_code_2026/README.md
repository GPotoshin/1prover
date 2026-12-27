# Advent of Code 2026 in odin-prover

This folder contains Odin solver functions, small original check cases, and `.odin-prover` contracts. The functions take parsed values so personal input files do not need to be copied into the repository.

## Solver coverage

| Day | Core solver | Approach |
| --- | --- | --- |
| 1 | `most_common_product` | Count each distinct ID and keep the three highest-frequency IDs. |
| 2 | `waypoint_distance` | Track the current color modulo the six-color cycle. |
| 3 | `count_squares` | Enumerate each top-left corner and positive side length, checking four corners. |
| 4 | `minimum_barcode_period` | Find the shortest period whose aligned known characters agree. |
| 5 | `microwave_reachable_sum` | Breadth-first expansion of distinct numeric states for at most three button presses. |
| 6 | `graph_center` | Floyd–Warshall distances, then choose the vertex with minimum eccentricity. |
| 7 | `resolve_target_coordinate` | Repeatedly resolve anchors, offsets, and midpoint constraints until the target is known. |
| 8 | `expand_password` | Apply each reverse-copy extension step until the requested range exists. |
| 9 | `repair_trace_cost` | Propagate forced pipe shapes from boundaries, obstacles, and known neighbors, then score determined traces. |
| 10 | `assignment_min_cost` | Subset dynamic programming for the minimum robot-to-shelter matching cost. |
| 11 | `run_accumulator` | Interpret the two accumulator operations and their optional comparisons. |
| 12 | `day12_expanded_crossing` | Compose all-pairs distances between four room doorways for each recursive level, avoiding materialising the enormous expanded grid. |

The public pages are [days 1–4](https://adventofcode.com/2026/day/1), [days 5–8](https://adventofcode.com/2026/day/5), and [days 9–12](https://adventofcode.com/2026/day/9). Only their first prompt is available without completing it while signed in. Personal puzzle inputs are account-specific and are not included here.

## Running the local checks

```sh
odin run playground/advent_of_code_2026
./odin-prover playground/advent_of_code_2026/proofs.odin-prover -no-cache
```

The Odin check program uses short, original data cases, including a small connected grid, a short repeated pattern, and a 3×3 trace loop. It does not contain anyone’s private AoC input.

## Proof status

odin-prover proves selected contracts in `proofs.odin-prover`, including waypoint-distance bounds, shortest barcode-period bounds, accumulator-step behavior, selected microwave operations, pipe-shape masks, graph-center output bounds, and coordinate-result shape. A targeted follow-up also proved the Day 8 expansion result length. `count_squares` and the Day 5 reachable-state sum still need loop invariants. The Day 12 contract run was stopped after odin-prover spent over a minute on repeated dynamic-array bounds checks. See [FRICTIONS.md](FRICTIONS.md) for details. Other solver functions have contracts but remain unproved, or are only checked by the Odin example runner.

See [FEEDBACK.md](FEEDBACK.md) for workflow frictions and [FRICTIONS.md](FRICTIONS.md) for concrete verifier output.
