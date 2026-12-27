# `core:bytes`-style contracts

Five small byte-slice procedures with the contracts that the corresponding `core:bytes` procedures should satisfy. The bodies are standalone versions, not copies of the library implementation; the point is to keep the claims and the proof small enough to read.

| Procedure | Claim |
|---|---|
| `has_prefix` | `result == (len(s) >= len(prefix) && forall k in 0..<len(prefix) :: s[k] == prefix[k])` |
| `has_suffix` | the same at the end of `s` |
| `equal_loop` | equal length and equal bytes |
| `index_byte_simple` | the first occurrence, or `-1` with a proof that no occurrence exists |
| `last_index_byte_simple` | the last occurrence, using Odin's `#reverse for` |

`equal_loop`, `index_byte_simple`, and `last_index_byte_simple` need no loop invariant at all. `has_prefix` and `has_suffix` are the interesting cases: they convert a byte-slice prefix to `string` and rely on the built-in slice facts, with no handwritten invariant.

## Result

```text
test/collections/bytes/bytes.odin   184.6 ms  5 proved
1 file, 5 procedures and lemmas: 5 proved
```

The same run with `-without:examples,lemmas` is also 5/5. `try.sh` reports `5 right and proved, 0 false and not proved`. `odin run test/collections/bytes` prints nothing and exits 0; its `main` covers empty, prefix, suffix, equal, repeated-byte, and boundary cases.

Command:

```sh
odin run test/collections/bytes -out:/tmp/bytes_collection
ODIN_PROVER=<current-binary> sh playground/opus_codex/try.sh test/collections/bytes
```

This folder was migrated from `playground/collections/bytes_real` after passing the focused acceptance run. It shows two things the Toccata ports do not: `#reverse for`, and zero-invariant contracts over byte slices and string conversion.
