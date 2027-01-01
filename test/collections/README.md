# Small copies of `core:`

Procedures as in `core:bytes` and `core:slice`, short enough to read the claim and the code together. The contracts of the real ones are in [collections/](../../collections/README.md).

| Folder | Procedures | |
|---|---|---|
| [bytes](bytes/bytes.odin) | `has_prefix`, `has_suffix`, `equal_loop`, `index_byte_simple`, `last_index_byte_simple` | the last one has a `#reverse for` |
| [slices](slices/slices.odin) | `linear_search`, `contains`, `prefix_length`, `suffix_length`, `fill` | with the type parameters of Odin. `fill` doubles what is done with `copy` |

No loop in here needs an invariant.
