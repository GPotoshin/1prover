# Core Collections & Self-Formalisation Report

All experiments were kept strictly inside `playground/collections/` and `playground/self_formalisation/` (no files outside `playground/` were edited, including the repo root `collections/`). All runs used `playground/odin-prover_head -no-cache`.

---

## Part 1: Real Odin `core:` Collections (`playground/collections/`)

We copied and specified real procedures from Odin's stdlib (`core:slice/slice.odin`, `core:math/bits/bits.odin`, `core:bytes/bytes.odin`).

### What proved (and how fast!)

| Module | Procedure | Manual invariants? | Result | Time |
|---|---|---|---|---|
| `slice_real` | `fill` (generic `$T/[]$E`, exponential `i *= 2` + `copy`!) | **No** | **proved** | 144.8 ms |
| `slice_mono` | `linear_search_int` | **No** | **proved** | fast |
| `slice_mono` | `contains_int` | **No** | **proved** | fast |
| `slice_mono` | `prefix_length_int` | **No** | **proved** | fast |
| `slice_mono` | `suffix_length_int` | **No** | **proved** | 205.0 ms |
| `slice_mono` | `fill_int` (exponential `i *= 2` + `copy`!) | **No** | **proved** | fast |
| `slice_mono` | `fill_int_inv` | Yes | **proved** | fast |
| `slice_mono` | `reverse_int_inv` | Yes | **proved** | fast |
| `bytes_real` | `equal_loop`, `index_byte_simple`, `last_index_byte_simple` (`#reverse for`!) | **No** | **proved (3/3)** | **44.2 ms wall** |
| `bits_real` | `is_power_of_two_u64` | **No** | **proved** | fast |
| `bits_real` | `rotate_left64` *(tautology spec — see note below)* | **No** | **proved** | fast |
| `bits_real` | `next_power_of_two_u64` | **No** | **WRONG** (real u64 wrap!) | 125.1 ms |

`collections/slice_mono` proved **7/8** real `core:slice` algorithms in **206.8 ms wall clock** (2.0 s / 1000 LoC). `next_power_of_two_u64` caught a real `u64` overflow (`x = 15494157363368276392, returns 0`).

### Issues hit in `core:`

1. **`where intrinsics.type_is_comparable(T)` (and similar compile-time predicates) rejected.**
   - Blocks `core:slice.linear_search`, `contains`, `prefix_length`, `suffix_length`, `equal`, `has_prefix`, `has_suffix`.
   - Error: `a 'where' with something else than NAME == ... isn't supported`.
   - **Suggestion:** Allow/ignore pure type-constraint `where` clauses (like `intrinsics.type_is_comparable`, `type_is_ordered`, `type_is_integer`, `type_is_unsigned`) — they're already verified by the Odin compiler itself!

2. **Enums with explicit integer values (`Ordering :: enum { Less = -1, Equal = 0, Greater = +1 }`).**
   - Already listed as missing in `REPORT.md`; directly blocks `core:slice.binary_search_by`.

3. **Generic `proc(T, K) -> Ordering` / `$K` type params and `<=>` in clauses.**
   - `found <==> (...)` failed with `expected an expression, got '='` (`==` works, `<==>` isn't parsed).
   - `binary_search_by` also reported `a type other than int, bool, string, u8 to u64, ... isn't supported` twice for its type params.

4. **False-positive `is_disjoint` requirement on read-only slice procs!**
   - Hit on `core:bytes.has_prefix` and `core:bytes.has_suffix` (and also `leave_out_d` in Part 2!):
     `changing a slice without 'requires is_disjoint(s, prefix)', because they may overlap, isn't supported`
   - Neither `bytes.has_prefix` nor `bytes.has_suffix` mutates any slice. Triggering `is_disjoint` conservatively on non-mutating procedures blocks standard library contracts unnecessarily.

5. **`string([]byte)` cast unsupported.**
   - Even after adding `requires is_disjoint(s, prefix)`, `bytes.has_prefix` hit:
     `'string' on these types isn't supported` (at `string(s[0:len(prefix)])`).

6. **`size_of(u64)` in `core:math/bits.log2` rejected.**
   - Error: `'u64', which isn't a parameter or a local variable, isn't supported` (the type name `u64` inside `size_of(u64)` is treated like a missing value variable).

7. **Signed `int` bitwise `&` unsupported.**
   - Blocks `core:math/bits.is_power_of_two_int` (`'&' on these types isn't supported`).

8. **Generic `reverse` (`slice_real`) & `reverse_int` (`slice_mono`) without invariants.**
   - Both failed with the same weak-invariant counterexample (and `reverse_int` emitted the false-positive overflow hint on `array = [-9223372036854764010]`). Adding the standard mirror invariant proved `reverse_int_inv` immediately.

9. **Subtle self-spec note on `bits_real.rotate_left64`.**
   - I accidentally wrote `ensures result == rotate_left64(x, k)` (referencing the proc itself in its own postcondition!). odin-prover accepted and proved it trivially. Worth deciding whether self-calls in a proc's own `ensures` are intentional (for pure helper specs) or should warn when tautological (`ensures result == f(args)`).

---

## Part 2: odin-prover Self-Formalisation (`playground/self_formalisation/`)

We copied real odin-prover kernel code from `numbers.odin`, `jobs.odin`, `report.odin`, `main.odin`, `proof_files.odin`, and `log.odin`.

### What proved (and what odin-prover actually caught in itself!)

| Module | Source in odin-prover | Result | Time | Notes |
|---|---|---|---|---|
| `leave_out_int` | `jobs.odin:319-332` (`leave_out`, monomorphized `[]int`, missing-item guard) | **proved** | **484.9 ms wall** | **Zero manual invariants!** (Used `len(next) == 0` instead of `next == nil`.) |
| `intervals` | `numbers.odin` (`is_inside64`, `union_of64`, `plus64`) | **proved (3/3)** | fast | Proved in 113.5 ms total alongside the soundness check below. |
| `intervals` | `interval_add_sound` (`numbers.odin` `plus` soundness check!) | **WRONG** (real edge case!) | 147.7 ms | Caught that `plus(max(int), -1)` returns `max(int)` > `max(int) - 1`, and `plus(min(int), +1)` returns `min(int)` < `min(int) + 1`! |
| `report_util` | `proof_files.odin` (`line_in_file_scalar`) | **proved** | fast | |
| `report_util` | `proof_files.odin` (`line_in_file`) | **WRONG** (missing `source != nil`) | 38.0 ms | Immediately caught `source = nil, line = 0 -> 0`! |

#### Real edge case found in `numbers.odin:30-35` (`plus`)
When odin-prover checked `interval_add_sound`, it found:
```
x = {low = 9223372036854775807, high = 9223372036854775807}
y = {low = -1, high = 0}
a = 9223372036854775807, b = -1
```
Because `plus(x, y)` returns `max(i128)` whenever *either* operand is `max(i128)` (and `min(i128)` whenever *either* is `min(i128)`), `plus(x.low, y.low)` can round **upwards** instead of downwards (and `plus(x.high, y.high)` can round **downwards** instead of upwards) on degenerate sentinel intervals!
Even if `numbers.odin` only ever produces non-degenerate intervals (e.g. `{min, max}`), splitting `plus_low` / `plus_high` (or checking `y == max` only when `x > 0` / guarding sentinel inputs explicitly) would make `plus` genuinely provably sound for all `a in x, b in y`.

Also in `jobs.odin:319-332` (`leave_out`), `position, _ = slice.linear_search(all, tried)` ignores the `found` bool — if `tried` is ever absent from `all`, `position` becomes `-1 + 1 = 0` instead of returning `nil`.

### Issues hit in self-formalisation

1. **Deterministic SIGSEGV (`EXIT=139`) on generic slice + dynamic array spread append!**
   - **Minimal 6-line repro:** `playground/self_formalisation/leave_out_a/a.odin`:
     ```odin
     package p
     import "core:slice"
     /* @Verif
     ensures true
     */
     f :: proc(all, without: []$T) -> []T {
     	kept: [dynamic]T
     	append(&kept, ..without)
     	return kept[:]
     }
     ```
   - Crashes immediately with `EXIT=139` before printing `1 to prove:`.
   - **Bisected:**
     - `leave_out_c` (`all, without: []$T`, `return all`) exits `1` cleanly (unsupported return).
     - `leave_out_d` (`all, without: []int`, `append(&kept, ..without)`) exits `1` cleanly (false-positive `is_disjoint` error).
     - So the crash is specifically triggered by the **combination** of generic `[]$T` and `kept: [dynamic]T` / `append(&kept, ..without)`!

2. **False-positive `is_disjoint` on `append(&kept, ..without)` (`leave_out_d`).**
   - `f` only *reads* `without` into a brand-new local `kept: [dynamic]int`, yet odin-prover refused without `requires is_disjoint(all, without)`. (Same issue as `core:bytes.has_prefix` / `has_suffix`.)

3. **`next == nil` for slices in clauses unsupported (`leave_out_int`).**
   - Error: `'==' doesn't work here, 'next' is []int and 'nil' is Nil`.
   - Workaround: `len(next) == 0`. Supporting `s == nil` (or clarifying that slices in specs only have `len(s) == 0`) makes Odin specs feel much more natural.

4. **`i128` unsupported (`numbers.odin:Interval`).**
   - Error on `Interval.low: i128`: `a type other than int, bool, string, u8 to u64, ... isn't supported`.
   - Follow-on misleading struct error: `'Interval', because it has the field 'low' of a type that can't be in a struct (like a slice), isn't supported`.

5. **`time.Duration` (distinct type over `i64`) unsupported (`report.odin:Spot`).**
   - Same misleading `(like a slice)` message on `Spot.time`. Supporting `distinct` numeric/string aliases would unblock a huge chunk of Odin `core:` and odin-prover itself!

6. **`strings.has_suffix` missing from `collections/` (`main.odin:is_source`).**
   - Error: `calling 'strings.has_suffix', which has no clauses in collections/ or in its package, isn't supported`.
   - Great easy addition to `collections/core/strings/`.

7. **Variadic slice parameter `..[]string` unsupported (`log.odin:did_you_mean`).**
   - Error: `a type other than int, bool, string, u8 to u64, ... isn't supported` (doesn't mention variadic parameters).

---

## High-Impact Unlocks Ranked (if targeting `core:` + self-verification next)

1. Fix the **`[]$T` + `append(&kept, ..without)` SIGSEGV** (`leave_out_a`).
2. Fix the **false-positive `is_disjoint` check** on read-only slice procs (`bytes.has_prefix`, `bytes.has_suffix`, `append(&local, ..s)`).
3. Support **`where intrinsics.type_is_*`** pass-through and **`distinct` scalar types** (`time.Duration`, etc.) — immediately unlocks dozens of real Odin procs.
4. Support **`i128`**, **`size_of(T)`**, **`string([]byte)`**, **`slice == nil`**, and **`<==>`** (or clear error hints).
5. Seed `collections/core/strings/` (`has_prefix`, `has_suffix`, etc.) and `collections/core/slice/` (`linear_search`, `contains`, `prefix_length`, `suffix_length`, `fill` — most already prove with **zero invariants**!).
