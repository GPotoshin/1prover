# Guards for slice fields in records, and for interval containment

Run the Odin examples and check each verifier verdict and diagnostic with the following command.
The suite includes intentionally false claims and unsupported operations.

```sh
python3 playground/opus_codex/review/check_mistral_guards.py ./odin-prover
```

## Slice fields in a read-only record

`Record{values: []int, count: int}` carries an independent count and slice length.

| guard | verdict | why |
|---|---|---|
| `count_of(bag)` | proved | `bag.count` may be read; the slice field costs nothing |
| `count_of_pointer(bag: ^Record)` with `requires bag != nil` | proved | the same through a pointer |
| `write_count(dst: []int, bag: Record)` | proved | the record's slice is **not** an aliasing peer of the slice that is written, so no `is_disjoint` is demanded |
| `count_of_fixed(fixed: Fixed{values: [4]int, count: int})` | proved | a fixed array may be a field |
| `first_of_fixed(fixed)` | proved | and it may be read |
| `first_of_record` | wrong | A positive count permits an empty slice or a negative first element |
| `first_checked`, `last_checked`, `has_negative`, `two_lengths` | proved | Indexing, iteration and independent lengths work for read-only slices |
| `second_empty` | wrong | The first slice's length cannot justify indexing the empty second slice |
| `aliased_field`, `field_write`, `field_escape`, `dynamic_write` | not verified | Another parameter, a direct write or a local alias could change the contents |
| `last_byte`, `tail_bytes` | proved | A dynamic array supports element reads and a borrowed suffix |
| `header_length` | proved | A promoted slice field exposes its length even for pointer elements |
| `opaque_element` | not verified | The header provides no element model |

## Solver and layout checks

`checked_product` proves exact multiplication when the overflow flag is false.
`wrapped_product` drops that condition. The proof must fail, and the executable example
checks that doubling `max(i128)` returns −2. The sampler currently reports this claim as
`not proved`.

`middle` uses a half-open enum range and a read-only table with out-of-order keys.
`mutable_table` changes after initialization. The verifier must decline to fold it.
`packed_size` proves the size of an 18-byte packed record. `padded_size` requires
layout information the verifier does not have.

## General interval containment

`Interval{lo, hi: int}` as `[lo, hi)`, with `contains(i, x)` and `within(outer, inner)` as ordinary preds.

| guard | verdict | why |
|---|---|---|
| `contains`, `within` | proved | the preds unfold to their definition, no `use` or lemma needed |
| `transitive(a, b, c)` | proved | `within(a, b) && within(b, c) ==> within(a, c)` |
| `inherits(outer, inner, x)` | proved | `within(outer, inner) && contains(inner, x) ==> contains(outer, x)` |
| `next_is_inside(i, x)` | proved | `contains(i, x) && x + 1 < i.hi ==> contains(i, x + 1)` |
| `grows(i, j, x)` | proved | `within(j, i) && contains(i, x) ==> contains(j, x)` |
| `walk_range(lo, hi)` | proved | the loop invariant is `within(Interval{lo, hi}, Interval{lo, i})`, a struct built inside the clause |
| `triangle(n)` | proved | `0 + … + n == n * (n + 1) / 2` from two invariants, the range one being `0 <= i && i <= n` |
| `length_wrong(i)` | **wrong** | `i.hi - i.lo` overflows at `lo = min(int), hi = 0`; the tool prints the numbers. This is the same shape as odin-prover's own `interval_add_sound` bug |

Two boundaries worth knowing, both found while writing these:

- `hi + 1` in a clause overflows when `hi == max(int)`: a `for i in lo ..= hi` invariant written with
  `Interval{lo, hi + 1}` is rejected with the exact overflow, so half-open ranges are the ones to write.
- the invariant belongs **above** the `for`, not in its body; the message says so and names the line
  (`there is no loop right below, so only assert, use, label and ghost can be here`).

An unrelated type error in `main` takes a `_wrong` claim down from `wrong` to `not proved` (the sampling run
compiles the whole package), so keep `main` correct while the guards are being written.
