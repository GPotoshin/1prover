# odin-prover formalisation: frictions, and what was done about them

odin-prover proving things about its own source. The proof files are next to this one:

| file | what it is | state on 2026-12-27 |
|---|---|---|
| `core.odin-prover` | 7 small, stable targets (interval helpers, name tests, `is_source`, `output_for`) | 7/7 proved |
| `more.odin-prover` | interval subtraction, parser bounds, directory hashing, name tests, scalar-field reads | 8/8 proved |
| `samples.odin-prover` | Sample constructors (`number`, `truth`) | 2/2 proved |
| `witnesses.odin-prover` | monomial atom extraction (`atoms_in`) | 1/1 proved |
| `limits.odin-prover` | three targets that cannot be proved *yet*, one per unsupported feature | 0/3, on purpose |

Run them with the built binary, not with `./odin-prover` (that one does not exist in a fresh tree):

```sh
make && ./odin-prover odin-prover_formalisation -no-cache -all
```

`sh odin-prover_formalisation/check.sh /tmp/odin-prover-now` repeats the counts and the reasons below, so a
changed feature shows up as a changed line here rather than as a surprise somewhere else.

The numbers on 2026-12-27, with `./odin-prover -no-cache -all`:

| what | result | time |
|---|---|---|
| `./odin-prover odin-prover_formalisation` (the whole folder) | 22 procedures: 19 proved, 3 not verified (all on purpose) | 1.6 s for 4500 lines, **0.4 s per 1000** |
| `core.odin-prover` alone | 7 of 7 proved | — |

This is the fastest number in the project because the whole package is read once and the targets are small. A file in this
folder is read together with the others next to it, so `./odin-prover odin-prover_formalisation/more.odin-prover` also proves the seven
targets of `core.odin-prover`.

## What changed on 2026-12-27 (later session)

Four targets moved from blocked to proved, and two new targets were added:

- **`is_built_in_call`** (bits.odin) — was blocked because its clause called `basic_type`, which takes `^Type` (F12).
  The clause now calls `basic_name` (string in, enum out) instead, which has no such parameter. Moved from `limits.odin-prover`
  to `more.odin-prover`.
- **`basic_name`** (types.odin) — was in `limits.odin-prover` as an example of a blocked target; it is a plain string switch
  with no `^Type` parameter and proves directly. Moved to `more.odin-prover`.
- **`part_of_place`** (choices.odin) — was blocked by "a loop over the runes of a string is not supported"; the source
  now iterates bytes and it proves. Already in `more.odin-prover`.
- **`end_of_float`** (clause_parser.odin) — was blocked by calling `digits`, which had a loop and no clauses; now proves.
  Already in `more.odin-prover`.
- **`time_of`** (choices.odin) — new target. `Recorded_Try` has only scalar fields (`u8`, `bool`, `u16`), so F12 does
  not apply. Proves with the caveat "if no float is NaN or infinite".
- **`new_name_of`** (built_in_facts.odin) — new target. A plain string switch mapping short pred names to long forms.
- **`number`, `truth`** (samples.odin) — new targets in `samples.odin-prover`. Sample constructors returning a struct with
  an anonymous `enum u8` field; the enum works fine.
- **`atoms_in`** (witnesses.odin) — new target in `witnesses.odin-prover`. Extracts four 16-bit atoms from a u64 by shifting.

### Tried and blocked (2026-12-27, later session)

- **`is_atom_in`** (witnesses.odin) — slices an array in its body: `'atoms[:]' isn't supported`.
- **`without_atom`** (witnesses.odin) — loops over a call result: `a loop over something without a name isn't supported`.
- **`gcd`** (witnesses.odin) — recursive; its own clauses can only use it with its parameters, as what it returns.
- **`breaks_ensures`** (explain.odin) — calls `strings.has_prefix`, which has no clauses accessible from the
  self-formalisation package.
- **`without_dollars`** (code_of_clauses.odin) — calls `strings.replace_all`, which has no clauses.
- **`without_file`** (names.odin) — calls `strings.index_byte`, which is blocked by `simd.u8x16`.
- **`odin_name`** (code_of_clauses.odin) — depends on `without_file`.

The three remaining blocked targets are unchanged: `power_modulo` (u128), `size_of_type` (F12: `Type` has a slice
field), `time_for` (F12: `Attempt` has a slice field).

## Found by doing this, and fixed on 2026-12-27

### Two proof files in one package made the run library declare `FF_Place` twice

`running/support.odin` is copied into the run library as package `ff_library`, and so are the files of the verified
package. odin-prover's own `libraries.odin` declares `FF_Place`, `FF_Report` and `Explore` to read the report of a run
through the dynamic library, so both copies landed in one package:

```
libraries.odin:303: Redeclaration of 'FF_Place' in this scope
```

Only the layout matters across that boundary, never the name, so `running/support.odin` now says
`FF_Where_it_broke` and `FF_Broken_Report`, and `libraries.odin` notes that its two names mirror them. This is what
self-verification costs: the verified package is the same package as the support library, so every top-level name of
`support.odin` is a name that odin-prover's own source may not use.

**Still open, and worth a rule:** the collision is only visible when a library has to be built at all. `core.odin-prover`
proved everything from clauses alone, so no library was ever made, and the bug waited for the first target that needed
runs. Any user package that has a `FF_` name would hit the same wall.

### `ff_length` was put around the allocator of a `make`

The instrumentation wrapped every argument of a `make` after the type, and `make([dynamic]^Type, permanent_allocator)`
has an allocator there, so the library failed with

```
ff_support.odin(640:14) Error: Cannot convert untyped value '1 << 16' to 'Allocator'
```

which points into the support library and not at the line that caused it, so the piece could not be turned off and the
library never built. `ff_length` now does its check only `when type_is_integer(T)` and gives an allocator back
unchanged. A `make` whose length is an untyped constant is still a different story (see F13 below).

### The clauses of `minus` were wrong, and the examples said so

The first version of the `numbers.minus` contract claimed `x == max(i128) ==> result == max(i128)`, and the run library
answered with a counterexample at once: `minus(max, max)` is `min`. That is the whole point of runs, and it worked on
odin-prover's own code.

The good version is in `more.odin-prover` and proves in 110 ms. Writing it also showed why it needs five clauses: the
endpoints of an interval are **also** the values `min(i128)` and `max(i128)`, so `minus` saturates whenever an
intermediate value is an endpoint, even for inputs that are nowhere near the ends. The exact clause therefore has to
say `y != min(i128) + 1` — that is where `-y` becomes `max(i128)`, a sentinel that means "+infinity" to
`numbers.plus`. See "the sentinel problem" below.

## The sentinel problem (a design note, not a bug report)

`Interval` uses `min(i128)` and `max(i128)` as −∞ and +∞, and `numbers.plus` treats either endpoint as absorbing:
`plus(max, -5)` is `max`, not `max - 5`. Two consequences, both seen while writing the contract:

- Exact clauses about `plus` and `minus` cannot be written for ordinary finite inputs near the ends
  (`minus(max, 5)`, `minus(min + 1, min + 1)`).
- Any clause that mentions saturation has to repeat the sentinel conditions, which is why `minus` has five of them.

The users of these helpers are interval bounds, where a wider interval is safe, so nothing is unsound today. If it ever
matters, the fix is a struct with `is_infinite` and a direction, or an `Interval` whose endpoints are `i128` plus two
flags — not a change of `plus`.

## Still blocked, with the message that odin-prover prints

Each of these is in `limits.odin-prover`, so `./odin-prover odin-prover_formalisation/limits.odin-prover -all` reproduces them all.

### F12: a struct with a slice in it cannot be used at all

```
types.odin:267: NOT VERIFIED in size_of_type: 'Type', because it has the field 'params' of a type that can't be in a
struct (like a slice), isn't supported
```

`Type` has `params: []^Type`, and that one field makes **every** procedure that takes a `^Type` unverifiable:
`size_of_type`, `basic_type`, `type_of_sized`, `unique_type`, and through `basic_type` every clause that wants to call
it. The same applies to `Attempt` (attempts.odin), which has a `checks` slice field and blocks `time_for`:

```
attempts.odin:295: NOT VERIFIED in time_for: 'Attempt', because it has the field 'checks' of a type that can't be in a
struct (like a slice), isn't supported
```

This is the single biggest thing between odin-prover and a proof about its own type handling.

What would unblock the most, in order: (1) a struct with an unsupported field can still be a parameter as long as
clauses never read that field — the field is opaque, and reading it is the error; (2) `[]^Type` as an uninterpreted
sequence with `len` only; (3) real support for slices in structs, which is a much bigger job.

### F: `u128` is not a type the prover knows

```
equations.odin:105: NOT VERIFIED in power_modulo: the type 'u128' isn't supported
```

`power_modulo` is modular exponentiation modulo `PRIME = 2^61 - 1`, so `u64` would hold every value and the proof would
go through. The source uses `u128` for the widening multiply, so this is a real gap: either `u128` in the prover, or a
note that `u64` arithmetic is enough here.

### F13: an untyped constant in instrumented arithmetic

Found while the run library of `numbers.odin` was built: `{-1 << uint(type.length - 1), ...}` became
`ff_sub(1 << uint(ff_sub(type.length, 1, 4029)), 1, 4028)` and Odin refused it, because `ff_sub` is generic and cannot
take an untyped constant (`Cannot assign value ... of type 'int' to 'i128' in a structure literal`). The library build
turned those lines off, so it recovered, but the honest fix is to leave arithmetic with untyped constants alone, the
same way `is_written` already skips literals.

Related, from the same build: `defer ff.depth -= 1` inserted at the end of a procedure whose last statement diverges
gives `Unreachable defer statement`, and `ff_enter()` in a procedure without a `context` gives
`'context' has not been defined within this scope`. Both are instrumented-code shape problems; the build recovered from
both by turning the piece off, but each one costs a whole rebuild of the library.

## Resolved since the first version of this file (kept for the record)

- **A loop over the runes of a string is not supported, only a loop over its bytes.** No longer blocks
  `part_of_place` — the source now iterates bytes and the target proves.
- **A called procedure with a loop and no clauses cannot be executed.** No longer blocks `end_of_float` — it now
  proves with its real body.
- **A clause cannot call a procedure that is not supported.** No longer blocks `is_built_in_call` — the clause now
  calls `basic_name` (string in, enum out) instead of `basic_type` (which takes `^Type`, F12).

## Fixed since the first version of this file (kept for the record)

The first version of this log, on 2026-12-26, listed these as blockers. All three are gone; the claims were wrong by the
time they were read again, which is why this section exists.

- **`i128` and structs holding `i128` are unsupported.** No longer: `Interval` and both `i128` parameters of `plus`,
  `minus`, `union_of` and `is_inside` are proved.
- **Qualified calls (`strings.has_suffix(name, ".odin")`) cannot be parsed in clauses.** No longer: `is_source` proves
  from exactly that clause.
- **Global fixed-size arrays (`len(LIMITS)`) cannot be used.** No longer: `choices.output_for` proves with its real body.

Two older complaints were also about the tool rather than the language, and are no longer reproducible: `-only` no
longer prints unrelated `NOT VERIFIED` noise (the summary counters are filtered too), and the stale `learning/network.bin`
line is only printed when learning is actually asked for.
