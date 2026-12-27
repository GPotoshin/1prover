# Self-formalisation proofs

Evidence about odin-prover's own kernel, not a proof of the whole executable. Each folder copies one small helper and states only the property that is both true and useful.

| Folder | Claim | Status |
|---|---|---|
| [`leave_out_int/`](leave_out_int/README.md) | `leave_out_int` builds/shrinks a dynamic slice and returns a sub-slice of bounded length | 1/1 normal and strict |

Known-negative siblings stay in `playground/self_formalisation/`: `intervals` contains the false `interval_add_sound`, and `report_util` contains the unguarded `line_in_file`.
