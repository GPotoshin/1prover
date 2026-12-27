# Generic `core:slice` contracts

Five generic procedures from `core:slice`, kept as standalone copies so the contracts and bodies can be read together. The type parameters (`$A/[]$T`, `$T/[]$E`) are the real Odin polymorphism, not monomorphised versions.

| Procedure | Claim |
|---|---|
| `linear_search` | first index of `key`, or `-1` with a proof that no index holds it |
| `contains` | `exists k in 0..<len(array) :: array[k] == value` |
| `prefix_length` | the common prefix length, with the first differing position condition |
| `suffix_length` | the common suffix length, with the first differing position from the end |
| `fill` | every element becomes `value`, using the doubling `copy` loop |

`linear_search`, `contains`, `prefix_length`, and `suffix_length` need no handwritten loop invariant. `fill` needs none either; the proof uses the built-in `copy`/sub-slice facts.

## Result

```text
test/collections/slices/slices.odin   644.5 ms  5 proved
1 file, 5 procedures and lemmas: 5 proved
```

Strict `-without:examples,lemmas` is also 5/5. `try.sh` reports `5 right and proved, 0 false and not proved`.

## Omitted procedures

`playground/collections/slice_real` also contains `reverse` and `binary_search_by`. They are **not** copied into this positive test:

- `reverse` is true but unproved without a stored invariant; `slice_mono` has a `reverse_int_inv` variant that proves.
- `binary_search_by` uses `<==>`, which the clause parser rejects (`expected an operator or end of clause, got '<==>'`). It is a parser limitation, not a false claim.

Nothing was weakened to make the five included procedures pass.

Command:

```sh
odin run test/collections/slices -out:/tmp/slices_collection
ODIN_PROVER=<current-binary> sh playground/opus_codex/try.sh test/collections/slices
```
