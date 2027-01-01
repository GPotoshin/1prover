# base:

Six procedures from `base:runtime` are proved: `align_forward_int`, `_uint` and `_uintptr`, and `is_power_of_two_int`, `_uint` and `_uintptr`. Aligning needs a power of two and enough room to round up.

There isn't much more. What `base:` has is the inside of Odin: declarations without a body, `rawptr` and `cstring` (`memory_equal`, `cstring_len`), allocators, and the inside of maps. 1prover knows none of these.
The algorithms for 128 bits in `internal_i128.odin` are what could be tried next.

`assert` is declared in `base:runtime` itself. It was executed there like any other procedure once, and now `@builtin` says that it is Odin's. A procedure of your own with that name is still yours.
