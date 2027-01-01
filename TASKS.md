# Tasks

What comes next, in this order. Whoever takes one writes a name next to it, and takes the line out when it is done. A task is done when its folder in `test/` is proved, its false claims in `test/wrong/`
aren't, both run in Odin, and `make checks` passes. [GUIDE.md](GUIDE.md) says how to work here.

## Features

1. **Fields of any type** (F12), and then **slices, strings and maps in structs** (F11, F13). One design for all of them. A field whose type isn't supported is an opaque value: it can be copied, and only
   comparing or using it is refused. A slice in a struct is its elements and its length, and a write to `b.items[i]` goes through a `Place`, as a write to a local part does today. That replaces `read_view`,
   `borrows_slices`, `unsupported_field` and `promotions` in `theorems.odin`. A result can then be a place in a parameter (`return a[1:]`), and `[][]T` comes with it. The test is 1prover itself:
   nearly every procedure of it has a `^Type` or a `^State`, and both have slices and maps in their fields. Where to look: `values`, `types`, `places`, `subslices`, `maps`.
2. **A procedure as a value** (F10): `less := proc(a, b: int) -> bool {...}`, procedures in structs, and `x->y()`. Where to look: `procedure_values`, `expressions`.
3. **Small ones**, each for itself:
   - constants of other packages, like `utf8.RUNE_SELF` (F6). `values`: `constant()`, and `names`
   - a `typeid` as a parameter, and with it `min(T)` (F7). `bits`: `built_in_call()`
   - `union { int, string }` without a name, and `struct #raw_union` (F8). `types`, `unions`
   - a part of a large fixed array: `f(buf[:])` works up to 16 elements
   - `a, b = b, a` for two slices, and `b := a` if one of them is changed
   - types that nobody has started with: `any`, `bit_field`, `matrix`, `cstring`, `f16`, `complex`
4. **Where a missing invariant belongs** (M4): print the exact `loop 2 { invariant ... }` for the contract.
5. **Questions 4 to 7 of the exercise sheet** in `test/primitive_recursion` (F14): Ackermann and the functions above it.
6. **What a loop over a map has seen.** No invariant can say it yet, so "the sum of all values" can't be said.

## Proofs that are missing

Every one is under "Still open" in the `FRICTIONS.md` of its folder, and all of them are in [test/STATUS.md](test/STATUS.md). These are worth the most:

- **Proofs that only work sometimes**: `best_seating` in `test/advent`, `extract_min` in both heaps, `explore` in `symbolic`, `algo3` in `maximum_subarray`, `compile` in `double_wp`, `sort` in `verifythis_fm2012_LRS`.
  They are found when nothing else runs, or with other random numbers. `-repeat` finds such proofs.
- **`distance` in `edit_distance`** was lost when the names of some variables changed. Names must not matter, so this is about Z3's order of things and not about the program.
- **Dekker and Malcolm** in `test/boldo` need two facts about floats, see its notes.
- **`is_prime` and the sieve**: a number that isn't prime has a factor up to its root.

## Looking for mistakes

- Contracts that say too little: `./1prover FILE -audit:mutations` for the files in `test/toccata`. A table of the mistakes that nobody notices, and for each if the result is really another one.
- `ensures result == f(x)` in the contract of `f` itself is proved and says nothing. Should that be a warning?
- More small programs with rules of their own, with only `requires` and `ensures`. They also teach the network. Never copy the text of a puzzle or its input.
- The rest of `core:`. In December a sweep over all 259 packages found slices in structs to be the most common reason for a refusal.

## Inside of 1prover

- **Memory.** Each package, each theorem and each attempt could have its own arena, so that what is given back is known from the code. Measure first what is allocated and how long it stays: most
  attempts are processes that end anyway.
- **One set of rules for operators.** What an operator of Odin needs, how it rounds and when it wraps is written once for the proofs and once for the runs. `checks/check_programs.py` compares them.
- **The network.** An invariant that somebody has written is in the list of candidates when the training data is made, so the network never learns to find one that is missing. And nobody has measured if it
  does better than the table of times alone.
- **Less code.** About 37,000 lines, and 32,500 in the last commit. Look for two parts that know the same thing.
