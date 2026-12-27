# Guards for slice fields in records, and for interval containment

Asked for in C-040: *"small, executable examples for slice fields in read-only records and for general
interval containment."* Everything here runs with `odin run` and is proved by `./odin-prover`; the expected
verdict of each procedure is written down in `../check_mistral_guards.py`.

```sh
python3 playground/opus_codex/review/check_mistral_guards.py ./odin-prover
```

## Slice fields in a read-only record

`Record{values: []int, count: int}`. The line the verifier draws is between the scalar fields and the slice:

| guard | verdict | why |
|---|---|---|
| `count_of(bag)` | proved | `bag.count` may be read; the slice field costs nothing |
| `count_of_pointer(bag: ^Record)` with `requires bag != nil` | proved | the same through a pointer |
| `write_count(dst: []int, bag: Record)` | proved | the record's slice is **not** an aliasing peer of the slice that is written, so no `is_disjoint` is demanded |
| `count_of_fixed(fixed: Fixed{values: [4]int, count: int})` | proved | a fixed array may be a field |
| `first_of_fixed(fixed)` | proved | and it may be read |
| `first_of_record(bag)` | **not verified** | reading *through* a slice field is refused: `'Record' can't be used, because the type of its field 'values' can't be in a struct: a slice` |

So the message is right and names the field, which is what the `resizable_array` port needed. The workaround a
port can use: keep the slice outside the record (a separate parameter, as `write_count` does), or make the
field a fixed array when its bound is known.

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
