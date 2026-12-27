# odin-prover Playground Review — Executive Summary

Tested on 2026-12-25 using both the existing `./odin-prover` binary (built `Dec 25 02:50`) and a fresh build of the uncommitted working tree in `playground/odin-prover_head` (built `Dec 25 20:54`, which includes the new `-try` and `-log-runs` flags and `maps.odin`). No files outside `playground/` were modified.

## Reports in this folder

- [LEETCODE_EXPERIMENTS.md](LEETCODE_EXPERIMENTS.md) — Every LeetCode problem we tried (15+ problems across binary search, two pointers, sliding window, DP, greedy, hash maps, trees, bitwise ops, and 7 deliberate bugs), with exact specs, timings, and outcomes.
- [BUGS_AND_FRICTION.md](BUGS_AND_FRICTION.md) — Actionable list of crashes, bugs, misleading diagnostics, compiler warnings, and CLI/UX friction with minimal repro commands and source file pointers.
- [ARCHITECTURE_REMARKS.md](ARCHITECTURE_REMARKS.md) — Constructive remarks comparing odin-prover's design to Why3, Dafny, Verus, and GNATprove: what works remarkably well, where the abstractions leak, and concrete architectural suggestions.

## What genuinely impressed us

1. **Zero-invariant verification is strong on bread-and-butter algorithms.** `search_insert` (LC 35), `lower_bound`, `upper_bound`, and `search_range` (LC 34) all proved completely automatically with **zero manual invariants** in ~140–172 ms.
2. **Hard algorithms prove cleanly with natural invariants.** `two_sum_map` (LC 1 using the brand-new `map[int]int`!) proved in **55.8 ms**; `max_profit` (LC 121) in **52.1 ms**; `sort_colors` (LC 75) in **107.5 ms**; `move_zeroes` (LC 283) in **107.9 ms**; `rob` (LC 198) in **181.8 ms**; `max_subarray` (LC 53, full Kadane optimality vs recursive `range_sum`) in **829.8 ms**; `my_sqrt` (LC 69, nonlinear `Zahl` postcondition) in **1.42 s**; `max_area` (LC 11, greedy two-pointer optimality) in **4.22 s**; `max_depth` (LC 104, recursive pointer tree) on the first try; and `is_power_of_two_u64` (LC 231, with `exists k in 0..<64 :: n == (u64(1) << u64(k))`) in **45.7 ms**.
3. **Real-Odin counterexample checking (`-run`) and fuzzing (`-try`) are killer features.** `-run` confirmed `real Odin does the same` / `real Odin stops there too` on our buggy LeetCode suite. `-try` found 4/6 real bugs in **603 ms**, while proving why formal verification still matters (`buggy_bsearch_overflow` passed 20,000 random runs).
4. **The tooling ecosystem (`-ask`, `-hints`, `-mutate`, `-stable`, `-json`) feels like a mature verifier.** `-hints` spotted all 7 redundant clauses in `lc034_tools`, `-mutate` caught 10/11 mutations (missing only the equivalent `/ 3` mutation), `-ask` answered line queries instantaneously, and `-json` emitted spotless structured output.
5. **Process isolation saved us from crashing the whole CLI.** Even when `frames.odin:100:58` hit a bounds-check failure, odin-prover caught it cleanly and reported `odin-prover or Z3 crashed`.

## Top 5 priorities to fix next

1. **Deterministic SIGSEGV (`EXIT=139`) in `-assumptions`** whenever at least one `requires` clause is found needless (5-line repro in `playground/isolated/two_req/p.odin`). Affects both `./odin-prover` and `playground/odin-prover_head`, even with `-jobs:1`.
2. **Collision between `has_maps_in_code()` (`types.odin:460`) and recursive `pred` slice rewriting (`definitions.odin:87`).** Any Odin package that uses `map[int]T` anywhere breaks *all* recursive `pred(s: []T)` definitions in that package (and `wrong_type` at `definitions.odin:172` omits `"map[int]"`, printing `'a: int'` instead).
3. **Bounds-check crash in `frames.odin:100:58`** (`node.children[frame.limit]`) when a recursive pred uses `len(h)` (synthetic length parameter appended by `definitions.odin:92-93`) and is called from another pred with the un-expanded AST arity (repro: `playground/isolated/lc042`).
4. **Two dangling stack-pointer compiler warnings in `runs.odin` (`891:2`, `1057:3`)** and `-try` reporting passing procedures (20,000 runs, 0 failures) as `not verified` / exit 1 (plus `:0` line number on bounds failures).
5. **Diagnostic accuracy on counterexamples & inferred invariants.** odin-prover frequently prints `it would be right if nothing overflowed` or `there are numbers near the limits of int: what a clause calculates overflows` even when *no* arithmetic overflows (e.g., `my_sqrt` at `x = 17, ans = 2`, `remove_duplicates`, `ask` on `lo > 0`). Also `clean the cache` took **99.4 ms** out of **116.4 ms** total on a 29-line file.

## Reproducing our runs

- All standalone package repros live under `playground/isolated/<name>/`.
- Note: the root `playground/*.odin` files have different `package` names in the same directory; we intentionally kept them alongside `playground/isolated/` to document what happens when someone runs `odin-prover playground/lc053_max_subarray.odin` directly (odin-prover loads the whole directory regardless of mixed package declarations).
- Note: `playground/odin-prover_head` and `playground/odin-prover_dbg` were built from the working tree without modifying anything outside `playground/`. You can delete them whenever you want.
