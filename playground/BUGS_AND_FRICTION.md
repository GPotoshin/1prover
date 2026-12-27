# Bugs, Crashes, and UX Friction

Every item below was reproduced directly during our playground testing.

## 1. Crashes & Compiler Warnings

### 1.1 Deterministic SIGSEGV (`EXIT=139`) in `-assumptions`
- **Severity:** High (hard crash)
- **Where:** `tools.odin:140-165` (`find_needless_assumptions` / `text_of_assumption`)
- **Repro:** `playground/isolated/two_req/p.odin` (5 lines):
  ```odin
  package p
  /* @Verif
  requires a >= 0
  requires b >= 0
  ensures result >= 0
  */
  f :: proc(a, b: int) -> int { return a }
  ```
  Run `odin-prover -no-cache -assumptions playground/isolated/two_req` (also reproduces with `-jobs:1` and on both `./odin-prover` and `playground/odin-prover_head`).
- **Observed:** Prints `playground/isolated/two_req/p.odin 4.8 ms 1 proved`, runs the assumption-dropping checks, then exits with **signal 11 (`EXIT=139`)** before printing `NOT NEEDED` or the summary.
- **Note:** On `playground/isolated/bsearch` (where the single `requires is_sorted(arr)` *is* needed, so `is_same` is never true), `-assumptions` exited `0`. That narrows the crash directly to the `if part != nil && is_same` path (`tools.odin:151-156` / `text_of_assumption`). Also reproduced on `playground/isolated/lc034_tools`.
- **Minor grammar/control-flow smell nearby:** `tools.odin:164-165` uses `if ... do for ... else if ...` which is easy to misread (in Odin the `else` binds carefully, so braces would make it clearer).

### 1.2 Bounds-check crash in `frames.odin:100:58`
- **Severity:** High (verifier child crash; parent survives cleanly!)
- **Where:** `frames.odin:100:58` (`offset_of(search, node.children[frame.limit])`)
- **Repro:** `playground/odin-prover_head -no-cache playground/isolated/lc042`
- **Observed:**
  ```
  /Users/giorno/projects/odin-prover/frames.odin(100:58) Bounds check failed: 2 is out of range 0..<2
  playground/isolated/lc042/lc042_trap_rain_water.odin:26: NOT VERIFIED in trap: odin-prover or Z3 crashed
  ```
- **Root cause:** `suffix_max :: pred(h: []int, i: int)` calls `len(h)`, so `definitions.odin:92-93` appends a 3rd synthetic parameter (`length_name(h)`) and `frame.limit == 2`. When `water_at` calls `suffix_max(h, i)`, `node.children` still has length `2` (`[h, i]`), so `node.children[frame.limit]` indexes out of bounds.
- **Fix:** Either guard `frame.limit < len(node.children)` in `frames.odin:100` (and handle the implicit length argument properly when it's not yet in `node.children`), or run frame discovery with the expanded argument list.

### 1.3 Two dangling stack-pointer compiler warnings in `runs.odin`
- **Severity:** Medium–High (potential UB / memory corruption in the new `-try`/`-run` runner)
- **Where:** Building the current working tree with `odin build . -out:playground/odin-prover_head -extra-linker-flags:"-lc++"` reports:
  - `runs.odin(891:2)`: `Warning: 'g.b' may still refer to the stack memory of the local variable 'b' after the procedure returns`
  - `runs.odin(1057:3)`: `Warning: 'g.theorem' may still refer to the stack memory of a compound literal after the procedure returns`

## 2. Type-System & Spec-Language Bugs

### 2.1 `has_maps_in_code()` breaks all recursive `pred(s: []T)` in the same package
- **Severity:** High
- **Where:** `definitions.odin:87-88` + `types.odin:460-461` + `definitions.odin:170-173`
- **Mechanism:**
  1. `definitions.odin:87-88` silently converts every recursive `pred`'s `[]T` parameter from `is_slice = true` to `is_map = true` (an older internal trick to represent slices without lengths as Z3 arrays).
  2. `types.odin:460` checks `case name.is_map && type.kind != .Map && has_maps_in_code(): type = map_of(type)`.
  3. So if **any** procedure in the package uses `map[int]T`, **every** recursive `pred(s: []T)` in that package gets its parameter turned into a real `map[int]T` struct!
  4. Worse, `wrong_type()` at `definitions.odin:172` formats `"[]" if type.is_slice else ""` and forgets `type.is_map`, producing bizarre error messages:
     - `parameter 1 of 'range_sum' has to be 'a: int', but 'nums' is '[]int'` (`lc053`)
     - `parameter 1 of 'is_valid_range' has to be 's: u8', but 's' is '[]u8'` (`lc020`)
     - `parameter 1 of 'water_at' has to be 'h: []int', but 'h' is 'map[int]int'` (`lc042`)
- **Fix:** Give recursive pred's internal slice-as-array parameter its own flag (e.g., `is_raw_array` or keep `is_slice` and add an `allow_real_map` flag to `named_type`) instead of overloading `is_map`. Also add `"map[int]" if type.is_map else ""` in `wrong_type()`.

### 2.2 `decreases x` rejects `u64`
- **Severity:** Medium
- **Repro:** `playground/isolated/lc_bit2/lc_bit2.odin` line 19 (`x: u64`, `// @Verif decreases x`)
- **Observed:** `NOT VERIFIED in hamming_weight_u64: only an integer, a pointer, a union or a recursive set can get smaller`
- **Why it matters:** Saying "only an integer" when `x` is `u64` is confusing; unsigned integers are naturally well-founded (bounded below by `0`!) and make ideal `decreases` expressions.

### 2.3 Missing bitwise compound assignments (`&=`, `~=`) and signed `int` bitwise `&`
- **Severity:** Low–Medium (common in LeetCode / systems Odin code)
- **Repro:** `playground/isolated/lc_bit/lc_bit.odin`
- **Observed:**
  - `is_power_of_two` (`n: int`): `'&' on these types isn't supported`
  - `hamming_weight` (`x: u64`): `'&=' isn't supported`
  - `single_number_smoke`: `'~=' isn't supported`
- Desugaring `&=`, `|=`, `~=` to `x = x op y` (when LHS is simple) would unlock idiomatic Odin bit code immediately.

## 3. Misleading Diagnostics & Output Bugs

### 3.1 False-positive overflow hints everywhere
Multiple counterexamples/failures claimed overflow caused the issue when **no overflow occurred**:
- **`lc069_sqrt.odin:25`:** For `x = 17, lo = 5, hi = 4, ans = 2` breaking `Zahl(x) < (Zahl(result) + 1) * (Zahl(result) + 1)`, odin-prover printed **`it would be right if nothing overflowed`**. There is no overflow for `x = 17, ans = 2` — the loop invariant was just too weak.
- **`lc026_remove_duplicates.odin:23`:** For `nums = [-9223372036854765358], then nums = [-9223372036854765357], returns 1`, odin-prover printed `there are numbers near the limits of int: what a clause calculates overflows as in Odin`. There is no arithmetic in that clause at all — the counterexample just picked a large negative number from the boundary-value pool!
- **`-ask:"21: lo > 0"` on `lc034_tools`:** Same false-positive overflow hint just because `nums[0]` was `-9223372036854743523`.
- **`test/two_sum.odin:30`:** Listed `'j < len(v)' in the clause on line 29` under `there it overflows:` (a comparison cannot overflow) and `'a part of a clause, '+''`.
- **Suggested fix:** Gate the overflow hint on an actual arithmetic operation (`+`, `-`, `*`, `/`, `<<`, unary `-`) overflowing in the counterexample model (or in the relaxed-to-`Zahl` check), not merely on the presence of a large `int` constant in the model.

### 3.2 `buggy_sort_colors` with `-run`: "no run with up to 3 rounds breaks an ensures"
- **Repro:** `playground/odin-prover_head -no-cache -run playground/isolated/lc_buggy`
- **Observed:** On `buggy_sort_colors` (which increments `mid` on `case 2`), odin-prover printed `but no run with up to 3 rounds of every loop breaks an 'ensures', so maybe only this clause is wrong`.
- Wait: `buggy_sort_colors` **does** break `ensures is_sorted(nums)` in 2 rounds (e.g. `nums = [2, 0, 1]` -> round 1 swaps 2 and 1 -> `[1, 0, 2]`, `mid = 0, hi = 1`; round 2 `mid = 1`; round 3 `mid = 2` -> wait that's 3 rounds; `[2, 0, 1]` finishes with `is_sorted` broken!). Meanwhile `-try` caught `[2, 1, 0, 0, 0, 0]`. Consider raising the bounded check slightly or softening *"maybe only this clause is wrong"* when it only checked up to 3 rounds.

### 3.3 Brand-new `-try` mode UX issues
- **Passing procedures reported as failures:** Running `playground/odin-prover_head -try playground/isolated/lc_buggy` prints `buggy_bsearch_overflow: 20000 runs, and nothing breaks`, then summarizes `4 not proved, 3 not verified`, lists all 3 passing procs under `not proved:`, and exits `1`. Should distinguish `tested (no bug found)` from `not verified` and exit `0` when nothing broke.
- **Missing filename & line number on runtime bounds failure:**
  `playground/isolated/lc_buggy:0: WRONG in buggy_max_profit_empty: Bounds check failed: 0 is out of range 0..<0`
  (missing `/lc_buggy.odin` and the line number of `prices[0]`).

### 3.4 Counterexample & inferred-invariant pretty-printing quirks
- **Unreadable inferred invariant descriptions:** `-inferred` printed `invariant a part of a clause, '<', for what lo has cut off` and `invariant a part of a clause, '!', for what hi has cut off below` instead of the actual formula (`forall k in 0..<lo :: nums[k] < target`).
- **Trivially misleading linear-rate templates:** `invariant min_price never grows by more than 1 times what i changes` (it actually never grows at all) and `invariant prev1 never shrinks by more than 1 times what #index changes` (leaks internal synthetic variable name **`#index`**!).
- **Infinite map model print:** `last = map{and every other key}` (`lc003_longest_substring.odin`).
- **Slice length `2^60` in counterexample:** `lc283_move_zeroes.odin` produced `nums = [200 x 1152921504606846976, ... 1152921504606846976 in total]` (literally `2^60`), right on the boundary of the `<= 2^60` assumption.
- **Tiny typo/grammar:** `-stable:3` prints `1 proofs with 3 seeds: 1 is stable`.

### 3.5 CLI & Package Loading Ergonomics
- **`./odin-prover --help` fails** with `[Parse_Error.Missing_Flag] Unable to find any flag named '-help'.` (because `core:flags` `.Odin` style expects `-help`, while `check_arguments()` silently allows `help` and lets `core:flags` reject `--help`). Worth handling `--help` / `-h` gracefully or printing a 1-line hint.
- **No warning on mixed `package` declarations in a directory.** Running `odin-prover playground/lc053_max_subarray.odin` silently loads *every* `.odin` file in `playground/` even though they declare `package lc001_map`, `package lc035`, `package lc053`, etc. — which both caused the `has_maps_in_code()` cross-file collision *and* made `-log-clauses` / `-log-trees` dump clauses from all unrelated files in the directory!
- **Progress `\r` noise in non-TTY output:** Pipes/logs get lines like `1 to prove: remove_duplicates` repeated ~200 times separated by `\r`. Checking `isatty(stdout)` (or disabling `\r` updates when non-TTY) would make CI/agent logs 10x cleaner.
- **Cache cleaning latency:** `-times` on `lc034_tools` (29 lines, 1 proc):
  ```
  find files: 0.4 ms
  load files: 2.6 ms
  prove: 14.0 ms
  clean the cache: 99.4 ms
  ```
  Scanning `~/.cache/odin-prover` took **85% of total wall time** (7x longer than proving!). Only run cache cleanup on a periodic stamp or when explicitly requested / when `is_directory` is a root project dir with enough files.
