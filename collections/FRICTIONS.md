# `collections/` Frictions & Recent Formalisation Failures

## 29 December 2026 recheck

The 40 files now have **164 proofs and 13 trusted declarations**. The seven additions passed without assumptions. The same results hold in a relocated copy.

- `string16` parameters support length and indexed code-unit reads. This proves `decode_rune_in_string` on empty, ordinary, paired and unpaired inputs, and bounds the result of `rune_count_in_string`. Range iteration, slicing and retained views remain unsupported.
- `hex_digit` and `encode_rune` use the existing zero-based result names. A misspelling in a postcondition now lists the names. The UTF-8 contract covers widths, ASCII and replacement bytes. It does not specify every byte of a valid multibyte encoding.
- `decode_to_utf8` proves that its output count stays in bounds. A fixed-array slice such as `b[:w]` is available as a temporary source of `copy` or to a read-only procedure. Bounds are checked before the snapshot is used.
- `Ordinal :: i64` and the explicitly backed `Weekday` enum work in `day_of_week`. The prover resolves simple primitive aliases across files of a package.
- `precise_clock_from_duration` proves the clock ranges. Record literals in direct calls use the declared parameter type.

Run [check_collections.py](../playground/opus_codex/review/check_collections.py) against the current build to check those contracts, native examples, relocation, negative guards and the trust inventory.

## Historical status board (2026-12-27 23:10)

**Suite:** `./odin-prover collections -no-cache -all` → **30 files, 146 procedures: 133 proved, 13 trusted, 0 failures**.
**Review:** `python3 playground/opus_codex/review/check_collections.py ./odin-prover` passes (inventory 133/13, standalone bits 42).

### Closed this evening (kernel builds fixed them)

- Conversion **to** a distinct type (night-check item 2) — `time.diff`, `clock_from_duration`, `precise_clock_from_time`, `clock_from_time` prove
- Constant `1<<63` untypable (item 3) — `math.sign_bit_i64`, `sign_bit_int` prove
- Mixed-sign `uint` vs `int` comparison (item 4) — `slice.get` proves both directions
- Octal literals & cross-file same-package constants — `archive._unix_mode_from_dos` proves
- `is_disjoint` false positives — kernel gate reworked (Astra's W5.1 + per-pair `needs_separation`)

### Open frictions (where they bite)

1. `string16` unsupported — every string16 proc in `core:unicode/utf16`
2. Cross-file type aliases unresolved — `Ordinal :: i64` etc.; most of `core:time/datetime/datetime.odin`
3. Struct literals in bodies — `time.precise_clock_from_duration` (`{_nsec=i64(d)}`)
4. `int` shifts modelled without wrap — `bits.bitfield_insert_int` (i64 twin proves)
5. Signed bitfield extract sign-extension — `bits.bitfield_extract_i8/i16/i32/i64/int` (3 spec forms tried)
6. u64 division identities — `bits.div_u32` (retried on 3 builds; `div_u64` trusted)
7. Unnamed multi-return — `utf8.encode_rune` → blocks `utf16.decode_to_utf8`; `encoding/hex.hex_digit`
8. `core:unicode` tables — blocks `text/match` class predicates (`is_alnum`, `is_graph`, `is_xdigit`, `match_class`)
9. `rawptr`/`transmute` — `base:runtime` memory_*, `slice.equal`, `strings.prefix_length` → `common_prefix`
10. Generic `$T` operators — `math.floor_div/gcd/lcm/step`, `slice` sort comparisons
11. Imported constants (`ODIN_ENDIAN`) — `bits.from_be/to_le` 16/32/64/uint
12. Package-level tables — `bits.len_u8_table` → `len_u16/u32/u64/uint`
13. Enum with explicit backing — `Weekday :: enum i8` (`day_of_week`), `Token_Kind :: enum u32`
14. Union `Error` types — `archive._check_password`, `check_member_path`
15. simd bodies — `strings.index_byte`/`last_index_byte` (trusted instead)
16. `u128` — all `bits.*_u128` variants

The sections below are the historical record, newest first.

## 27 December 2026 · 23:05 — reasoning build, utf16 loop family, archive mode bits

Rebuilt from the working-tree source (interval-arithmetic reasoning in
`numbers.odin`/`solver.odin`/`expressions.odin`, landed ~23:00) and installed it.
Suite now: **30 files, 146 procedures: 133 proved, 13 trusted, 0 failures**;
`check_collections.py` inventory updated to 133/13 and passes.

- **New proofs:** `utf16.decode`, `utf16.encode_string`, `utf16.rune_count_in_slice`
  (weak range ensures on loop bodies — the pattern `utf16.encode` already used:
  `ensures 0 <= result && result <= len(d)`), and `archive._unix_mode_from_dos`
  (cross-file same-package constants like `UNIX_DIRECTORY` in `common.odin`
  resolve fine; the old "octal literal" friction is gone — spec written with
  decimal literals 16877/33188/146).
- **Retried on this build, still blocked:** `bits.div_u32` (6.0 s), 
  `bits.bitfield_extract_i8` (47 ms), `bits.bitfield_insert_int` (12.8 s) — the
  reasoning improvements did not close them.
- **Newly blocked:** `utf16.decode_to_utf8` calls `utf8.encode_rune`, which
  returns an unnamed multi-value `([4]u8, int)` and has no clauses —
  `calling 'utf8.encode_rune', which has no clauses ... isn't supported`.
  Formalising `encode_rune` itself hits the unnamed-multi-return wall.


## 27 December 2026 · Late night — fresh rebuild, `get` closes, signed bitfield inserts

Rebuilt `./odin-prover` again from the quiet working-tree source (the previous
build had started while the kernel fixes were still landing) and installed it.
Suite now: **30 files, 142 procedures: 129 proved, 13 trusted, 0 failures**;
`python3 playground/opus_codex/review/check_collections.py ./odin-prover` passes
with the inventory updated to 129/13 and the standalone bits count to 42.

- **Friction 4 (mixed-sign `uint` vs `int`) is FIXED** — `slice.get` proves both
  directions in 12 ms with the untouched contract. Night-check items 2–4 are all
  closed now; only `string16` (item 1) and the widened division identity
  (item 5, `div_u32` retried on this build: still not proved after 7.8 s) remain.
- **New proofs:** `bits.bitfield_insert_i8/i16/i32/i64` (signed inserts mirror the
  unsigned clauses exactly), on top of the late-evening batch (`time.diff`,
  `clock_from_duration`, `precise_clock_from_time`, `clock_from_time`,
  `math.sign_bit_i64/int`, `scanner.lower/is_decimal/is_hex` — private
  `@(private)` procedures verify fine).

### New frictions (numbering continues the night-check list)

6. **Type aliases declared in another file of the same package are not resolved** —
   `core:time/datetime/datetime.odin:109` (`day_of_week`): the parameter type
   `Ordinal` is `Ordinal :: i64` in `constants.odin`, and the prover reports
   `the type 'Ordinal' isn't supported`. This likely blocks most of
   `core:time/datetime/datetime.odin`, whose procedures take `Date`, `Delta`,
   `Error` and `Ordinal` — all declared in `constants.odin`. (`Weekday :: enum i8`
   with explicit backing would block `day_of_week`'s return type anyway.)

7. **Struct literal construction in a body is not supported** —
   `core:time/time.odin:409` (`precise_clock_from_duration`): the body passes
   `{_nsec=i64(d)}` and the prover reports `'_nsec=i64(d)' isn't supported`.

8. **`int` shifts appear to be modelled without two's-complement wrap** —
   `bits.bitfield_insert_int` has a body identical in shape to
   `bitfield_insert_i64` (which proves in 7 ms) but did not close in 13 s.

9. **Signed bitfield extract sign-extension specs do not close** —
   `bits.bitfield_extract_i8` (and by extension i16/i32/i64/int) computes in `u8`
   space and reinterprets with `i8(r)`. Three spec forms were tried — sign-bit
   case split, `Zahl` mathematical-integer arithmetic, exact body restatement —
   and none closed. The intended contract is preserved in the `// Blocked:`
   comment in `bits.odin-prover`.

## 27 December 2026 · Kernel follow-up

The inventory at the time of this note was **119 proved and 13 trusted** (superseded
by the late-night section above: 129 proved, 13 trusted). Run
`python3 playground/opus_codex/review/check_collections.py ./odin-prover` to check the
inventory and trust set both here and after moving the collection tree.

- `time.diff` now proves under its existing bounds on the inputs. Converting to a
  declared distinct integer uses its underlying width and signedness.
- `math.sign_bit_int` and `math.sign_bit_i64` both prove. A fitting untyped mask
  inherits the word width even when it exceeds the signed machine maximum.
- `slice.get` proves both the success and failure cases. The unsigned comparison
  preserves the cast of the index and widens the nonnegative length. A negative
  index fails the bounds check. This does not model the pointer returned by `get_ptr`.

The night report below records the earlier behavior. Its items 2–4 are closed for these
four procedures. `string16` and the widened division identity remain open.

## 27 December 2026 · Night check — `core:time`, `core:time/datetime`, `core:strconv` batch

New proofs this round (all in sidecar files under `collections/core/time/` and friends):
`datetime.sign`, `datetime.interval_mod`, `datetime.adjusted_remainder`, `datetime.is_leap_year`,
`time.duration_nanoseconds`, `time.duration_truncate`, `time.clock_from_seconds`,
`math.sign_bit_i16`, `math.sign_bit_i32`, `strconv.is_integer_negative`.
One new trusted: `time.diff` (see friction 2 below). Everything that did **not** work is listed
below and marked as a `// Blocked:` comment in the corresponding `.odin-prover` file.

### New frictions

1. **`string16` type isn't supported** — `core:unicode/utf16/utf16.odin:111`
   (`decode_rune_in_string`): `the type 'string16' isn't supported`. Blocks every
   `string16`-parameter procedure in `core:unicode/utf16` (`encode_string`,
   `rune_count_in_string`, `string_to_runes`, `decode_rune_in_string`). Plain `[]u16`
   parameters are fine type-wise; the loops in those procedures are the next obstacle.

2. **Conversion TO a distinct type is treated as a procedure call** —
   `core:time/time.odin:180` (`diff`): the body `return Duration(d)` fails with
   `calling 'Duration', which isn't a procedure with clauses, isn't supported`.
   Casts **from** a distinct type work (`i64(d)` in `duration_nanoseconds` proved), and
   arithmetic on distinct values works (`duration_truncate` proved); only the
   value→distinct conversion is modelled as a call. `diff` is kept as `trusted` with its
   literal contract in `collections/core/time/time.odin-prover`.

3. **Constants that don't fit the default signed int can't be typed** —
   `core:math/math.odin:635` (`sign_bit_int`) and `:642` (`sign_bit_i64`): the mask
   `1<<63` (resp. `1<<(size_of(int)*8 - 1)`) overflows `i64`, so the prover gives
   `'&' on these types isn't supported`. The i16/i32 variants (`1<<15`, `1<<31`) prove
   with `ensures result == (x < 0)`. Expect the same wall for any 64-bit mask literal.

4. **Mixed-sign comparison `uint` vs `int`** — `core:slice/slice.odin:555` (`get`):
   the bounds check `uint(index) < len(array)` compares `uint` with `int` (`len` returns
   `int`) and fails with `'<' on these types isn't supported`. Blocks `get`; expect the
   same for `get_ptr` and any other procedure written with this idiom.

5. **u64 division identities are out of reach** — `core:math/bits/bits.odin:810`
   (`div_u32`): the contract `Zahl(quo) * y + rem == (1 << 32) * hi + lo && rem < y`
   (mirroring the trusted `div_u64`) was **not proved** after 10 s — the prover cannot
   verify the `z/u64(y)` / `z%u64(y)` identity over the widened `u64(z)`. Same root reason
   `div_u64` is trusted; `div_u32` could be marked `trusted` the same way if its contract
   is ever needed by another proof.

### Workflow note: `%%` safety side-conditions

Bodies using `%%` (mod) generate proof obligations — division by zero, `min(i64)` divided
by `-1`, and operand overflow — that must be discharged with `requires` bounds. Bounding
every i64 operand to `[min(i64)/2, max(i64)/2]` made `interval_mod` and
`adjusted_remainder` prove; `b != 0 && (x != min(i64) || b != -1)` sufficed for
`adjusted_remainder`.

## 27 December 2026 · Evening check

`./odin-prover collections -all -no-cache` gives **105 proved and 11 trusted** in 25 files.
The earlier build had 93 proved and 13 trusted. All 116 selected targets have a verdict.

- Four new runtime proofs cover three alignment routines and the `uintptr` power-of-two test.
- Three BZIP2 proofs cover level aliases, block size and buffer size. The block bound assumes
  `0 <= nblock_max <= 900000` to avoid machine arithmetic overflow.
- `valid_rune` and `rune_size` use the imported literal behind `unicode.MAX_RUNE`.
- `rotate_left` proves on this 64-bit target. The `mul_uint` and `div_uint` dispatchers now
  prove using the trusted `mul_u64` and `div_u64` contracts. That leaves 36 proved and 2 trusted in bits.

[Release measurements and limitations](../HISTORY/KERNEL-2026-12-27.md)

## Original porting notes

Historical status (older `./odin-prover`, before the current-tree build): `./odin-prover -no-cache collections`: **55 files, 84 procedures and lemmas: 58 proved, 18 trusted, 1 not proved, 7 not verified** (2.03 s for 36,013 lines).

Every newly ported `.odin-prover` file in `collections/core/` (`archive`, `bytes`, `compress/bzip2`, `compress/deflate`, `compress/shoco`, `diff`, `encoding/asn1`, `math/bits`, `odin/tokenizer`, `slice_more`, `strconv/decimal`, `text/scanner`, `text/table`, `unicode/utf16`) **passes 100%** on its target procedures.

Below are the remaining failures in `collections/core/slice/` and the frictions hit when formalising additional `core:` packages.

---

## 1. Pre-existing failures in `collections/core/slice/`

1. **`is_sorted` name collision in `core:slice/sort.odin` & `hodgepodge_sort.odin`:**
   - `sort.odin:116` (`sort_by_runtime`), `sort.odin:122` (`sort_by_constant`), and `hodgepodge_sort.odin:463` (`hodgepodge_insertion_sort`) all fail with:
     `its clauses can't use 'is_sorted', because it changes one of its parameters`
   - **Cause:** `built_in.odin-prover` defines `is_sorted :: pred(...)`, while `core:slice/sort.odin:261` also defines `is_sorted :: proc(array: $T/[]$E) -> bool`. odin-prover's `procedures_in_clauses` lookup resolves `is_sorted` in `sort.odin`'s clauses to the Odin `proc` (which isn't pure / collides with the `pred` name) instead of the `built_in` `pred`!
2. **`sort.odin:262` (`is_sorted` proc):** `anything but a plain name here isn't supported` (`statements.odin:117`) on `hodgepodge_is_sorted(([]E)(array), struct{}{}, .Ordered)`.
3. **`sort.odin:14` (`cmp`):** `'<' on these types isn't supported` (polymorphic `$E` with `where ORD(E)`).
4. **`slice.odin:753` (`min`):** `'min' on these types isn't supported` (`builtin.min(res, v)` on polymorphic `$T`).
5. **`hodgepodge_sort.odin:488` (`hodgepodge_greater`):** `a 'when' about something that isn't known isn't supported` (causes `hodgepodge_is_sorted` to fail transitively).
6. **`slice.odin:99` (`swap`):** `size_of(E)` in `when size_of(E) > 8` fails because `expressions.odin:208` calls `basic_type(plain_name(e.args[0]))`, which misses `verifier.type_names` (`E`). (Currently worked around in `collections/core/slice/search.odin-prover` with `trusted` on `swap`.)

---

## 2. Frictions blocking more of `core:`

### 2.1 Built-in & imported compile-time constants
- **`ODIN_ENDIAN`, `ODIN_ARCH`, `ODIN_OS`:** `core:math/bits.from_le_u16` fails with `'ODIN_ENDIAN', which isn't a parameter or a local variable, isn't supported` (which in turn blocks `core:encoding/endian`).
- **Imported constants (`utf8.RUNE_SELF`):** `core:bytes.is_ascii_space` fails with `'utf8', which isn't a parameter or a local variable, isn't supported`.
- **Package-level global/rodata tables (`SPECIALS_TABLE` in `core:text/match`):** `index_special` fails with `'SPECIALS_TABLE', which isn't a parameter or a local variable, isn't supported`.
- **`core:unicode` missing from `collections/`:** blocks `core:text/match.is_alnum`, `is_graph`, `is_xdigit`, `match_class`.

### 2.2 Default struct parameters without explicit type annotation
- **`core:encoding/base64.encoded_len` & `core:encoding/base32.encoded_len`:**
  `options := Encode_Options{}` gets typed as `unknown_type("default")` (`expressions.odin:295`) instead of `Encode_Options` (`bit_set`), causing `.No_Padding in options` to fail with `'in' on these types isn't supported` (and in clauses: `'No_Padding' is Member and 'options' is default`).

### 2.3 Returning a subslice of a parameter
- **`core:bytes.trim_prefix` & `trim_suffix`:**
  `returning 's[len(prefix):]', which somebody else could change, and only a slice made by make, a local one, nil or what a call returns isn't supported` — blocks pure slice-view helpers across `core:bytes` and `core:strings`.

### 2.4 False-positive `is_disjoint` on read-only procedures
- **`core:bytes.compare`, `core:bytes.index_any`, `core:slice.equal`, `core:slice.simple_equal`:**
  All read-only, yet rejected without `requires is_disjoint(...)` (e.g. via `raw_data(lhs)` in `runtime.memory_compare` or `chars == nil` / sub-calls).

### 2.5 Missing Odin language / type features
- **`enum u32` (explicit backing type):** `Token_Kind :: enum u32` in `core:odin/tokenizer` is rejected (`the type 'Token_Kind' isn't supported`), cascading to `Token` and blocking `is_newline`, `is_literal`, `is_operator`, `is_assignment_operator`, `is_keyword`.
- **Cross-package struct types (`tokenizer.Pos` in `core:odin/ast`):** `unparen_expr` fails with `the type 'tokenizer.Pos' isn't supported`, cascading to `Node` and `Expr`, even though `Pos` is a simple `{string, int, int, int}` struct.
- **Proc fields inside structs (`Tokenizer.err: Error_Handler`):** blocks `core:odin/tokenizer.peek_byte` (`Error_Handler` is a proc type inside `Tokenizer`).
- **Union of enums (`Error :: union #shared_nil { ... }`):** blocks `core:archive.check_member_path`.
- **Bitwise `|` between `u32` constant and octal literal in `core:archive._unix_mode_from_dos`:** `assigning a value of another type isn't supported`.
- **Slices inside structs:** blocks `core:encoding/asn1.Cursor` (`remaining`, `is_empty`, `done`), `core:bytes.Buffer`, `core:bufio.Lookahead_Reader`.
- **Unnamed multi-return values in clauses:** `hex_digit :: proc(char: byte) -> (u8, bool)` (`res_1` isn't recognized).
- **`or_return`:** blocks `core:encoding/hex.decode_sequence`.
- **`simd.u8x16`:** blocks `core:bytes.index_byte` and `last_index_byte` (and transitively `core:strings.index_byte` / `last_index_byte`).
- **`runtime.memory_prefix_length`:** blocks `core:strings.prefix_length` (no clauses in `collections/`).
- **`^Decimal != nil` in clauses:** odin-prover treats `^Struct` params as non-nil values (`'a' is Decimal and 'nil' is Nil`), which is fine once known, but needs a clearer hint.

### 2.6 `.odin-prover` authoring & `-try` runner frictions
- **Computing `:line` offsets by hand:** When a loop fails without invariants, printing the exact copy-pasteable `@(Verify=file:proc:N)` header would save manual line counting from `proc`.
- **`:line` blocks not auto-hashed / cache miss:** Line-level anchors like `@(Verify=target.odin:sum_to:3)` stayed un-hashed, and unchanged `.odin-prover` files sometimes re-ran instead of hitting the cache.
- **`-try` import clash on `core:strconv/decimal`:** `core:io/util.odin(3:1) Error: 'strconv' refers to...`.

---

## 2026-12-26 — current-tree build against `collections/core`

There was no `./odin-prover` in the tree, so I built the current source to `/tmp/odin-prover-mistral-new`:

```sh
odin build . -out:/tmp/odin-prover-mistral-new -extra-linker-flags:"-lc++" -debug
codesign -s - -f /tmp/odin-prover-mistral-new
```

Build succeeded with the existing stack-pointer warnings in `calls.odin`, `procedures_in_clauses.odin`, `statements.odin`, `types.odin`, and `definitions.odin`.

**Timing caveat:** this build was made at 23:38, before Opus O-014 (23:41) and before the source changes at 23:42 that include the four false-proof fixes and the in-progress `known_calls.odin` work. O-014 warns that the current sources can prove less until that work is finished. Treat this result as the pre-O-014 baseline, not as the current tree. Binary SHA-256:
`16953c406dba68a2949b871a70420a5d7d09d1124878f2c7a20f25b298352c41`.

### Result

```text
22 files, 64 procedures and lemmas: 49 proved, 13 trusted, 2 not verified
2.73 s, 1654 checks for 373 lines, 7.3 s per 1000
3.78 s of work on 2 processes at once
```

Strict `-without:examples,lemmas` gives the same verdict counts in 2.14 s. No `_wrong … proved` line exists.

The acceptance script agrees:

```text
ODIN_PROVER=/tmp/odin-prover-mistral-new sh playground/opus_codex/try.sh collections/core
== 49 right and proved, 0 false and not proved, right but not proved:
   _unix_type_bits _dos_attributes_from_unix
```

The 49 procedures with real proofs all pass. This is **not** full formal verification in the strong sense: 13 contracts are trusted assumptions and 2 procedures are not verified.

### The 13 trusted assumptions

- `core:math/bits`: `add_u64`, `sub_u64`, `mul_u64`, `div_u64` — machine arithmetic models.
- `core:math`: `exp_f64`, `sqrt_f64`, `ln_f64`, `log2_f64` — floating-point library models.
- `core:math/rand`: `int_max`, `int_range` — random-number range assumptions.
- `core:slice`: `swap` — generic element swap.
- `core:slice/sort`: `sort_by_runtime`, `sort_by_constant` — sort implementations left trusted.

These are deliberate assumptions, not silently dropped proofs, but they mean the collection's claims are conditional on the trusted contracts.

### The 2 not verified procedures

Both are in `core:archive/internal.odin`:

```text
_unix_type_bits            not verified
_dos_attributes_from_unix  not verified
```

Cause: `Entry_Type :: enum u8` in `core:archive/common.odin:46` is rejected as `the type 'Entry_Type' isn't supported`. This is not simply the explicit-enum-backing limitation: an isolated `enum u8` package with the same shape proves (`identity` and a switch over the members). The blocker is in the archive package context — the type is not resolved there. F8 on the task board is adjacent, but the minimal repro is the archive package, not `enum u8` alone. Until it is resolved, the two procedures cannot be verified at all.

### Comparison with `playground/mistral/odin-prover-f2`

The old worker binary gives exactly the same verdicts on `collections/core` (49 proved, 13 trusted, 2 not verified); only timings differ. The current-tree build is therefore not a semantic improvement for this collection, but it reproduces the result and builds cleanly.

### What would make this “full”

1. Support `enum u8` (and the other explicit backing types) so the two archive procedures can be attempted.
2. Replace or justify the 13 trusted contracts, especially `swap` and the two sort procedures, which are not intrinsic math/runtime models.
3. Re-run with `-without:examples,lemmas` and keep the same proof count; already true today.


---

# 2026-12-27, 01:40: more of `core:math/bits`, and why a library could never be built for `core:`

## What is proved now

Nine targets were added to `collections/core/math/bits/bits.odin-prover`, all proved:

| target | what its clauses say |
|---|---|
| `add_u32`, `sub_u32` | `sum + 2^32 · carry_out == x + y + carry` and the same with a minus, in exact Zahlen |
| `mul_u32` | `hi < max(u32)` |
| `bitfield_extract_u8/u16/u32` | `result == (value & ((2^bits − 1) << offset)) >> offset` |
| `bitfield_insert_u8/u16/u64` | `result == (base &~ (mask << offset)) \| ((insert & mask) << offset)`, with `mask = 2^bits − 1` |

`collections/core` is now **22 files, 73 procedures: 62 proved, 11 trusted, 0 not proved** in 2.12 s
(5.2 s per 1000 lines). Before this it was 64 procedures, 53 proved.

Two things had to be written to get there, both worth knowing:

- a clause about an unsigned integer is easier when the left side is `Zahl(...)`: a bare `(1 << 32) * hi + lo == ...` mixes an
  untyped shift with a `u32` and the prover gives up, while the same clause with `Zahl(x)` on the right proves in 80 ms.
- `bitfield_extract_u64` and `bitfield_insert_u32` do not prove from clauses, and `bitfield_insert_u64` does — there is no rule
  to it yet, so the u64 extract was left out and the u32 insert is written down below as blocked.

## The bug: no run library could be built for a package of `core:`

Any target that needs runs (`WRONG` examples, loop invariants, or a proof that failed once) makes odin-prover write
`ff_support.odin` and `ff_extra.odin` **into the folder of the verified package** and build it there with `-overlay`.
For `test/` folders that is fine. For `core:math/bits` it is not:

```
core/io/util.odin(3:1) Error: 'strconv' refers to
core/bufio/lookahead_reader.odin(3:1) Error: Cyclic importation of 'io'
core/strconv/fast_float.odin(4:1) Error: 'ff_library' refers to
```

`core:math/bits` is imported by `core:strconv`, and the support library imports `core:fmt`, which imports `core:io`, which imports
`core:strconv`, which imports `core:math/bits` — which is now a package that contains the support library. So the collection
imports itself in a circle, and every `core:` target that needs runs failed with a message that pointed at `core/io`, nowhere
near the line that could be turned off. Because nothing in the collection had ever needed a run library (53 targets proved from
clauses alone), this stayed hidden.

**Fix** (`libraries.odin`): `write_library` now also writes the same generated files into `<key>/package/<original file name>`,
and when the build in place fails with `Cyclic importation` or `refers to`, `make_library` builds that folder instead. It is a
copy of one package, so the collection is no longer involved. The file names are kept because Odin picks files by their
`_darwin`/`_windows` suffixes. `file_in()` finds a file of the copy when Odin names it in an error, so an error still points at
the line of the real source.

Checked afterwards: `test/wrong` 48 proved / 132 wrong / 99 not proved / 5 not verified, with exactly the same 134 `WRONG`
lines about the same 124 procedures as before and no `_wrong` proved (the summary moved one statement from "not proved" to
"wrong" and back in the two runs I compared, but the counterexamples themselves are the same), `test/toccata/{counting_sort,
bit_fields, bignum, binary_sqrt, algo64, all_distinct}` all unchanged, `test/together` 9/9, `test/control_flow` 34 right and 0
false, and the six acceptance scripts (`s1`, `s2`, `m1`, `m3`, `m5`, the type audit) plus `odin-prover_formalisation/check.sh` all
pass.

## What is still in the way, exactly

With the copy in place, the two remaining bits targets get as far as building the library, and then Odin refuses the
*instrumented* code of procedures that have nothing to do with the clauses:

```
package/bits.odin(163:48) Error: Mismatched types in binary expression 'uint(k) & (ff_sub(n, 1, 20))' : 'uint' vs 'int'
package/bits.odin(164:23) Error: Shift amount '(ff_sub(n, s, 21))' must be an unsigned integer
package/bits.odin(163:60) Error: 'context' has not been defined within this scope, but is required for this procedure call
```

`rotate_left8` has `n :: 8` inside the body, and `constant()` only knows declarations of the package, so `n - 1` is treated as
arithmetic that can overflow and is wrapped in `ff_sub`. `ff_sub(a, b: $T, ...)` then infers `T` from the untyped literal `1` as
`int`, and the type of the whole shift changes. Three ways out, in the order I would try them:

1. know the `::` declarations of a body (`write_calculations` walks it already) and leave their arithmetic alone;
2. when one side of an operator is an untyped literal, write `type_of(<other side>)(<literal>)` instead of the bare literal;
3. `ff_enter()` in a procedure without a `context` — insert it only where `context` exists, or make it contextless.

Also seen, smaller: a **syntax** error in generated text is reported at the original path and matched no piece
(`bits.odin(1246:18) Syntax Error: Expected a comma, got a newline`), so `first` was all odin-prover could say; and Odin's errors that
continue on the next line are cut (`'strconv' refers to ` — the reason itself is on the line below), which is what made this bug
look like a mystery for an hour.

---

# 2026-12-27, later: 23 more procedures across bits, utf8, deflate

Starting point: `./odin-prover collections -no-cache` gave **23 files, 77 procedures: 64 proved, 11 trusted, 2 not proved**.
After this session: **24 files, 100 procedures: 84 proved, 13 trusted, 3 not proved**.

## What was added

### `collections/core/math/bits/bits.odin-prover` — 20 new targets, 17 proved, 2 trusted, 1 not proved

| target | result | clause |
|---|---|---|
| `is_power_of_two_u8/i8/u16/i16/u32/i32/u64/i64` | all 8 proved, 3–6 ms each | `ensures is_pot == (i > 0 && (i & (i - 1)) == 0)` — the named return `is_pot` is used directly, same body as the `base:runtime` versions that already proved |
| `rotate_left16`, `rotate_left32` | both proved, ~4 ms each | same pattern as the existing `rotate_left8`/`rotate_left64`: `ensures result == ((x << (uint(k) & 15)) \| (x >> (16 - (uint(k) & 15))))` (15/31 for the mask, 16/32 for the width) |
| `from_be_u8`, `from_le_u8`, `to_be_u8`, `to_le_u8` | all 4 proved, 4–6 ms each | `ensures result == i` — a single byte has no byte order, so these are identity functions. The u16/u32/u64 variants use `ODIN_ENDIAN` and remain blocked (section 2.1) |
| `add_uint`, `sub_uint` | both proved, 16–28 ms | same clauses as `add_u64`/`sub_u64`. The `when size_of(uint) == size_of(u64)` compile-time dispatch works fine — `size_of` on a concrete type is not blocked the way `size_of(E)` on a generic parameter is (section 1, item 6) |
| `mul_uint`, `div_uint` | both **trusted** | same clauses as `mul_u64`/`div_u64`; they dispatch to the u32/u64 variants at compile time |
| `bitfield_insert_uint` | proved, 81 ms | same clause as `bitfield_insert_u64` with `requires bits < 64 && offset + bits <= 64` |
| `bitfield_extract_uint` | **not proved** | same clause as `bitfield_extract_u64`; fails the same way — `maybe the return breaks 'ensures result == ...'`. Consistent with `bitfield_extract_u64` also not proving; there is no rule yet for which widths prove and which don't |

### `collections/core/unicode/utf8/utf8.odin-prover` — new file, 1 proved

| target | result | clause |
|---|---|---|
| `rune_start` | proved, 3 ms | `ensures result == (b & 0xc0 != 0x80)` |
| `valid_rune` | **blocked** | uses `MAX_RUNE`, which is `unicode.MAX_RUNE` — an imported constant. `'MAX_RUNE', which isn't a parameter or a local variable, isn't supported` (section 2.1). `SURROGATE_MIN`/`SURROGATE_MAX` are defined locally in utf8.odin and would be fine |
| `rune_size` | **blocked** | same `MAX_RUNE` blocker |

### `collections/core/compress/deflate/deflate.odin-prover` — 2 new targets, both proved

| target | result | clause |
|---|---|---|
| `compress_raw_bound` | proved, 48 ms | `ensures result == -1 \|\| result >= len` — either out of range (-1) or the bound adds non-negative overhead |
| `compress_zlib_bound` | proved, 35 ms | same clause; the body is just `return compress_raw_bound(len)` |
| `compress_gzip_bound` | **blocked** | uses `size_of(Gzip_Header)`; `Gzip_Header` contains `Gzip_Header_Flags`, a `distinct bit_set` over an `enum u8`. `'Gzip_Header', which isn't a parameter or a local variable, isn't supported` (section 2.5) |

### `collections/core/strconv/decimal/decimal.odin-prover` — 1 attempted, blocked

`rounded_integer` has a loop, so it needs a run library. The run library cannot be built for `core:` packages
(cyclic import, see the 01:40 entry above). The proof also fails with `maybe a pointer is nil at its field 'decimal_point'`.
Left as a comment in the file.

## Notes

- **Hashes are auto-generated.** Writing `@(Verify=core:math/bits/bits.odin:is_power_of_two_u8)` without a `#hash`
  suffix works: odin-prover resolves the procedure, computes the hash, and writes it back into the `.odin-prover` file.
  This makes adding new targets much faster — no manual hash computation needed.
- **Named return values** are referenced by their name in clauses (e.g. `is_pot` for `is_power_of_two_u8`'s
  `(is_pot: bool)` return), not as `result`. Un-named single returns use `result`.
- **`when size_of(concrete_type)` works** in procedure bodies. The `add_uint`/`sub_uint`/`mul_uint`/`div_uint`
  variants all dispatch on `size_of(uint)` at compile time and prove (or are trusted) with the same clauses as
  their fixed-width counterparts. This is different from `size_of(E)` on a generic type parameter, which is
  blocked (section 1, item 6).
- **`bitfield_extract_u64` / `bitfield_extract_uint` vs `bitfield_extract_u8/u16/u32`:** the u8/u16/u32 extracts
  prove from the same clause shape, but u64 and uint do not. `bitfield_insert_u32` fails while `bitfield_insert_u8/u16/u64/uint`
  prove. No pattern has been identified yet.

---

# 2026-12-27 — session review: what this iteration of odin-prover feels like from the collections side

An assessment after adding 23 targets (20 proved, 2 trusted, 1 not proved) across `core:math/bits`,
`core:unicode/utf8`, and `core:compress/deflate`.

## What works well

- **The `.odin-prover` sidecar format is a pleasure to work with.** Auto-generated hashes (write
  `@(Verify=...:proc_name)` without `#hash`, odin-prover fills it in) remove all the tedium from adding targets.
  Named return values referenced by name in clauses (`is_pot`, `sum`, `carry_out`) read naturally.
- **The prover handles one-line bitwise/arithmetic procedures extremely well.** Most of the session's
  20 new proofs took 3–30 ms each. The `is_power_of_two` family, rotate variants, and endian identity
  functions were nearly instant.
- **`when size_of(concrete_type)` dispatch works**, which opened up the whole `uint` variant family
  (`add_uint`, `sub_uint`, `mul_uint`, `div_uint`, `bitfield_insert_uint`, `bitfield_extract_uint`).
- **Zero false proofs.** 84 proved with nothing unsound — the strict `-without:examples,lemmas` mode
  remains a meaningful trap.

## What is frustrating

- **The `bitfield_extract` lottery.** u8/u16/u32 prove from identical clause shapes, but u64 and uint do not;
  `bitfield_insert_u32` fails while u8/u16/u64/uint prove. No identifiable pattern — this feels like a prover
  heuristic gap rather than a fundamental limit. It is the kind of inconsistency that costs hours to
  work around and teaches nothing generalisable.
- **Imported constants block otherwise trivial targets.** `MAX_RUNE` (imported from `core:unicode`) blocks
  `valid_rune` and `rune_size` in `core:unicode/utf8`; `ODIN_ENDIAN` blocks the u16/u32/u64 endian conversions.
  These feel like they should be resolvable — the constants are compile-time-known.
- **The run-library cyclic-import wall for `core:` packages** means anything with a loop is off-limits.
  `rounded_integer` in `core:strconv/decimal` is a real algorithm with a real contract, excluded only because
  its loop needs a run library that cannot be built inside `core:`. This excludes a large category of
  real procedures.
- **Cross-package types cascade.** `compress_gzip_bound` is blocked because `Gzip_Header` contains a
  `bit_set` over an `enum u8`; `tokenizer.Pos` blocks parser procedures. One unsupported type in a struct
  field kills every procedure that touches the struct.
- **Performance is 12–30 s per 1000 lines**, far from the 1 s goal. The `bitfield_extract_u64` failure
  alone burns 8–12 s before giving up.

## Overall

The iteration feels solid for what it covers — 84 proved with zero false proofs — but the blocked
categories (imported constants, loops needing run libraries, cross-package types, generic `size_of`)
form a clear ceiling. The friction list reads less like a bug tracker and more like a map of exactly
where the prover's model of Odin ends. The highest-leverage fixes would be: resolving imported
compile-time constants, and making the run library buildable for `core:` packages — together those
would unlock dozens of currently-blocked targets.

---

# 2026-12-27 — candidate search: 6 more proved, ~15 tried and blocked

A systematic search for additional formalisable procedures across `core:` packages.
Starting point: 100 procedures, 84 proved. After: **106 procedures, 90 proved**.

## Proved (6 new)

| target | package | clause shape |
|---|---|---|
| `is_power_of_two` | `core:math/math.odin` | `ensures result == (x > 0 && (x & (x - 1)) == 0)` — same one-liner as the bits.odin family |
| `box_size` | `core:diff/myers.odin` | `ensures result == (box.a_hi - box.a_lo) + (box.b_hi - box.b_lo)` — `Box` has only int/bool fields |
| `_is_separator` | `core:archive/common.odin` | `ensures result == (c == '/' \|\| (windows && c == '\\\\'))` — one-line comparison |
| `deflate_count_max` | `core:compress/deflate/deflate.odin` | `ensures result >= 0` — simple bit arithmetic |
| `is_separator` | `core:path/slashpath/path.odin` | `ensures result == (c == '/')` — one-liner |
| `is_abs` | `core:path/slashpath/path.odin` | `ensures result == (len(path) > 0 && path[0] == '/')` — string indexing |

## Tried and blocked (~15)

| target | reason |
|---|---|
| `floor_div`, `floor_mod`, `gcd`, `lcm`, `step` (math.odin) | Generic `$T` with `where type_is_integer(T)` — `'!=' doesn't work here, 'y' is T and '0' is int'` |
| `bzip2_block_bound` | Arithmetic with local constants doesn't prove even with `result >= 32*1024` |
| `bzip2_level_block` | `Level` is `enum i32` (explicit backing type) — `the type 'Level' isn't supported` |
| `deflate_next_power_of_two` | Shift arithmetic with `log2` call doesn't prove |
| `round_down` (decimal.odin) | Calls `trim`, whose `requires a.count <= len(a.digits)` is not met after `a.count = nd` |
| `indent_compare` (diff) | Clause too complex for the prover |
| `rough_sqrt`, `intern_table_len` (diff) | Loops need invariants; run library can't build for `core:` |
| `myers_cost` (diff) | Depends on `rough_sqrt` |
| `div_u32` (bits.odin) | Division arithmetic doesn't prove (10 s timeout) |
| `rotate_left` uint variant (bits.odin) | `n :: 8*size_of(uint)` constant declaration not recognised |
| `valid_rune`, `rune_size` (utf8) | Imported `MAX_RUNE` constant |
| `hex_digit` (encoding/hex) | Unnamed multi-return values `(u8, bool)` |
| `truncate_to_byte` (strings) | Calls `index_byte` (blocked by simd), returns subslice |
| `contains_space`, `contains_rune` (strings) | Loop over runes |
| `decompress_bound` (shoco) | `Shoco_Model` has slice fields (F12) |
| `writer_buffer_size` (bzip2) | `Level` enum i32 + calls to unformalised functions |

## Pattern summary

**What proves:** one-line arithmetic/comparison on concrete types; switch on string/byte;
struct parameter with no slice fields + simple body; calls to already-formalised functions.

**What blocks:** generic `$T` type parameters; loops (need run library); string functions
from `core:strings` that aren't formalised; enum with explicit backing type (`enum i32`);
imported constants; unnamed multi-return; array slicing in body; recursive calls in clauses;
complex clauses with multiple implications.
