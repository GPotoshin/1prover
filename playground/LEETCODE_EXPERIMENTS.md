# LeetCode Experiments Log

All runs used `playground/odin-prover_head -no-cache` on a Mac (4 processes by default) unless noted. Wall-clock times are from the summary line when run on isolated package directories; otherwise per-theorem work times are noted.

## Results Summary

| LC # | Problem | File | Manual invariants? | Result | Time (work / wall) | Notes |
|---|---|---|---|---|---|---|
| 1 | Two Sum (`map[int]int`) | `lc001_two_sum_map.odin` | Yes (3) | **proved** | 55.8 ms | Brand-new `maps.odin` worked first try once quantifier var was typed `x: int`. |
| 3 | Longest Substring Without Repeating Chars | `isolated/lc003_inv/` | Yes (9) | **UNKNOWN** | 51.98 s / 14.13 s | 4-level quantifier alternation (`forall l :: !all_distinct(s, l, i)`) stalled Z3. |
| 11 | Container With Most Water | `isolated/lc011_inv/` | Yes (4) | **proved** | 9.13 s / 4.22 s | Full greedy two-pointer optimality with nonlinear `area(h, i, j)`! Initially failed until `len(height) <= 1_000_000_000` was added (legit overflow catch). |
| 20 | Valid Parentheses | `isolated/lc020/` | No | **UNKNOWN** | 3.47 s / 2.26 s | Recursive CFG-style `is_valid_range` spec on `[dynamic]u8` stack; needs stack-to-range invariant. |
| 26 | Remove Duplicates from Sorted Array | `lc026_remove_duplicates_inv.odin` | Yes (6) | **UNKNOWN** | **197.90 s** work | Nested `forall`/`exists` with `old(nums[j])` caused severe timeout blowup. |
| 34 | Find First & Last Position (`lower_bound`, `upper_bound`, `search_range`) | `lc034_search_range.odin` | **No** | **proved (3/3)** | 342.5 ms / 140.3 ms | All 3 proved automatically with zero invariants! |
| 35 | Search Insert Position | `lc035_search_insert.odin` | **No** | **proved** | 172.1 ms | Fully automatic with zero invariants! |
| 42 | Trapping Rain Water | `isolated/lc042/` | No | **CRASH** | 0.0 ms | `frames.odin:100:58` bounds-check crash (`2 is out of range 0..<2`). |
| 53 | Maximum Subarray (Kadane's) | `isolated/lc053_inv/` | Yes (7) | **proved** | 1.65 s / 829.8 ms | Full optimality vs recursive `range_sum(a, l, r)` in `Zahl`! |
| 69 | Sqrt(x) | `lc069_sqrt_inv.odin` | Yes (5) | **proved** | 1.42 s | Nonlinear `Zahl(result)^2 <= Zahl(x) < (Zahl(result)+1)^2`. |
| 75 | Sort Colors (Dutch National Flag) | `lc075_sort_colors_inv.odin` | Yes (6) | **proved** | 107.5 ms | `is_sorted(nums)` + `is_permutation(nums, old(nums))`. |
| 104 | Maximum Depth of Binary Tree | `isolated/lc_rec/` | No (recursive) | **proved** | fast | Pointer struct `^Node` with recursive `tree_depth` & `tree_size` preds. |
| 121 | Best Time to Buy and Sell Stock | `lc121_buy_sell_stock_inv.odin` | Yes (6) | **proved** | 52.1 ms | Full `forall` optimality + `exists` witness. |
| 136 | Single Number (XOR loop) | `isolated/lc_bit2/` | No (smoke spec) | **proved** | <45 ms | Required `u64` and `acc = acc ~ x` (`~=` unsupported). |
| 191 | Number of 1 Bits (`count_ones`) | `isolated/lc_bit2/` | Yes (1 + `decreases`) | **UNKNOWN** | 45.67 s / 16.56 s | First failed because `decreases x` rejects `u64`; with `decreases int(intrinsics.count_ones(x))` Z3 didn't know `count_ones(x & (x-1)) == count_ones(x) - 1`. |
| 198 | House Robber (DP) | `isolated/lc198_inv/` | Yes (5) | **proved** | 181.8 ms / 298.2 ms | Matches recursive `opt(nums, len(nums))` exactly. |
| 231 | Power of Two | `isolated/lc_bit2/` | No | **proved** | 45.7 ms | Proved `result == (n > 0 && exists k in 0..<64 :: n == (u64(1) << u64(k)))`! Required `u64` (`int` bitwise `&` unsupported). |
| 283 | Move Zeroes | `isolated/lc283_inv/` | Yes (4) | **proved** | 107.9 ms / 192.5 ms | `is_permutation` + zero-partition postcondition. |
| 509 / 70 | Climbing Stairs / Fib (`climb_stairs_fib`, `fib_rec`) | `isolated/lc_rec/` | Yes / No | **UNKNOWN** | 69.84 s / 24.24 s | Missing exponential bound lemma `fib_spec(n) <= max(int)`; odin-prover accurately flagged possible overflow in `a + b` and `fib_rec(n-1) + fib_rec(n-2)`. |

## Without-invariant baseline

Running the algorithms *without* manual invariants (`-inferred`) showed a clear boundary:

- **Fully automatic:** Binary search (`search_insert`, `lower_bound`, `upper_bound`, `search_range`), simple single-pass scans (per `REPORT.md`), and recursion on trees (`max_depth`).
- **Almost there (needs 1–2 missing invariants):**
  - `lc069_sqrt.odin` (11.04 s): inferred `result >= 0`, `Zahl(result)^2 <= Zahl(x)`, `ans <= lo`, `ans <= hi`, and cutoff facts, missing only the upper bound on `hi`.
  - `lc121_buy_sell_stock.odin` (4.51 s): inferred `min_price` and `best` monotonicity and partial cutoffs, missing only the witness invariants.
  - `lc075_sort_colors.odin` (1.66 s): inferred `is_permutation(nums, old(nums))`, `is_sorted(nums), up to lo`, element bounds, and `lo <= mid`, missing only the 3-way partition predicates (`nums[k] == 0 / 1 / 2`).
  - `lc283_move_zeroes.odin` (497 ms): missing the `0..<w` non-zero / `w..<r` zero partition.
  - `lc026_remove_duplicates.odin` (23.92 s): inferred `nums is unchanged from r` and `w <= r`.
  - `lc003_longest_substring.odin` (25.66 s), `lc011_container_water.odin` (15.07 s), `lc053_max_subarray.odin` (36.29 s), `lc198_house_robber.odin` (1.64 s).

## Buggy Suite (`isolated/lc_buggy/`) — Prover (`-run`) vs Fuzzer (`-try`)

| Procedure | Actual bug | Prover (`-run`) | Fuzzer (`-try`, 603.7 ms) |
|---|---|---|---|
| `buggy_bsearch_overflow` | `(lo + hi) / 2` | **proved** (valid under `len <= 2^60`!) | 20,000 runs, nothing breaks (reported as `not verified`!) |
| `buggy_search_insert` | `hi = len(nums) - 1` | **WRONG**, `nums = [-1], target = 0 -> 0` (**`real Odin does the same`**) | **WRONG**, `nums = [0], target = 1 -> 0` |
| `buggy_sqrt_overflow` | `mid * mid <= x` | **NOT PROVED**, overflow hint (`x between -1e9 and 1e9`), plus `x = 17` false overflow/invariant note | **WRONG**, `x = 4611686018427387903`, `mid * mid` overflows to `0`! |
| `buggy_max_profit_empty` | Missing `len(prices) == 0` check | **WRONG**, `prices = []` (**`real Odin stops there too`**) | **WRONG**, `Bounds check failed` with `prices = []` (line `:0`!) |
| `buggy_sort_colors` | Extra `mid += 1` in `case 2` | **WRONG** on invariants (`nums = [2]`, `[2, 0, 2]`), but said *"no run with up to 3 rounds breaks an ensures"* | **WRONG** on invariants *and* `ensures is_sorted(nums)` (`[2, 1, 0, 0, 0, 0]`)! |
| `buggy_max_subarray_neg` | `best = 0` with weak spec `exists k :: nums[k] <= result` | **proved** (spec too weak — expected) | 20,000 runs, nothing breaks (reported as `not verified`!) |
| `weak_spec_example` | Spec allows anything `>= 0` | **proved** (spec too weak — expected) | 20,000 runs, nothing breaks (reported as `not verified`!) |

The synergy between `-try` and the prover is fantastic — `-try` caught `buggy_sqrt_overflow` and the postcondition failure in `buggy_sort_colors` in 0.6 s while the prover confirmed `buggy_search_insert` and `buggy_max_profit_empty` in real Odin!
