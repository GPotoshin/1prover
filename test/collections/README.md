# Collection proofs

Small, runnable contracts over Odin's collection types. These are standalone versions of `core:` procedures, not imports of the library implementation, so each claim stays readable.

| Folder | Claims | Status |
|---|---|---|
| [`bytes/`](bytes/README.md) | `has_prefix`, `has_suffix`, `equal_loop`, `index_byte_simple`, `last_index_byte_simple` | 5/5 normal and strict |
| [`slices/`](slices/README.md) | generic `linear_search`, `contains`, `prefix_length`, `suffix_length`, `fill` | 5/5 normal and strict |

Set `ODIN_PROVER` to the current binary and run `sh playground/opus_codex/try.sh test/collections/<folder>` for acceptance.
