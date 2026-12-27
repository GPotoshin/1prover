# odin-prover for Codeforces — Evaluation Report

Tested on 2026-12-26 using `./odin-prover -no-cache` on standalone packages under `playground/cf/`. All work was done strictly inside `playground/`.

## Executive Summary

odin-prover is **surprisingly effective as a pre-submission bug catcher and specification prover** for Codeforces Div. 2 A–C problems, especially when combining SMT verification with `-try` fuzzing:

1. **Bug-finding (`-run` + `-try`) is immediately practical for contests.** On a 6-problem buggy Codeforces suite (`playground/cf/buggy_cf/solution.odin`), odin-prover caught **5 out of 6** classic WA/overflow bugs with exact minimal counterexamples in seconds:
   - `CF 4A` (`w % 2 == 0` forgetting `w > 2`): caught `w = 2`.
   - `CF 1A` (`i32` overflow on `rows * cols`): caught `n = 1000000000, m = 1000000000, a = 1 -> -1486618624`.
   - `CF 1352C` (off-by-one `k + k / (n - 1)`): caught `n = 2, k = 1 -> 2`.
   - `CF 489C` (forgetting `m = 1, s = 0` edge case): caught `m = 1, s = 0 -> false`.
   - `CF 433B` (`i32` prefix sum overflow): caught `v = [10^9, 10^9, 10^9] -> -1294967296`.
2. **Math, greedy, DP, and binary-search-on-answer proofs are fast and clean.** `CF 4A` (145 ms), `CF 158B` (82 ms), `CF 1A` (1.94 s work / 560 ms wall), `CF 1352C` binary search, `CF 455A` Boredom DP (165 ms), `CF 166E` Tetrahedron modular DP (39.4 ms), `CF 489B` BerSU Ball (81.7 ms, **and proved with 0 manual invariants**), `CF 433B` prefix sums (9.83 s work / 5.33 s wall), and `CF 489C` largest/smallest digit construction (56.2 ms wall) all proved cleanly.
3. **Where odin-prover struggles for Codeforces:**
   - **Nested loops with recursive `pred` specs** (`CF 279B` Books sliding window): both full optimality and validity timed out / stopped after heavy Z3 work (27 min on `cf279b_valid`).
   - **Non-linear `%` + `/` identities** (`CF 1352C` closed-form `k + (k - 1) / (n - 1)`): Z3 couldn't prove `(k + (k - 1) / (n - 1)) % n != 0` without a helper lemma, though `-try` confirmed 20,000 runs passed.
   - **`map[int]int` + recursive `pred` on slices, and mutating existing map keys** (`CF 4C` Registration System): combining `map[int]int` with recursive slice `pred` hung (>45 s), and even without the recursive `pred`, updating `counts[id] = c + 1` in the `if c, ok := counts[id]; ok` branch failed to preserve `counts[x] >= 1` (`14.52 s` work).
   - **Uniform random fuzzing in `-try`** rarely hits tight constraint corners like `t < a[r]` when `t` ranges up to `10^9` and `a[k] <= 10^4` (`buggy_books_if_not_for` survived 20,000 random runs).

---

## Results Table

### Correct Solutions

| CF # | Problem (Rating) | Paradigm | Manual invariants? | Result | Time (work / wall) | Notes |
|---|---|---|---|---|---|---|
| 4A | Watermelon (800) | Math / Parity | No | **proved** | 145.4 ms / 151.8 ms | Exact `exists a, b` spec. |
| 1A | Theatre Square (1000) | Math / `Zahl` | No | **proved** | 1.94 s / 560.1 ms | Exact `Zahl` ceiling-product spec. |
| 158B | Taxi (1100) | Greedy / Counting | No | **proved** | 82.0 ms / 86.5 ms | Proves `4 * result >= total` & tightness. |
| 1352C | K-th Not Divisible (1200) | Binary Search | Yes (3) | **proved** | fast | Proved in same run as math variant. |
| 1352C | K-th Not Divisible (1200) | Closed-form Math | No | **not proved** | 22.56 s | `result - result / n == k` proved; `result % n != 0` unknown (20k runs ok). |
| 433B | Kuriyama Mirai's Stones (1200) | Prefix Sums (`Zahl`) | Yes (4) | **proved** | 9.83 s / 5.33 s | Full `range_sum` match for all `[l, r]`. |
| 489B | BerSU Ball (1200) | Two Pointers | Yes (3) / **No** | **proved** | 81.7 ms / 60.8 ms | Also **proved with 0 invariants** via `-inferred`! |
| 489C | Given Length & Sum of Digits (1400) | Constructive Greedy | Yes | **proved (2/2)** | 140.4 ms / 56.2 ms | Caught our own `rem <= 9 * i` bug at `m=1, s=2` first! `-hints` spotted 7 redundant clauses. |
| 455A | Boredom (1500) | 1D DP (`Zahl`) | Yes (5) | **proved** | 165.3 ms / 93.9 ms | Matches recursive `opt_boredom` exactly. |
| 166E | Tetrahedron (1500) | Modular DP (mutual rec.) | Yes (5) | **proved** | 39.4 ms / 37.4 ms | Mutual recursion `paths_d` / `paths_abc` needed `decreases n`. |
| 4C | Registration System (1300) | `map[int]int` | Yes | **not proved / hang** | >45 s (w/ pred), 14.52 s (no pred) | Updating existing map key `counts[id] = c + 1` broke `counts[x] >= 1` preservation. |
| 279B | Books (1400) | Two Pointers / Sliding Window | Yes | **timeout / stopped** | >2 min / 27m21s | Nested `for sum > t` + recursive `range_sum` blew up Z3. |

### Zero-Invariant Baseline (`-inferred` on `cf_zero_inv`)

Running 5 loop problems with **zero manual invariants** (`playground/cf/cf_zero_inv/solution.odin`, 17.57 s wall / 55.57 s work):
- **Proved automatically (1/5):** `bersu_ball` (inferred all 5 invariants linking `result`, `i`, `j`, `len(a)`, `len(b)`).
- **Not proved (4/5):** `kth_not_divisible_bsearch`, `build_prefix_sums`, `boredom_dp`, `tetrahedron` — each needed 1–3 induction invariants (e.g., `d == paths_d(i)`), though `-try` ran ~20,000 tests on each with 0 failures.

### Buggy Codeforces Suite (`playground/cf/buggy_cf/solution.odin`)

| Procedure | Realistic CF Bug | Prover (`-no-cache`) | Fuzzer (`-try`) | Counterexample Found |
|---|---|---|---|---|
| `buggy_watermelon` | Forgot `w > 2` | **WRONG** | **WRONG** | `w = 2 -> true` |
| `buggy_theatre_square_i32` | 32-bit `i32` overflow | **WRONG** | **WRONG** | `n=10^9, m=10^9, a=1 -> -1486618624` |
| `buggy_kth_not_divisible` | `k + k / (n - 1)` off-by-one | **WRONG** | **WRONG** | `n = 2, k = 1 -> 2` |
| `buggy_digits_possible` | Forgot `m = 1, s = 0` | **WRONG** | **WRONG** | `m = 1, s = 0 -> false` |
| `buggy_prefix_sum_i32` | 32-bit `i32` prefix overflow | **WRONG** | **WRONG** | `v = [10^9, 10^9, 10^9] -> [..., -1294967296]` |
| `buggy_books_if_not_for` | `if sum > t` instead of `for` | **not proved** (110.5 s) | **not proved** (20k runs ok) | Missed due to uniform `t in 1..10^9` |

---

## Practical Takeaways for Competitive Programming

1. **Best use case:** Writing a quick `@Verif` contract for constraints (`1 <= n <= 10^9`), overflow-free `Zahl` postconditions, and edge cases (`n=1, s=0, m=1`), then running `odin-prover` (or `odin-prover -try` for instant feedback). It catches 32-bit overflow, off-by-one division, and boundary-case WAs in <1 s.
2. **Strengths:** `Zahl` arbitrary-precision arithmetic makes overflow reasoning effortless; `decreases` on mutually recursive `pred`s works great for DP specs; `-hints` cleanly trims redundant loop invariants.
3. **Friction points observed:**
   - Range syntax is `..=` (not `..<=`), and `pred` uses Odin-style `name :: pred(...) -> T { expr }`.
   - Mutual recursion in `pred` requires explicit `decreases` on each `pred`.
   - Nested loops with recursive slice `pred`s (`range_sum`) can cause very long Z3 runs; flattening or avoiding recursive `pred` inside inner loops is essential.
   - `map[int]int` key-update preservation (`counts[id] = c + 1`) and `map` + recursive slice `pred` interaction still need work.
