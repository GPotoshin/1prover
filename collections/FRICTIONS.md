# collections

What was in the way with `core:`, and what still is. What is proved is in the [README](README.md).

## Trusted

14 contracts are believed and not proved. Whoever uses them gets a note.

| | Why |
|---|---|
| `math`: `exp_f64`, `sqrt_f64`, `ln_f64`, `log2_f64` | functions with an error that nobody has proved here |
| `math/bits`: `mul_u64`, `div_u64` | the multiplication with 128 bits. `div_u32` isn't found within 8 seconds either |
| `math/rand`: `int_max`, `int_range` | random numbers |
| `slice`: `swap`, `sort`, `sort_by_runtime`, `sort_by_constant` | `swap` copies memory, and the sorts call it with a pointer to any type |
| `strings`: `index_byte`, `last_index_byte` | SIMD |

## Not possible yet

Tried again on 1 January 2027:

| Procedure | What 1prover says |
|---|---|
| `math`: `floor_div`, `gcd`, `lcm` | `'!=' on these types isn't supported`. They are for any type of integers (`where`), and have to be proved for each |
| `strings.rune_count`, `index` and others | a procedure of another package that has no contract yet |
| `bytes.is_ascii_space` | `utf8.RUNE_SELF` is a constant of another package |
| `math/bits.from_be_u16` and the others | `byte_swap` |
| `compress/deflate.compress_gzip_bound` | `size_of` of a struct with flags |
| `compress/shoco.decompress_bound`, `bytes.Buffer` | a slice in a struct |

These are refused no longer, and could get a good contract: `rotate_left`, `bitfield_extract_u64` and `bitfield_insert_u32` in `math/bits`, `rounded_integer` in `strconv/decimal` (it needs a pointer that isn't `nil`),
`contains_rune` and `contains_space` in `strings`, and `rough_sqrt` in `diff`.

## What had to be solved

- **A library for the runs in the middle of `core:`.** It needs `core:fmt`, and that needs `core:math/bits`, so a library for `bits` needed itself. Now it's made from a copy of the package.
- **Arithmetic with unsigned numbers.** `(1 << 32) * hi + lo == ...` mixes types. With `Zahl(x)` on one side it's exact, and proved in 80 ms.
- **Generic procedures** like `contains` and `fill` ask for `is_disjoint` only if they write.
- **Results without a name** are `result0`, `result1` and so on.
- **A type of another package in a struct**, `i128`, `u128`, enums with a type and numbers, `distinct` types, a slice of an array: all of that was refused in December, and isn't any more.
