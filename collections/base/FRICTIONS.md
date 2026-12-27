# `collections/base/`: what could be formalised, and what could not

Status on 2026-12-27 02:05, with `/tmp/odin-prover-now collections/base -no-cache`:
**1 file, 2 procedures: 2 proved, 0 not proved, 0 trusted** (45 ms).

```sh
./odin-prover collections/base -all -no-cache
```

| file | target | clause |
|---|---|---|
| `base/runtime/internal.odin` | `is_power_of_two_int` | `result == (x > 0 && (x & (x - 1)) == 0)` |
| `base/runtime/internal.odin` | `is_power_of_two_uint` | `result == (x != 0 && (x & (x - 1)) == 0)` |

Both proved on the first try in about 5 ms each. They are the first proved statements about `base:`, which is
smaller than it sounds: see below.

## Why `base` is almost empty of provable things

`base` is four packages (`builtin`, `intrinsics`, `runtime`, `sanitizer`), 52 files, and a scan of every procedure
between 3 and 26 lines that does not mention a pointer, a `transmute`, `raw_data`, `foreign` or `context` finds only
`runtime` — the compiler's own support code. What is left after that filter is still mostly out of reach:

- **`foreign` declarations** (`sanitizer/*`, `runtime`'s libc wrappers, `runtime/heap_allocator_*.odin`): nothing to
  prove, no body.
- **compiler intrinsics**: `builtin`, `intrinsics`, `core_builtin.odin` — the declarations are Odin itself.
- **code that walks memory**: `mem_copy`, `mem_zero`, `memory_equal`, `cstring_len`, `string_decode_rune` — all take
  `rawptr` and index `[^]byte`, which the prover does not model.
- **the map and allocator internals** (`dynamic_map_internal.odin`, `default_temp_allocator_arena.odin`): pointers,
  `uintptr` arithmetic and virtual memory calls throughout.
- **the 128-bit helpers** (`internal_i128.odin`): `floattidf`, `udivmodti4`, `divti3`… are real algorithms, but they
  need `u128`, which is not supported (see the same gap in `odin-prover_formalisation/FRICTIONS.md` and F9 on the board).
  `floattidf` alone would be a fine target once that exists.
- **`random_generator_chacha8.odin`**: pure `u32` arithmetic in principle, but the block function is written against
  `[]byte` and `rawptr` buffers, so it is the same wall.

## What had to be fixed to get even these two

`align_forward_uint`/`align_forward_int` (`(ptr + align-1) & ~(align-1)`) are the obvious next targets and they were
blocked, in order, by two different things:

1. **`assert` was executed instead of being assumed.** `base:runtime` declares `assert` and `ensure` itself, in
   `core_builtin.odin`, marked `@builtin` — so `find_procedure("assert")` found a real body and odin-prover tried to run it,
   including its `#caller_expression(condition)` default parameter:
   `NOT VERIFIED in assert: a value of another type isn't supported`, and then
   `align_forward_uint calls 'assert' on line 40, which has no clauses, so it is executed there`.
   In a `test/` folder this never happens because `assert` is not declared in the verified file.
   **Fixed** in `calls.odin`: `built_in_called` now also answers "Odin's own" for a declaration marked `@builtin`, and
   `execute_call` assumes the condition of `assert`/`ensure` early, because the name can be bound in the environment
   — which is why the switch further down was never reached. `test/wrong/own_names/own_names.odin` declares its *own*
   `assert` with no such mark, and it still is the user's (that test caught the first version of this fix, where I made
   the name unconditionally builtin: it turned `own_assert_wrong` into `NOT VERIFIED`, one procedure moved from
   `wrong` to `not verified`, and `test/wrong` said so).
2. **Bit-vector arithmetic about powers of two.** With `assert` assumed, the clauses
   `result >= ptr`, `result % align == 0`, `result - ptr < align` (given `align & (align - 1) == 0`) were not proved:
   55 s of Z3 per clause, then "maybe the return breaks". The step that is missing is `align & (align - 1) == 0` ⇒
   `align == 2^k`, which no clause says today. It is left in `base/runtime/internal.odin-prover` as a comment, so the next
   person starts where this stopped instead of from nothing.

## Numbers

- `collections/base`: 2 proved, 45 ms.
- Nothing else in the repository changed its verdict: `test/wrong` 48 proved / 132 wrong / 99 not proved / 5 not
  verified, `collections/core` 62 proved / 11 trusted, all seven acceptance scripts pass.

---

# 2026-12-27, later — exhaustive search for more base targets: none found

A systematic search of all 52 files in `base:` for additional formalisable procedures, looking for
any signature using only concrete scalar types (`int`, `uint`, `bool`, `byte`, `rune`, `f32`, `f64`,
`string`) with no pointers, slices, generics, `rawptr`, `transmute`, `foreign`, or compiler builtins.

**Result: zero additional candidates.** Every procedure in `base:` falls into at least one blocked category:

| file | procedures | blocker |
|---|---|---|
| `runtime/core_builtin.odin` (110 procs) | dynamic array infrastructure, `new`/`make`/`append`/`delete`, `card`, `assert`/`ensure`/`panic` | All use `$T`/`$E`/`$D` generics, `^` pointers, `[dynamic]` arrays, `rawptr`, or `#caller_expression`/`#caller_location` |
| `runtime/core_builtin_soa.odin` (67 procs) | SOA (structure of arrays) helpers | All generic over `$T`/`$E` with `^` pointers |
| `runtime/internal.odin` (46 procs) | `mem_*`, `memory_*`, `string_*`, `cstring_*`, complex/quaternion math, float conversion | `rawptr`, `transmute`, `cstring`, `complex`/`quaternion` builtins, `u128` |
| `runtime/core.odin` (11 procs) | `type_info_*`, `default_logger`, `default_context` | `^Type_Info`, `rawptr`, `^Context` |
| `runtime/error_checks.odin` (16 procs) | bounds/slice/matrix error handlers | All return `!` (never) or call trap functions |
| `runtime/print.odin` (8 procs) | `print_*`, `write_*`, `encode_rune` | `^int`, `[]byte`, `rawptr`, unnamed multi-return |
| `runtime/dynamic_map_internal.odin` (24 procs) | map internals | `rawptr`, `^Raw_Map`, `uintptr` |
| `runtime/dynamic_array_internal.odin` (6 procs) | array internals | `rawptr` throughout |
| `runtime/default_temp_allocator_arena.odin` (14 procs) | arena allocator | `^Arena`, `^Memory_Block`, `Allocator` |
| `runtime/default_allocators_*.odin` | nil/panic allocators | `rawptr`, `Allocator` |
| `runtime/random_generator*.odin` | ChaCha8 random | `[]byte`, `rawptr` buffers |
| `runtime/internal_i128.odin`, `udivmod128*.odin` | 128-bit helpers | `u128` not supported |
| `runtime/os_specific*.odin` | OS syscall wrappers | `[]byte`, `!` return, foreign calls |
| `runtime/heap_allocator*.odin` | heap allocator | `rawptr`, foreign calls |
| `runtime/entry_*.odin` | program entry points | assembly, foreign |
| `runtime/thread_management.odin` | thread-local cleaners | `Thread_Local_Cleaner` proc type |
| `builtin/builtin.odin` | compiler intrinsics | All `---` (foreign, no body) |
| `intrinsics/intrinsics.odin` | compiler intrinsics | All `---` (foreign, no body) |
| `sanitizer/*.odin` | address sanitizer | `rawptr`, `^$T`, generic `$T/[]$E` |

## Additional blockers confirmed this session

- **`uintptr` is not a supported type**: `is_power_of_two_uintptr` (a one-line wrapper around the proved
  `is_power_of_two_uint`) fails with `the type 'uintptr' isn't supported`.
- **`align_forward_uint` still blocked by `assert`**: even with a freshly rebuilt binary, the `assert` call
  inside `align_forward_uint` is executed rather than assumed. The `built_in_called` fix in `calls.odin`
  checks `declaration_of(name)` which only searches `verifier.file.decls` — the declarations of the file
  currently being verified. When verifying `internal.odin`, the `assert` declaration in `core_builtin.odin`
  (same package, different file) is not found, so `is_marked_builtin` is never consulted and the name
  falls through to being treated as a regular procedure. The fix needs `declaration_of` to search the
  entire package, not just the current file.
- **Complex/quaternion math** (`quo_complex32/64/128`, `mul_quaternion64/128/256`, `quo_quaternion64/128/256`):
  these use `real()`/`imag()`/`jmag()`/`kmag()` compiler builtins and floating-point arithmetic, which the
  prover models as exact reals — the clauses would need float-specific handling.

## Conclusion

The two `is_power_of_two` variants remain the only proved statements about `base:`. The package is
fundamentally the Odin compiler's runtime support code — memory management, allocator internals, OS
interfaces, and compiler intrinsics — and none of that is within the prover's current model. The
highest-leverage fixes would be: (1) making `declaration_of` search the whole package so `@builtin`
declarations in sibling files are recognised, unblocking `align_forward_*`; (2) `u128` support for the
128-bit helpers; (3) `rawptr` modeling for the memory operations.
