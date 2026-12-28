# Self-verification of odin-prover

## 28 December 2026 · Three more kernel targets, and what actually blocks the rest

`sh odin-prover_formalisation/check.sh ./odin-prover` is green in all fourteen checks:
**61 direct kernel proofs, four proved imports and two trusted imports — 65 proved, 2 trusted**
(was 58 and 62). Three targets were added, none of them weakened to fit:

| Target | Contract | What made it possible |
|---|---|---|
| `values.odin:without_type` | `result == (value.type != nil && (value.kind == .Nil \|\| value.kind == .Member \|\| value.kind == .Literal))` | A `Value` **parameter** is a readable view; the three kinds that carry no type of their own can be named. |
| `packages.odin:can_try_again` | `result == (lemma.real == nil && (lemma.state == .Postponed \|\| lemma.state == .Not_Proved) && !lemma.is_wrong && !lemma.is_failure_in_cache)` | `^Theorem` loads for field-wise reads (13 ms). The 27 December note that "`^Theorem` still does not load" is too strong; see below. |
| `ieee.odin:ieee_predicate` | `result == (name == "fp_is_nan" \|\| name == "fp_is_inf" \|\| name == "fp_is_finite" \|\| name == "fp_is_negative_zero")` | Four string comparisons, no float reasoning. |

The boundary map below comes from about twenty further attempts this round. Each one
was tried, refused, and left out of the tree; the messages are quoted from the
09:44 binary.

**A `^T` parameter is a view, a `T` is a value, and that decides everything.** The
record is not the problem, the position is.
- `without_type(value: Value)` proves. `to_zahl(value: Value) -> Value` does not:
  `'Value' can't be used, because the type of its field 'type' can't be in a struct:
  'Type' has the field 'params', which is an array of structs`.
- `can_try_again(lemma: ^Theorem)` proves. `quick_job(theorem: ^Theorem) -> Theorem_Job`
  does not, even with `owner` kept out of the clause: `'Theorem' … field 'owner' …
  'Package' has the field 'arena', which is not supported`. `needs_others` fails the
  same way because `lemma.needs[lemma]` needs `^Theorem` as a map key.
- So `line_of`, `quick_job`, `answers_of` and `is_polymorphic` are blocked by value
  positions, not by `^Theorem` or `Type_Name` as such.

**`Type_Name` loads only while `length` is untouched.** `is_given` and
`is_just_a_name` read scalar fields and prove. `is_polymorphic` and
`is_about_naturals` need `type.arguments[i]`, an element of `[]Type_Name`, and that
forces the whole record: `'Type_Name' can't be used, because the type of its field
'length' can't be in a struct: 'Ast_Node' has the field 'type_name', which is not
supported`. The recursive `inside` dereference is not the blocker; the slice element
type is.

**Enums cross the boundary in one direction.** `same_or_not(op: tokenizer.Token_Kind)`
is refused with `the type 'tokenizer.Token_Kind' isn't supported`, while the clause of
`is_built_in_call` compares `basic_name(name) != .None` and proves. An imported enum
can be read in a clause but not appear as a parameter type.

**A clause may call a kernel procedure only if that procedure's own contract stays in
supported types.** `is_map`'s clause calls `is_map_type`, which needs nothing but
scalars. Three attempts failed in the same shape — `is_any_open` ("its clauses can't
use 'is_about_code', because it isn't supported"), `has_requires` ("… 'has_type_invariant'"),
`ieee_float` ("… 'is_float'") — and each of those callees windows a `^T` or a record by
value in its own contract. This refines the 27 December hazard note: the poisoning is
not about record parameters as such, it is about the callee's contract needing a value.

**`Term`, which is `^z3.Ast`, is not a type the prover can talk about**:
`the type '^z3.Ast' isn't supported`. Every helper in `formulas.odin`, and the
arithmetic half of `bits.odin` (`subtract_known`, `int_to_bits`, `known_bits`,
`bits_to_int`, `resize_bits`), is out for that reason alone — 54 procedures in
`formulas.odin`.

**Tried and refused this round, so nobody repeats it:** `same_or_not`, `to_zahl`,
`quick_job`, `needs_others`, `is_any_open`, `has_requires`, `is_about_naturals`,
`is_polymorphic`, `coerce` (needs `fitting`), `is_disproved_by`, `has_view_length`,
`is_chosen` (`strings.split_iterator` has no clauses), `enumerable` helpers over
`enumeration.aliases` (string-keyed maps), `fields_of` and `circle_of` (allocating),
`text_of_type_name` (`fmt`), `source_of_theorem` (writes the global `verifier`).

**Where the next proofs are.**
`python3 odin-prover_formalisation/coverage.py` prints how many of the kernel's
procedures each sidecar targets (61 of 1596 today) and `--list` prints every
untargeted one, by file. The largest files with no target at all are `guesses.odin`
(56 procedures), `products.odin` (54), `formulas.odin` (54, blocked by `Term`),
`statements.odin` (38) and `runs.odin` (36). The types that load today are `Interval`,
`Bounds`, `Type_Name` while its scalar fields suffice, `Name`, `Runs`, and
`Value`/`Theorem`/`Job`/`Check` as parameters with scalar fields only — plus strings.

## 28 December 2026 · Boundary examples for C-041

No new sidecar targets this round — the four remaining boundaries (`is_polymorphic`,
`answers_of`, `line_of`, `quick_job`) were re-tested against the 09:28 binary and stay
blocked, exactly as the section below lists. Instead, the two isolating example sets
C-041 asked for are in `playground/mistral/s5_boundaries/` (own folder, so the
`mistral_guards` suite stays untouched; `check.py` there runs `odin run` and compares
every verdict and diagnostic). Findings worth having on record:

- A record with **both** a slice-to-self and a pointer-to-self field fails to load,
  naming the slice field; each self-reference **alone** loads (`Node` as a length-only
  view, `Link` with working pointer reads). The combination, not the poison field, is
  what kills the `is_polymorphic` shape.
- Element reads of a recursive slice are refused when only its length is available;
  pointer-to-self reads work but the proof stops at termination without `decreases`.
- Iterating a fixed global is refused for **mutable, constant and `@(rodata)`** arrays
  alike (F6 still free); `len()` of a mutable global proves, and a single indexed read
  of a mutable global is refused — with `bump()` at runtime showing the initial values
  justify nothing, as C-041 warns.

## 28 December 2026 · Kernel follow-up to M-041

The uncached self-check now has **58 direct kernel proofs, four proved imports and two
trusted imports**. Run `sh odin-prover_formalisation/check.sh ./odin-prover` to check
each sidecar, the combined inventory, diagnostics, assumptions and trust notes.
The earlier entries below describe older builds.

| Target | What changed |
|---|---|
| `quotient_of` | On success with a nonzero divisor, `rest < a`. If the remainder still equals the initial value, every visited 16-bit chunk is zero. The loop index suffices. |
| `without_atom` | Removing a present nonzero atom strictly lowers the monomial. The clause calls `is_atom_in`, exercising the generic slice search that previously crashed Z3. |
| `name_of_result`, `is_proved_as_before` | A bounded record view follows by-value fields and promoted fields, including the nil checks on pointer owners. |
| `number_of_named_results`, `has_named_results` | The length of a promoted slice is visible even when the element type contains pointers. No element read follows from knowing that length. |
| `after_answers` | The proof covers complete and truncated responses. It relates the returned bytes to the original dynamic array and states the length using unbounded integers. The adjacent `answer_for` bounds check has runtime tests. The memory copy remains outside the proof. |
| `exact_function_named`, `is_exact_function` | A range of dense enum members indexes an explicitly read-only table. The contract identifies all five names and their results. |

The full containment clauses for interval addition, subtraction and multiplication
quantify over `Zahl`. Lower `min(i128)` and upper `max(i128)` mean unbounded
endpoints. A finite opposite endpoint may equal the same machine value. These
contracts allow conservative widening. They do not establish tightness.

**Remaining boundaries.** The checker rejects writes through borrowed fields and
does not transfer ownership of a returned subslice. Recursive element access in
`is_polymorphic`, mutable global iteration in `answers_of`, the imported AST
behind `line_of` and construction of `Theorem_Job` in `quick_job` remain open.
The exact layout calculation excludes ABI padding and custom alignment.
`index_byte` and `last_index_byte` remain the only trusted self-check imports.
`time_of` and `is_provable` still assume finite floating-point values.

## 27 December 2026 · Late night follow-up

Still **55 proved, 2 trusted** — no new targets this round, but `quotient_of`
(witnesses.odin-prover) is strengthened from one clause to five plus a loop invariant:
`rest <= a` (every `without_atom` step packs a nonzero chunk out and lowers the value,
carried by `invariant rest <= a` on the loop), `b == 0 ==> rest == a`,
`b == 0 && a == 0 ==> ok`, `b == 0 && a != 0 ==> !ok`, beside the original
`ok ==> b != 0 || a == 0`. The strict form `ok && b != 0 ==> rest < a` was tried and
stays open: it needs a ghost flag recording that a removal happened, which the
invariant alone cannot say (noted in the sidecar).

**Correction to the section below:** the clause-call poisoning hazard is **fixed** in
the current engine (binary of 23:07). `is_map`'s clause calling `is_map_type` and
`is_exact_type`'s clause calling `is_just_a_name` both prove green in the combined
run now; Astra had already added both targets and dropped the requires from
`is_map_type`/`is_list` after adding the nil checks to the kernel bodies themselves.
The hazard paragraph below describes the engine as it was at 22:43.

Walls observed at the 23:07 binary, each re-tested this round: `^Theorem` still does
not load (`owner` reaches `Package.arena`), so `name_of_result`, `line_of`,
`quick_job`, `is_proved_as_before`, `needs_separation` stay out; `Attempt` does not
load past its slice fields, so `after_answers` stays out; `Type_Name` still fails on
`is_polymorphic` (slice iteration plus `inside` dereference); `exact_function_named`
still hits "enum where int is expected"; `answers_of` still cannot iterate the global
`LIMITS` array. What does work now: `exists`/`forall` over slice fields of loadable
records (`is_provable`), clause calls with record parameters, and loop invariants on
those loops.

## 27 December 2026 · Predicates follow-up

**46 selected kernel procedures and 6 imported dependencies: 50 proved, 2 trusted.**
`predicates.odin-prover` adds five targets that the rebuilt engine's read-only views
make provable — scalar field reads through one pointer hop, nil tests and promoted
fields: `is_inductive` (unions.odin), `is_map_type` (maps.odin), `is_list`
(lists.odin), `is_known` (libraries.odin, reads a `Runs` by value) and `is_about_code`
(queue.odin, reads a `Check` by value). All five proved uncached with no notes;
`sh odin-prover_formalisation/check.sh ./odin-prover` is green in all eleven checks,
`make wrong` exits 0, and the combined `collections odin-prover_formalisation` run
shows nothing unproved.

One real finding, kept visible rather than contracted away: **`is_list` dereferences
`type.record` without a nil check** — without a precondition the prover answers WRONG
with the input `kind == .Pointer` and `record == nil`. The contract therefore states
`requires type == nil || type.kind != .Pointer || type.record != nil`. Whether that
state is reachable in practice is a question for the kernel, not for the sidecar.
`is_map_type` carries the same precondition for the same reason.

A hazard found while choosing targets, worth knowing before writing the next clause:
**a clause that calls a kernel procedure with a record parameter forces a full load
of that parameter's type, and the failed load poisons the read-only views of every
block in the same run.** `is_exact_type`'s clause calling `is_just_a_name` made
`is_just_a_name` itself fail in the combined run (it proves alone), and `is_map`'s
clause calling `is_map_type` broke `is_map_type` the same way. Clause calls are safe
for parameters whose types load fully (strings, scalars — `basic_name`,
`strings.has_suffix`); record parameters are not. Both targets were left out, with
the reasons written in `predicates.odin-prover`. Also left out: `is_polymorphic`
(iterates the `arguments` slice field and dereferences `inside`), `exact_function_named`
(an enum where an int is expected, as an array index), and the `^Theorem` readers
`name_of_result`, `line_of`, `quick_job`, `is_proved_as_before` (the view covers
promoted scalar fields such as `state`, but not pointer fields such as `owner`,
`lit`, `lemma` or record-valued ones such as `result`).

## 27 December 2026 · Kernel follow-up

**41 selected kernel procedures proved**. Four imported procedures also proved and two
imported SIMD byte searches remain trusted. The combined result is **45 proved, 2 trusted**.
`time_of` still assumes finite floats. The three name helpers retain the trust notes
listed below. Run `sh odin-prover_formalisation/check.sh ./odin-prover` for the
per-file, combined and overlapping inputs with the cache disabled.

- `views.odin-prover` adds seven proofs. Read-only views support nil tests,
  scalar fields through a nested pointer and promoted fields through `using`.
  Code must establish that both the outer and inner pointers are non-nil before
  a promoted read. Taking an address or writing through the view remains unsupported.
- `intervals.odin-prover` proves the type bounds in `limits_of`. Booleans have
  bounds [0, 1]. Unknown widths return `ANYTHING`. A full positional constant
  record is readable. A mutable global cannot supply a constant value.
- `core.odin-prover` proves that interval union has ordered endpoints when either
  input does. This gives `product_of` ordered endpoints even for an initially
  empty accumulator. It also proves exact zero when one factor is [0, 0].
  General product containment remains open. `numbers_test.odin` checks all
  2,025 small boxes plus overflow and unbounded endpoints.
- `report.odin-prover` proves `note_time`, including which metadata survives ties.
  The field named `time` no longer hides the import in `time.Duration`.
- `witnesses.odin-prover` relates `gcd` to the Euclidean recurrence on nonnegative
  inputs and proves when it is zero.

Open targets include `without_dollars` (allocating string replacement), `is_provable`
and `answers_of` (iteration over a slice field). The night check below predates these fixes.

## 27 December 2026 · Night check

All **31 selected procedures in the actual kernel and 6 imported dependencies** are verified, up from 23
and 3 at the evening check: 35 proved and 2 trusted. Only `time_of` carries a qualification (finite
floats), and only `index_byte` and `last_index_byte` are trusted, because their bodies are SIMD
(`simd.u8x16`), which the verifier cannot execute; the name helpers that prove through them say so in
their notes. Run `sh odin-prover_formalisation/check.sh ./odin-prover` after building. It checks every
file separately, then the directory and an overlapping list of inputs. It checks names, rejects cached
results and any trusted or qualified verdict other than the ones named above, and fails on conditional
termination. [Timings and scope](../HISTORY/KERNEL-2026-12-27.md).

| Sidecar | Direct targets | Imported dependencies |
|---|---:|---|
| `core.odin-prover` | 7 | `has_suffix` |
| `more.odin-prover` | 11 | `has_prefix` |
| `samples.odin-prover` | 2 | |
| `witnesses.odin-prover` | 5 | `contains`, `linear_search` |
| `limits.odin-prover` | 3 | |
| `names.odin-prover` | 3 | `index_byte`, `last_index_byte` (trusted) |

New since the late evening check:

- **`without_file`**, **`name_in_file`** (names.odin) and **`odin_name`** (code_of_clauses.odin) — the
  name helpers, previously blocked on `strings.index_byte` and `strings.last_index_byte`. Their clauses
  are now in `collections/core/strings/strings.odin-prover`, marked `trusted` with the full spec (result
  is -1 or an index of `c`, and no earlier, respectively later, occurrence exists). check.sh allows
  exactly these two trusted results and the `trusting ...` notes they put on the three helpers; every
  other verdict must still be proved and bare. `playground/opus_codex/review/check_collections.py` was
  updated to the new collection inventory (115 proved, 14 trusted) — it was already stale before this
  change because of other uncommitted collection sidecars in the tree.

New since the evening check, all proved without notes or cache:

- **`breaks_ensures`** (explain.odin) — was blocked because `strings.has_prefix` had no clauses reachable
  from this package; the clauses in `collections/core/strings/strings.odin-prover` closed that, and
  `has_prefix` is now verified as a dependency of this run. A call uses only the clauses of the callee,
  never its body (calls.odin), so a callee whose body is unsupported can still be used once its own
  clauses are proved somewhere.
- **`is_given`** (automatic_lemmas.odin) and **`is_name_byte`** (log.odin) — plain scalar reads and byte
  arithmetic; `b | 32` folds a capital into its lowercase.
- **`gcd`** (witnesses.odin) — the first recursive target. With `requires 0 <= a && 0 <= b` the clause
  `decreases b` proves termination (the recursive call is summarized by gcd's own clauses), together with
  `ensures b == 0 ==> result == a` and `ensures 0 <= result`.
- **`quotient_of`** (witnesses.odin) — a loop over the array returned by `atoms_in`, calling `is_atom_in`
  and `without_atom` through their proved clauses; `ok` is set only at the return after the loop.

### What makes a record parameter provable: the scalar view

`scalar_view` (theorems.odin) replaces a record parameter that fails to load with a synthetic record of
its scalar and enum fields only, but **only when every occurrence of the parameter in the body is a direct
field read** — the whole parameter may not be compared, passed on or written through. This is why
`size_of_type`, `time_for` and `is_given` prove, and why these do not:

- `has_only_values` (definitions.odin) compares `type == nil`: a whole-parameter occurrence, so the full
  `^Type` must load and fails on `params`.
- `is_just_a_name` (syntax_tree.odin) reads `type.length`, a `^Ast_Node`: not a scalar field, so it is
  not in the view.
- `is_exact` (clauses.odin) reads `value.kind` through the `using type: ^Type` field of `Value`: `kind`
  is not a declared field of the view.
- `gives_int` (definitions.odin) reads `pred.result_type.kind`: a nested record field, not a scalar.
- `is_proved` (theorems.odin) reads only `theorem.state`, but `Theorem` still fails to load (its field
  `owner` reaches `Package.arena`), and the scalar view did not apply.

### Still blocked targets, each with its cause

- `without_dollars` (code_of_clauses.odin) — calls `strings.replace_all`, which allocates; no clauses.
- `limits_of`, `product_of` (numbers.odin) — read the global `ANYTHING`, which is not a parameter or a local.
- `note_time` (report.odin) — `Spot` has a field of type `time.Duration`, a distinct type.
- `is_provable`, `answers_of` (choices.odin) — iterate `one.tries`, a slice field of a record, which stays opaque.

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
