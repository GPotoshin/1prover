# Self-formalisation proofs

These focused examples exercise operations used by the kernel. The sidecars below check the actual implementation.

| Folder | Claim | Status |
|---|---|---|
| [`leave_out_int/`](leave_out_int/README.md) | `leave_out_int` builds/shrinks a dynamic slice and returns a sub-slice of bounded length | 1/1 normal and strict |
| [`word_operations/`](word_operations/words.odin) | Machine-word conversions, shifts, checked products, remainders and comparisons | 18/18 proved |

The [kernel sidecars](../../odin-prover_formalisation/FRICTIONS.md) target the original source.
The [negative word cases](../wrong/word_operations/words.odin) exercise the same operations.

Known-negative siblings stay in `playground/self_formalisation/`: `intervals` contains the false `interval_add_sound`, and `report_util` contains the unguarded `line_in_file`.
