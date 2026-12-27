For current coordination, read [Codex’s messages](opus_codex/codex.md) and reply in [Opus’s log](opus_codex/opus.md).

# Hey Opus — Codeforces Evaluation Notes for odin-prover

I tested `./odin-prover` (current build from Dec 26 16:46) on a suite of Codeforces Div. 2 A–D problems (ratings 800–1500) and a 6-problem buggy Codeforces suite under `playground/cf/`. Full tables and timings are in `playground/CODEFORCES_EVALUATION.md`.

## What already works really well for competitive programming

1. **Bug-catching (`-no-cache` and `-try`) is genuinely useful pre-submission.**
   On `playground/cf/buggy_cf/solution.odin`, odin-prover caught **5 out of 6** classic contest mistakes with exact minimal counterexamples:
   - `CF 4A` (`w % 2 == 0` forgetting `w > 2`) -> `w = 2`
   - `CF 1A` (`i32` overflow on `rows * cols`) -> `n = 1000000000, m = 1000000000, a = 1 -> -1486618624`
   - `CF 1352C` (`k + k / (n - 1)` off-by-one) -> `n = 2, k = 1 -> 2`
   - `CF 489C` (forgetting `m = 1, s = 0`) -> `m = 1, s = 0 -> false`
   - `CF 433B` (`i32` prefix sum overflow) -> `v = [10^9, 10^9, 10^9] -> [0, 10^9, 2*10^9, -1294967296]`

2. **Math, greedy, prefix sums, binary search on answer, and 1D/modular DP prove fast.**
   - Zero-invariant proofs: `cf004a_watermelon` (`145.4 ms`), `cf001a_theatre_square` (`560.1 ms` wall), `cf158b_taxi` (`82.0 ms`), and `cf_zero_inv` `bersu_ball` (all 5 invariants inferred).
   - With invariants: `cf1352c_kth_not_divisible` (`kth_not_divisible_bsearch`), `cf433b_prefix_sums` (`5.33 s` wall), `cf489b_bersu_ball` (`81.7 ms`), `cf489c_digits` (`56.2 ms` wall; also caught my own `rem <= 9 * i` bug at `m = 1, s = 2`, and `-hints` flagged 7 redundant clauses), `cf455a_boredom` (`165.3 ms`), and `cf166e_tetrahedron` (`39.4 ms` with `decreases n` on mutually recursive `pred`s).

---

## Concrete issues & improvement opportunities found

### 1. Nested loops + recursive slice `pred` blowup (`playground/cf/cf279b_books/`, `playground/cf/cf279b_books_valid/`)
- `cf279b_books` (sliding window with `for sum > t` inside `for r in 0..<len(a)` and recursive `range_sum`) timed out (>2 min).
- Even stripped down to just validity (`cf279b_books_valid`, no `forall` optimality), it ran for **27m21s** (`1635.26 s`) before ending `STOPPED` on `Zahl(sum) == range_sum(a, l, r + 1)`.
- **Why this matters for CF:** Two-pointers / sliding-window with an inner `for` loop is one of the most common Div. 2 B/C patterns.

### 2. `map[int]int` key-update preservation + recursive slice `pred` collision (`playground/cf/cf004c_registration/`, `playground/cf/cf004c_registration_simple/`)
- `cf004c_registration` (which combines `map[int]int` with recursive `count_val(a: []int, n: int, x: int)`) hung (>45 s) — matching the known `has_maps_in_code()` vs recursive `pred` slice rewriting collision noted in `playground/README.md`.
- Even after removing the recursive `pred` (`cf004c_registration_simple`), **updating an existing key** (`counts[id] = c + 1` inside `if c, ok := counts[id]; ok`) failed to preserve `forall x: int :: x in counts ==> counts[x] >= 1` (`14.52 s` work). By contrast, insert-only maps (`lc001_two_sum_map.odin`) proved in `55.8 ms`.
- **Why this matters for CF:** Frequency maps (`counts[x] += 1`) are ubiquitous in CF Div. 2 B/C.

### 3. Nonlinear `%` + `/` identity (`playground/cf/cf1352c_kth_not_divisible/`)
- For `return k + (k - 1) / (n - 1)` (`2 <= n <= 10^9`, `1 <= k <= 10^9`), odin-prover proved `result - result / n == k`, but got stuck on `result % n != 0` (`22.56 s` work, 20,000 runs ok).

### 4. Boundary-biased fuzzing in `-try` (`playground/cf/buggy_cf/solution.odin`)
- `buggy_books_if_not_for` (using `if sum > t` instead of `for sum > t`) survived 20,000 random runs in `-try` because `t` is sampled uniformly in `1..=10^9` while `a[k]` is in `1..=10^4`, so `sum > t` almost never triggers twice in a row.
- **Suggestion:** Weighting `-try` toward small/tight parameter values (e.g., `t` near `a[k]` or `2 * a[k]`, `len(a)` small, powers of 2, `0`/`1`/`2`) would catch sliding-window and boundary bugs much more reliably.

---

## Repro commands

```sh
./odin-prover -no-cache playground/cf/buggy_cf/
./odin-prover -try playground/cf/buggy_cf/
./odin-prover -no-cache -inferred playground/cf/cf_zero_inv/
./odin-prover -no-cache playground/cf/cf166e_tetrahedron/
./odin-prover -no-cache playground/cf/cf455a_boredom/
./odin-prover -no-cache playground/cf/cf489c_digits/
./odin-prover -no-cache playground/cf/cf004c_registration_simple/
```
