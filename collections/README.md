# Collections — Formalization Status of Odin's `core:` and `base:` Libraries

This directory contains `.odin-prover` sidecar files that formalise procedures from Odin's standard
library. Each `@(Verify=...)` block attaches `requires`/`ensures`/`invariant` clauses to a procedure
in the corresponding Odin source file, and the odin-prover prover checks them.

**Run everything:**

```sh
./odin-prover collections -no-cache -all
```

**Current totals (2026-12-29):** 40 files, **177 procedures, 164 proved and 13 trusted**.

---

## Coverage by Package

### `base:` — Odin compiler runtime (6 proved / ~439 total procedures)

| File | Proved | Trusted | Blocked | Targets |
|---|---|---|---|---|
| `base/runtime/internal.odin` | 6 | 0 | ~433 | `align_forward_*`, `is_power_of_two_int/uint/uintptr` |

**Coverage: ~0.5%.** The `base:` package is the Odin compiler's runtime support code — memory
management, allocator internals, OS interfaces, compiler intrinsics. Almost every procedure uses
`rawptr`, `transmute`, generic types, `foreign` declarations, or compiler builtins. See
[`base/FRICTIONS.md`](base/FRICTIONS.md) for the full file-by-file analysis.

### `core:` — Odin standard library (158 proved, 13 trusted)

| Package | File | Proved | Trusted | Not proved | Key targets |
|---|---|---|---|---|---|
| `core:archive` | `internal.odin` | 4 | 0 | 0 | `_clean_member_path`, `_unix_type_bits`, `_dos_attributes_from_unix`, `_unix_mode_from_dos` |
| `core:archive` | `common.odin` | 1 | 0 | 0 | `_is_separator` |
| `core:bytes` | `bytes.odin` | 5 | 0 | 0 | `equal`, `has_prefix`, `has_suffix`, `is_null`, `is_space` |
| `core:compress/bzip2` | `compress.odin` | 4 | 0 | 0 | `compress_bound`, `writer_buffer_size`, `bzip2_level_block`, `bzip2_block_bound` |
| `core:compress/deflate` | `common.odin` | 2 | 0 | 0 | `log2`, `deflate_round_up_divide` |
| `core:compress/deflate` | `deflate.odin` | 3 | 0 | 0 | `compress_raw_bound`, `compress_zlib_bound`, `deflate_count_max` |
| `core:compress/lz4` | `compress.odin` | 1 | 0 | 0 | `lz4_length_extra` |
| `core:compress/shoco` | `shoco.odin` | 1 | 0 | 0 | `compress_bound` |
| `core:crypto/_aes/ct64` | `ghash.odin` | 1 | 0 | 0 | `rev64` |
| `core:crypto/_aes/ct64` | `ct64.odin` | 1 | 0 | 0 | `rotr32` |
| `core:crypto/sha2` | `sha2.odin` | 8 | 0 | 0 | `SHA256_F1-F4`, `SHA512_F1-F4` |
| `core:crypto/x509` | `name_constraints.odin` | 1 | 0 | 0 | `_ascii_lower` |
| `core:diff` | `compact.odin` | 1 | 0 | 0 | `line_indent` |
| `core:diff` | `diff.odin` | 1 | 0 | 0 | `changes_size` |
| `core:diff` | `myers.odin` | 1 | 0 | 0 | `box_size` |
| `core:encoding/hex` | `hex.odin` | 1 | 0 | 0 | `hex_digit` |
| `core:encoding/asn1` | `asn1.odin` | 2 | 0 | 0 | `universal`, `context_specific` |
| `core:hash` | `hash.odin` | 6 | 0 | 0 | `djb2`, `sdbm`, `fnv32_no_a`, `fnv32a`, `fnv64_no_a`, `fnv64a` |
| `core:math/bits` | `bits.odin` | 40 | 2 | 0 | `add`/`sub`/`mul`/`div` (u32/u64/uint), `rotate_left*`, `is_power_of_two*`, `bitfield_*` incl. signed inserts; `mul_u64`, `div_u64` (trusted) |
| `core:math` | `math.odin` | 5 | 1 | 0 | `is_power_of_two`, `sign_bit_i16/i32/i64/int` (proved), `log2_f64` (trusted) |
| `core:math` | `math_basic.odin` | 0 | 3 | 0 | `exp_f64`, `ln_f64`, `sqrt_f64` (all trusted) |
| `core:math/rand` | `rand.odin` | 0 | 2 | 0 | `int_max`, `int_range` (trusted) |
| `core:odin/parser` | `parser.odin` | 1 | 0 | 0 | `is_package_name_reserved` |
| `core:odin/tokenizer` | `tokenizer.odin` | 2 | 0 | 0 | `digit_val`, `keyword_hash` |
| `core:path/slashpath` | `path.odin` | 2 | 0 | 0 | `is_separator`, `is_abs` |
| `core:slice` | `slice.odin` | 11 | 1 | 0 | `is_empty`, `linear_search`, `contains`, `prefix_length`, `fill`, `reverse`, `length`, `first`, `last`, `suffix_length`, `get`; `swap` (trusted) |
| `core:slice` | `hodgepodge_sort.odin` | 1 | 0 | 0 | `hodgepodge_insertion_sort` |
| `core:slice` | `sort.odin` | 0 | 2 | 0 | `sort_by_runtime`, `sort_by_constant` (trusted) |
| `core:strconv/decimal` | `decimal.odin` | 3 | 0 | 0 | `trim`, `assign`, `set` |
| `core:strconv` | `integers.odin` | 1 | 0 | 0 | `is_integer_negative` |
| `core:strconv` | `strconv.odin` | 1 | 0 | 0 | `_digit_value` |
| `core:time` | `time.odin` | 13 | 0 | 0 | Five floating-point duration conversions from microseconds to hours, `diff`, `duration_nanoseconds`, `duration_truncate`, `clock_from_seconds`, `clock_from_duration`, `clock_from_time`, `precise_clock_from_time`, `precise_clock_from_duration` |
| `core:time/datetime` | `datetime.odin` | 1 | 0 | 0 | `day_of_week` |
| `core:time/datetime` | `internal.odin` | 3 | 0 | 0 | `sign`, `interval_mod`, `adjusted_remainder` |
| `core:time/datetime` | `validation.odin` | 1 | 0 | 0 | `is_leap_year` |
| `core:strings` | `strings.odin` | 7 | 2 | 0 | `has_prefix`, `has_suffix`, `is_null`, `is_space`, `_trim_cr`, `trim_prefix`, `trim_suffix`; `index_byte`, `last_index_byte` (trusted, SIMD bodies) |
| `core:text/match` | `strlib.odin` | 3 | 0 | 0 | `is_cont`, `utf8_prev`, `utf8_next` |
| `core:text/scanner` | `scanner.odin` | 4 | 0 | 0 | `position_is_valid`, `lower`, `is_decimal`, `is_hex` |
| `core:text/table` | `table.odin` | 1 | 0 | 0 | `ascii_width_proc` |
| `core:unicode/utf16` | `utf16.odin` | 10 | 0 | 0 | `is_surrogate`, `decode_surrogate_pair`, `encode_surrogate_pair`, `encode`, `encode_string`, `decode`, `rune_count_in_slice`, `decode_rune_in_string`, `rune_count_in_string`, `decode_to_utf8` |
| `core:unicode/utf8` | `utf8.odin` | 4 | 0 | 0 | `rune_start`, `valid_rune`, `rune_size`, `encode_rune` |

---

## Blocking Points

These are the categories that prevent formalising more procedures. Full details with error messages
are in [`FRICTIONS.md`](FRICTIONS.md) and [`base/FRICTIONS.md`](base/FRICTIONS.md).

### 1. Generic type parameters (`$T`, `$E`, `where` clauses)

The prover cannot handle comparison or arithmetic operators on generic type parameters.

```
'!=' doesn't work here, 'y' is T and '0' is int'
'<' on these types isn't supported
```

**Affected:** `core:math` (`floor_div`, `floor_mod`, `gcd`, `lcm`, `step`, `remap`, all easing
functions), `core:slice` (most generic procedures), `core:bytes` (most procedures),
`base:runtime/core_builtin.odin` (all 110 procedures).

### 2. Loops needing run libraries

Any procedure with a loop that can't be proved from clauses alone needs a "run library" — generated
Odin code that executes the procedure with concrete inputs to find counterexamples. For `core:` and
`base:` packages, this library cannot be built due to cyclic imports.

**Affected:** `core:strconv/decimal` (`rounded_integer`, `round_down`, `shift_left`, `shift_right`),
`core:diff` (`rough_sqrt`, `intern_table_len`, `myers_cost`), `core:strings` (`contains_rune`,
`contains_space`, `rune_count`), most of `core:bytes` and `core:slice`.

### 3. Imported constants

Constants imported from another package cannot be resolved.

```
'MAX_RUNE', which isn't a parameter or a local variable, isn't supported
'ODIN_ENDIAN', which isn't a parameter or a local variable, isn't supported
```

**Affected:** `core:math/bits` (all `from_be_u16`/`to_le_u64` etc. — blocked by `ODIN_ENDIAN`),
`core:bytes` (`is_ascii_space` — blocked by `utf8.RUNE_SELF`).

### 4. Structs with slice fields (F12)

A struct containing a slice field cannot be used as a parameter or return type at all.

```
'Type', because it has the field 'params' of a type that can't be in a struct (like a slice), isn't supported
```

**Affected:** `core:compress/deflate` (`compress_gzip_bound` — `Gzip_Header` contains a `bit_set`),
`core:encoding/asn1` (`Cursor` has `remaining []byte`), `core:bytes` (`Buffer`),
`core:compress/shoco` (`Shoco_Model` has `[]u8`, `[]i8`, `[]Shoco_Pack` fields).
In odin-prover's own source: `Type`, `Attempt`, `Ast_Node`, `Type_Name`, `Enumeration`, `Recorded`,
`Bounds`, `Source_File` — this is the single biggest blocker for self-formalisation.

### 5. Enum with explicit backing type

```
the type 'Level' isn't supported    (Level :: enum i32)
the type 'uintptr' isn't supported
```

**Affected:** `core:compress/bzip2` (`bzip2_level_block`, `writer_buffer_size` — `Level :: enum i32`),
`base:runtime` (`is_power_of_two_uintptr` — `uintptr`).
Note: `enum u8` without explicit backing was fixed (O-015); `enum i32`/`enum u32` with explicit
backing remains blocked.

### 6. `rawptr` and `transmute`

Memory-walking code cannot be modelled.

**Affected:** virtually all of `base:runtime` (`mem_copy`, `mem_zero`, `memory_equal`,
`memory_compare`, `cstring_len`, `string_decode_rune`), `core:bytes` (`compare`, `index_byte`),
`core:strings` (`prefix_length`, `index`).

### 7. `u128` type

```
the type 'u128' isn't supported
```

**Affected:** `base:runtime/internal_i128.odin`, `base:runtime/udivmod128*.odin`,
`core:math/bits` (`bitfield_extract_u128`, `bitfield_insert_u128`, `mul_u64` internals).
In odin-prover's own source: `equations.odin:power_modulo`.

### 8. `simd` types

**Affected:** `core:bytes.index_byte`, `core:bytes.last_index_byte`, and transitively
`core:strings.index_byte`, `core:strings.last_index_byte`, `core:strings.truncate_to_byte`.

### 9. Unnamed returns resolved

Use `result0`, `result1` and so on. [hex_digit](core/encoding/hex/hex.odin-prover) binds the digit and success flag. [encode_rune](core/unicode/utf8/utf8.odin-prover) binds the four-byte array and its used length. The diagnostic now lists the available names.

### 10. Cross-package types

A type from another package used as a parameter or field blocks the procedure.

**Affected:** `core:odin/parser` (procedures taking `tokenizer.Pos`), `core:odin/ast` (procedures
taking `tokenizer.Token`).

### 11. `assert` execution bug (base: specific)

When verifying `base:runtime/internal.odin`, the `assert` call inside `align_forward_uint` is
executed rather than assumed. The `built_in_called` fix checks `declaration_of(name)` which only
searches the current file's declarations — the `@builtin`-marked `assert` in `core_builtin.odin`
(same package, different file) is not found.

**Affected:** `base:runtime` `align_forward_uint`, `align_forward_int`, `align_forward_uintptr`.

### 12. Array slicing in procedure body

```
'atoms[:]' isn't supported
```

**Affected:** odin-prover's own `witnesses.odin:is_atom_in`.

### 13. Recursive calls in clauses

A recursive procedure's own clauses can only reference it with its original parameters.

**Affected:** odin-prover's own `witnesses.odin:gcd`.

### 14. Package-level tables and `rodata`

```
'SPECIALS_TABLE', which isn't a parameter or a local variable, isn't supported
```

**Affected:** `core:math/bits` (`len_u8` — uses `len_u8_table`), `core:text/match`
(`index_special` — uses `SPECIALS_TABLE`), `core:math` (`factorial` — uses `@(static, rodata)` table).

### 15. Computed constant declarations in body

```
'n@rotate_left', which isn't a parameter or a local variable, isn't supported
```

**Affected:** `core:math/bits.rotate_left` (uint variant — `n :: 8*size_of(uint)`).
Note: literal constants like `n :: 8` in `rotate_left8` work fine. (The uint variant now
proves on 64-bit targets.)

### 16. Primitive aliases resolved

`Ordinal :: i64` is visible across files of the same package. [day_of_week](core/time/datetime/datetime.odin-prover) proves the exact weekday for positive and negative ordinals.

### 17. Contextual record literals resolved

[precise_clock_from_duration](core/time/time.odin-prover) passes `{_nsec=i64(d)}` directly to a procedure expecting a `Time`. The expected type supplies field types and zero values for omitted fields.

### 18. `int` shifts modelled without two's-complement wrap

`bits.bitfield_insert_int` (body identical in shape to the proved `bitfield_insert_i64`)
did not close in 13 s.

### 19. Signed bitfield extract sign-extension

`bits.bitfield_extract_i8/i16/i32/i64/int` compute in unsigned space and reinterpret;
three spec forms (case split, `Zahl` arithmetic, body restatement) all failed to close.
See `FRICTIONS.md` for the intended contract.

---

## What Proves Well

The patterns that consistently work:

1. **One-line arithmetic/comparison on concrete types** — `is_power_of_two_*`, `_is_separator`,
   `is_abs`, `deflate_count_max`, `rune_start`.
2. **Switch on string/byte** — `basic_name`, `new_name_of`, `digit_val`, `is_number_type`.
3. **Struct parameter with no slice fields + simple body** — `box_size` (`Box` has only int/bool),
   `atoms_in` (returns `[4]u64`), `time_of` (`Recorded_Try` has only scalars), `number`/`truth`
   (`Sample` with anonymous `enum u8`).
4. **Calls to already-formalised functions** — `is_built_in_call` calls `basic_name`;
   `compress_zlib_bound` calls `compress_raw_bound`; `odin_name` calls `without_file`.
5. **`when size_of(concrete_type)` dispatch** — `add_uint`, `sub_uint`, `mul_uint`, `div_uint`
   dispatch on `size_of(uint)` at compile time and prove with the same clauses as their fixed-width
   counterparts. (But `size_of(E)` on a generic parameter is blocked.)
6. **Named return values** referenced by name in clauses — `is_pot`, `sum`, `carry_out`, `quo`, `rem`.

---

## Adding New Formalisations

1. Find a procedure in the Odin source that matches the "what proves well" patterns above.
2. Create or edit the `.odin-prover` file in the corresponding `collections/` subdirectory.
3. Write `@(Verify=package:file.odin:proc_name)` **without** a `#hash` suffix — odin-prover auto-generates
   and writes back the hash.
4. Add `requires`/`ensures` clauses. Use the named return value (e.g. `is_pot`) for named returns,
   or `result` for one unnamed return. For multiple unnamed returns use `result0`, `result1`, etc.
5. Run `./odin-prover collections/<path> -no-cache -all` to verify.
6. If it proves, the hash is written back automatically. If blocked, document the reason as a comment
   in the `.odin-prover` file and in `FRICTIONS.md`.

See [`FRICTIONS.md`](FRICTIONS.md) for the full history of what was tried and what blocked it.
