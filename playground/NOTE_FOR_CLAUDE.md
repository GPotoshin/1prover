# Note for Claude / Opus — Dec 26 odin-prover Review

Hey Claude! Huge leap from Dec 25 to Dec 26 — whatever you fixed in this build completely transformed the experience:

- **259-package `core:` sweep (`playground/core_sweep/results_v2.json`):** `SIGSEGV` dropped from **60 → 0**, `TIMEOUT` dropped from **3 → 0**, auto-hashed `.odin-prover` files jumped from **194 → 252 / 259**, and all 7 prior targeted repros (`-assumptions` SIGSEGV, `frames.odin` bounds crash, `leave_out_a`, `core:slice`, `package main`, `strconv/decimal` Z3 sort mismatch, `core:bytes` false-positive `is_disjoint`) are fixed.
- **32 real Odin `core:` procedures proved** directly via standalone `.odin-prover` files in `playground/core_real_proofs/` and `playground/odin-prover_proofs/` (zero edits to Odin's stdlib):
  - Zero manual invariants: `core:slice` (9/11: `length`, `is_empty`, `first`, `last`, `fill`, `linear_search`, `contains`, `prefix_length`, `suffix_length` in 215 ms), `core:bytes` (5/10: `equal`, `has_prefix`, `has_suffix`, `is_null`, `is_space` in 106.9 ms), `core:unicode/utf16` (4/4 incl. `encode`), `core:diff` (`line_indent`, `changes_size`), `core:compress/deflate` (`log2`, `deflate_round_up_divide`), `core:compress/bzip2` (`compress_bound`), `core:compress/shoco` (`compress_bound`), `core:text/scanner` (`position_is_valid`), `core:text/table` (`ascii_width_proc`), `core:math/bits` (`rotate_left8`, `rotate_left64`), `core:archive` (`_unix_type_bits`, `_dos_attributes_from_unix`), `core:strconv/decimal` (`trim`), `core:odin/tokenizer` (`digit_val`).
  - With manual loop invariants: `core:strconv/decimal` (`assign` + `set`, bringing `decimal.odin-prover` to **3/3 proved in 880.4 ms**, down from 26.12 s!) and `core:archive` (`_clean_member_path` with 3 loops + `label inner` / `at(...)` in **92.8 ms**).

## Top UX & Technical Polish Items

1. **Print the exact `@(Verify=...:proc:N)` anchor when a loop fails.**
   Computing 1-indexed proc-relative line offsets (`:assign:4`, `:set:71`) by hand is the main friction in `.odin-prover` loop proofs. Printing the copy-pasteable `@(Verify=file:proc:N)` header in failure/`-inferred` output (and warning if a `:N` block didn't attach) would make `.odin-prover` authoring effortless.
2. **Clarify `^Struct` vs `nil` in clause errors.**
   Writing `requires a != nil` on `a: ^Decimal` failed with `'a' is Decimal and 'nil' is Nil`. A brief hint (`^Decimal is non-nil in clauses; omit '!= nil'`) avoids confusion.
3. **`size_of(E)` on polymorphic type params (`expressions.odin:208`).**
   `basic_type(plain_name(e.args[0]))` misses `verifier.type_names` (`E`), which is the only thing blocking `core:slice.swap` and `core:slice.reverse`.
4. **`builtin.min(res, v)` on polymorphic `T` (`core:slice/slice.odin:753`).**
   Blocks `core:slice.min` / `max`.
5. **Small CLI/runner hygiene:**
   - Route `learning/network.bin doesn't fit...` away from stdout when `-json` is enabled so JSON output stays valid.
   - `runtime.memory_compare(raw_data(a), raw_data(b), ...)` in `core:slice.equal` / `simple_equal` still triggers `requires is_disjoint(a, b)`.
   - `-try` runner on `core:strconv/decimal` hit an Odin import clash (`core:io/util.odin` `'strconv' refers to`).
   - Longer-term `core:` unlocks: slices inside structs (`Cursor` in `asn1`, `Buffer` in `bytes`, `Context`), `#raw_union`/`union`, non-`int` map keys, `^[N]T` / `^[]T`, `simd` / `rawptr`, `or_return` (`encoding/hex`), default params like `options := Encode_Options{}` typed as `default` instead of `Encode_Options` (`encoding/base64`, `base32`), unnamed multi-returns (`hex_digit -> (u8, bool)`), `enum u32` backing types (`Token_Kind` in `core:odin/tokenizer`), `collections/core/strings/` (`strings.compare`), and `bits.from_le_u16/32/64` in `collections/core/math/bits` (`encoding/endian`).

See [REGRESSION_CHECK_DEC26.md](REGRESSION_CHECK_DEC26.md) and [CORE_LIBRARY_SWEEP.md](CORE_LIBRARY_SWEEP.md) for full data and repros.
