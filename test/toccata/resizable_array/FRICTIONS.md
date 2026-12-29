# What was in the way

## Recheck on 28 December 2026

All five contracts prove. The constructor returns a header and a dynamic array. Callers pass both to the operations, keeping length, initialized storage and the dummy suffix visible to the prover. This changes the example API. Nested mutable slice fields still need kernel support. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

[resizable_array](https://toccata.gitlabpages.inria.fr/toccata/gallery/resizable_array.en.html): a record with `dummy`, `length` and room that doubles.
- Every procedure: `NOT VERIFIED in make_rarray: 'RArray', because it has the field 'data' of a type that can't be in a struct (like a slice), isn't supported`. The original's `rarray` *is* a record with its array inside, which is the point of the example.
- What it needs: a slice or `[dynamic]int` as a struct field, with `old(r.data)` and store facts about it — odin-prover has both for a slice parameter, and `binary_heaps` proves heapsort over a local `[dynamic]int`. The clauses are written and would then be checked.
- `make` and `append` are called `make_rarray` and `append_to` here, or Odin's own `make` and `append` would be hidden.

## The sweep of 2026-12-28, and what `-try` found

`./odin-prover test/toccata/resizable_array -all -no-cache` gives 5 propositions: 4 `not verified` (the struct, above) and `get` **wrong**. `-try` prints the state it breaks in:

- `get` — **wrong**: `Bounds check failed: 0 is out of range 0..<0`, with `r = &{dummy = 0, length = 1, data = []}` and `i = 0`. The `requires` (`0 <= i && i < r.length`) holds; `r.data[i]` is out of range because nothing says `r.length <= len(r.data)`.
- `set` — **not verified** in a proof, `writing through or retaining read-only slice 'r.data' isn't supported`; in `-try` it is **wrong**, `Bounds check failed: 0 is out of range 0..<0` for the same state as `get`.
- `append_to` — **wrong** twice: `r1.data[n1 + i] = r2.data[i]` is out of range for `r1 = &{dummy = 0, length = 0, data = [1]}, r2 = &{dummy = 0, length = 1, data = []}`, and the return breaks `ensures r1.length == old(r1.length) + r2.length` for `r1 = &{dummy = 0, length = 0, data = [1]}, r2 = &{dummy = 0, length = 1, data = [0]}`, which ends as `&{dummy = 0, length = 1, data = [0]}`: the loop copies `r2.data[0]` over `r1.data[0]` and the length is not what was promised.

Every one of those states has `length` out of step with `len(data)`, which none of the procedures here returns: `make_rarray` sets both, and the resizing procedures keep them in step. So the `wrong` verdicts are the missing representation invariant, seen from the other side — `tail_is_dummy` says `r.length <= len(r.data)`, and a clause cannot mention `RArray` at all, so it can never be required. The original's record with the invariant inside it is exactly what is needed, and it is the one thing odin-prover does not take.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/resizable_array -all -no-cache -jobs:1 -budget:20000`

- `append_to` — **not verified** — a clause can't use 'RArray', because the type of its field 'data' can't be in a struct: a slice
- `get` — **wrong** — it stops here, Bounds check failed: 0 is out of range 0..<0
- `make_rarray` — **not verified** — a clause can't use 'RArray', because the type of its field 'data' can't be in a struct: a slice
- `resize_to` — **not verified** — writing through or retaining read-only slice 'r.data' isn't supported
- `set` — **not verified** — writing through or retaining read-only slice 'r.data' isn't supported
