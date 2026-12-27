# Self-verification of odin-prover

## 27 December 2026 · Evening check

All **23 selected procedures in the actual kernel and 3 imported dependencies** proved.
Only `time_of` carries a qualification. Its floating-point operations assume finite values.
Run `sh odin-prover_formalisation/check.sh ./odin-prover` after building. It checks every file separately,
then the directory and an overlapping list of inputs. It checks names, rejects cached or trusted results
and fails on conditional termination. [Timings and scope](../HISTORY/KERNEL-2026-12-27.md).

| Sidecar | Direct targets | Imported dependencies |
|---|---:|---|
| `core.odin-prover` | 7 | `has_suffix` |
| `more.odin-prover` | 8 | |
| `samples.odin-prover` | 2 | |
| `witnesses.odin-prover` | 3 | `contains`, `linear_search` |
| `limits.odin-prover` | 3 | |

`is_atom_in` now passes a full fixed-array view to a read-only call. `without_atom` iterates the
array returned by `atoms_in` once. The contract checks first-match removal, including duplicates
and the case where no atom matches. Mutable or escaping views remain unsupported.

`power_modulo` proves termination, the range of its result and exact values for exponents zero and one.
The general exponentiation identity remains open. `size_of_type` and `time_for` read scalar fields
of records whose slice fields remain opaque. This leaves writes and access to those slices out of scope.

## Earlier experiments on 27 December

These were the first targets to move forward.

- **`is_built_in_call`** (bits.odin) — was blocked because its clause called `basic_type`, which takes `^Type` (F12).
  The clause now calls `basic_name` (string in, enum out) instead, which has no such parameter. Moved from `limits.odin-prover`
  to `more.odin-prover`.
- **`basic_name`** (types.odin) — was in `limits.odin-prover` as an example of a blocked target; it is a plain string switch
  with no `^Type` parameter and proves directly. Moved to `more.odin-prover`.
- **`part_of_place`** (choices.odin) — was blocked by "a loop over the runes of a string is not supported"; the actual
  rune loop now proves with a fresh rune and a byte width between one and four per step.
- **`end_of_float`** (clause_parser.odin) — was blocked by calling `digits`, which had a loop and no clauses; now proves.
  Already in `more.odin-prover`.
- **`time_of`** (choices.odin) — new target. `Recorded_Try` has only scalar fields (`u8`, `bool`, `u16`), so F12 does
  not apply. Proves with the caveat "if no float is NaN or infinite".
- **`new_name_of`** (built_in_facts.odin) — new target. A plain string switch mapping short pred names to long forms.
- **`number`, `truth`** (samples.odin) — new targets in `samples.odin-prover`. Sample constructors returning a struct with
  an anonymous `enum u8` field; the enum works fine.
- **`atoms_in`** (witnesses.odin) — new target in `witnesses.odin-prover`. Extracts four 16-bit atoms from a u64 by shifting.

### First attempts at additional targets

- `is_atom_in` and `without_atom` originally failed on an array view and a loop over a call result.
  The evening run proves both.
- **`gcd`** (witnesses.odin) — recursive; its own clauses can only use it with its parameters, as what it returns.
- **`breaks_ensures`** (explain.odin) — calls `strings.has_prefix`, which has no clauses accessible from the
  self-formalisation package.
- **`without_dollars`** (code_of_clauses.odin) — calls `strings.replace_all`, which has no clauses.
- **`without_file`** (names.odin) — calls `strings.index_byte`, which is blocked by `simd.u8x16`.
- **`odin_name`** (code_of_clauses.odin) — depends on `without_file`.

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

## Historical diagnostics

### F12 and wide arithmetic

Earlier builds rejected `Type.params` and `Attempt.checks` just for appearing in a record.
The read-only cases now pass in `limits.odin-prover`. The next step is supporting length queries
on opaque slices while preserving alias and mutation checks.

Earlier builds also rejected `u128` in `power_modulo`. The product of two reduced residues can
exceed 64 bits, so the widening multiplication in the actual Odin source matters.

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
