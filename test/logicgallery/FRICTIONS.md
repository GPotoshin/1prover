# Frictions from porting the Logic Gallery

## Retest on 2026-12-26

The [current port](README.md) proves **80/80** on a local debug build from the 23:46 CET
sources. The same count holds with `-untrained -no-ideas`, with `-without:examples,lemmas`,
and across three seeds with `-stable:3`. All runs used `-all -no-cache -jobs:2`. No
termination caveats remained. This is a source snapshot result. The old binary below
predates the mutual recursion changes.

- **CNF.** The direct child calls in both NNF procedures and in distribution give the
  verifier a structural descent. Removing the recursive sums from `decreases` lets it
  find that descent. The size predicates use `Nat` and remain available as definitions.
- **Construction.** Changing only the literal inside `proposition` back to
  `Formula{kind = .Proposition, proposition = value}` brought back “if it terminates”
  for that procedure and `assign_formula`. The positional literal avoids this. Inspect
  field labels when discovering recursive calls.
- **Horn conversion.** Tracking the disjunction's value and the presence of a positive
  variable across the two children replaces the 64-element buffer. Previously the length
  contract alone lost the connection to the input literals.
- **Horn decision.** With the rules ordered `x63 → false, x62 → x63, …, x0 → x1, true → x0`
  the old procedure actually returned true. It stopped before checking the last derived
  fact. See `check_long_chain`, `check_small_models` and the least-model contracts in
  [horn.odin](horn.odin). Both recursive calls take a shorter rule list.
- **Hints depend on settings.** The two named lemma applications in `model_agrees` and
  `close_horn` can be inferred under the defaults. Without them the examples-and-lemmas-off
  run left the former open and the whole run exceeded 45 seconds. With them,
  `-without:examples,lemmas -hints` proved all targets with no redundant clauses.
- **Execution coverage.** `-try` reported 77 unbroken and three never run. The quantified
  premises of `body_grows`, `body_agrees` and `model_agrees` cannot be evaluated by that
  runner. All three are included in the static proof count.

## Original port notes on odin-prover-f2

The rest of this file records the earlier experiments and code. Its commands, limitations,
proposed next steps and timings refer to that snapshot.

Source: <https://release.di.ubi.pt/diadem/logicgallery/>
Why3 pages: `formula`, `booltheory`, `setstheory`, `cnf`, `hornify`, `horn`.
Working folder: `test/logicgallery/`.
Binary used for these observations: `playground/mistral/odin-prover-f2` (the accepted shared `./odin-prover` was not present).
All runs used a fresh temporary `HOME`, `-all -no-cache -jobs:2`, unless a focused command says otherwise.

### First successful checks

| Part | Result | Time |
|---|---|---|
| `booltheory.odin` — concrete bool model and five lemmas | 9/9 proved | 30–117 ms |
| `formula.odin` — formula ADT, `assign_formula`, `evaluate_formula` | 8/8 proved, two “if they terminate” | 116–183 ms |
| `cnf.odin` constructors and literals | 15/15 proved | 112 ms |
| `cnf.odin` `implication_free` | proved | 88–121 ms |

The formula proof is a useful result: odin-prover handles a recursive tagged struct with `^Formula` children, enum dispatch, and a total evaluation predicate over `[]bool`.

## Earlier frictions

### 1. A boolean result cannot be compared with `nil`

The first `evaluate_formula` contract had `ensures result != nil`. odin-prover refused it with:

```text
NOT VERIFIED in evaluate_formula: '!=' doesn't work here, 'result' is bool and 'nil' is Nil
in 'ensures result != nil'
```

That is a clear diagnostic; the clause was simply wrong. Removing it and stating `result == eval_formula(expression, values)` proved in about 51 ms. No verifier change is needed, but the error is easy to make when copy-pasting constructor contracts that do return pointers.

### 2. Quantifying over shifted slices created a false contract

The first `assign_formula` contract was:

```text
ensures forall i in 0..<len(values) :: eval_formula(result, values[i:]) == eval_formula(expression, values[i:])
```

That is not the intended theorem: shifting `values` changes the assignment for variable `0`. odin-prover produced the correct counterexample (`expression = Var 0`, `values = [true, false]`, result `Prop true`). The fix is to compare the same slice:

```text
ensures eval_formula(result, values) == eval_formula(expression, values)
```

Lesson: this was a specification bug, not a verifier bug. It is recorded because the incorrect form looked plausible and was accepted syntactically.

### 3. Recursive datatypes have no automatic well-formedness

Without a `well_formed_*` precondition, odin-prover correctly found formulas with `left == nil` or `right == nil` and reported nil dereferences and failed calls:

```text
WRONG in to_nnf: it stops in the statement that begins here, a pointer is nil
WRONG in to_nnf: the call of to_nnf breaks its 'requires phi != nil'
```

Those are not false proofs; the procedures really do dereference nil for a malformed ADT. The port now has explicit recursive predicates:

- `well_formed_formula`
- `well_formed_formula_with_implication`
- `well_formed_formula_nnf`
- `well_formed_clause_cnf`
- `well_formed_formula_cnf`

Every transformation requires the corresponding predicate and promises the result’s predicate. This is verbose, and it is the main ergonomic cost of using pointer-based ADTs instead of Why3’s by-value algebraic datatypes. A future odin-prover feature could infer “all recursive children are non-nil” from a datatype declaration, but no such feature exists here.

### 4. `decreases size(phi)` does not see through a synthesized constructor

`to_nnf` originally handled `FNeg_wi (FAnd_wi a b)` by calling `to_nnf(wi_negation(a))` and `to_nnf(wi_negation(b))`. odin-prover rejected the termination proof:

```text
NOT PROVED in to_nnf: maybe the call of to_nnf makes nothing smaller
```

The new formula `wi_negation(a)` is logically smaller, but odin-prover does not relate `size_formula_with_implication(wi_negation(a))` to `size_formula_with_implication(FAnd_wi a b)` through the allocating constructor. The workaround is a direct recursive helper:

```text
to_nnf_negated(phi):
    Literal      -> nnf_negated_literal
    Negation x   -> to_nnf(x)
    And a b      -> nnf_or(to_nnf_negated(a), to_nnf_negated(b))
    Or a b       -> nnf_and(to_nnf_negated(a), to_nnf_negated(b))
```

This is also the clearer algorithm. The friction remains: a `decreases` clause on a pure `pred` does not automatically justify a recursive call on a constructor-built argument.

### 5. `distribute_cnf` needed the right connective, and odin-prover caught it

The first contract used `&&`:

```text
eval_formula_cnf(result, values) == (eval_formula_cnf(left, values) && eval_formula_cnf(right, values))
```

The Why3 `distr` specification uses `\*/`, which is disjunction, because distribution turns `(A) ∨ (B)` into clauses. odin-prover produced the counterexample `left = ¬⊥`, `right = ⊥`, result `¬⊥ ∨ ⊥`, which is true while `left && right` is false. Fixed to `||`. This is a specification bug that the verifier caught with a concrete example; record it as a success of counterexample generation, not a verifier defect.

### 6. Recursive ADT transformations are slow and their termination is not accepted

Before the latest semantic/termination changes, a full folder run took 10.90 s:

| Procedure | Time | Status |
|---|---:|---|
| `to_nnf` | 12.72 s | not proved |
| `distribute_cnf` | 2.34 s | not proved |
| `to_cnf` | 8.71 s | not proved |
| `convert_to_cnf` | 43 ms | not proved without dependencies |

After correcting `distribute_cnf` to disjunction and adding the direct `to_nnf_negated` helper, a full run exceeded the 180-second command limit and produced no captured log. Focused 60-second runs then gave the exact blockers:

```text
to_nnf_negated  not proved  54.28 s
  NOT PROVED: maybe the call of to_nnf makes nothing smaller
  NOT PROVED: the call of nnf_and breaks its 'requires left != nil'

to_nnf          STOPPED after 60 seconds

distribute_cnf  not proved  43.72 s
  NOT PROVED: maybe the call of distribute_cnf makes nothing smaller
```

Removing all `decreases` clauses and hoping odin-prover inferred the structural recursion made all three hit 60 seconds without a verdict, so the explicit `decreases` were restored. The issue is not simply a missing timeout:

- a call on `phi.left` is structurally smaller, but odin-prover does not use that to discharge `decreases size_formula_with_implication(phi)` across the mutually recursive `to_nnf` / `to_nnf_negated` pair;
- `well_formed_formula_with_implication(phi)` is not unfolded enough at the `nnf_and` call to prove that both children are non-nil;
- the `left.left` / `left.right` calls in `distribute_cnf` are smaller, but the proof does not connect the recursive `size_formula_cnf` pred to the fields under `decreases size_formula_cnf(left) + size_formula_cnf(right)`.

This is a real performance and proof-engineering friction for the 1 s/1000-line goal: recursive formulas with repeated `new_clone`, recursive size predicates, and nested distribution produce large queries. The next step is either a stored `rank` field maintained by every constructor, or a size lemma that Z3 can use at each recursive call. Until then, do not treat these procedures as accepted.

### 7. Constructor procedures prove only “if they terminate”

`proposition`, `variable`, `assign_formula`, and other allocating constructors are reported as:

```text
proved ... if it terminates
```

odin-prover does not prove termination of `new_clone`-based recursive procedures automatically here. For `assign_formula` the recursion is structural on the input, so a `decreases` clause tied to a size predicate should be possible; it has not been added yet. Until then, do not describe these as unconditional proofs.

### 8. Why3’s higher-order assignment is not directly representable

Why3 evaluates formulas with a function `f : i -> t`. odin-prover has no general function-typed parameter for this style, so the port uses `values: []bool` and a total lookup predicate. This is a deliberate semantic model, not a verifier error. It does mean the ported contracts are about slice assignments, not arbitrary functions. The same adaptation will be needed for the set-theory and Horn pages.

## First port results

- `booltheory.odin`: 9/9 proved.
- `formula.odin`: 8/8 proved, two “if they terminate” caveats.
- `setstheory.odin`: 4/4 proved.
- `cnf.odin`: constructors and `implication_free` proved; `to_nnf_negated`, `to_nnf`, `distribute_cnf`, `to_cnf`, and `convert_to_cnf` unproved with the focused timings above.
- `hornify.odin`: `flatten_clause` proved; `hornify_formula`’s semantic postcondition is unproved.
- `horn.odin`: constructors and `convert_right_side_atomic` proved (6/6); `horn_satisfiable` is executable but has no formal postcondition.
- The local `main` runs successfully (`odin run test/logicgallery` prints `logicgallery: ok`) and exercises formula evaluation, all eight assignments through CNF conversion, Hornify, rejection of a two-positive clause, and a satisfiable/unsatisfiable Horn pair.
- The whole-folder odin-prover run is not accepted: the hard CNF transformations dominate it. Focused `-only` runs are the current verification method.

## Proposed work at that point

1. Add a postcondition to `flatten_clause` that connects the scan buffer to `eval_clause_cnf`; use it to close `hornify_formula`.
2. Introduce a stored `rank` field or a usable size lemma so the recursive CNF transformations can be accepted with `decreases`.
3. State the semantic postcondition for `horn_satisfiable` (or keep it explicitly executable-only and do not present it as a proof).
4. Decide whether the two alternate CNF implementations (`T_CPS`, `T_Defunctionalized`) can be represented at all; if not, keep the coverage gap explicit.
5. Keep every unsupported or unproved piece visible; do not weaken a contract to make the folder green.

### 9. odin-prover does not support `^bool` or arrays of structs as struct fields

The first Hornify flattening passed a `^bool` flag:

```text
NOT VERIFIED in flatten_clause: the type '^bool' isn't supported
```

A second attempt used a struct with a fixed array of literals:

```text
NOT VERIFIED in flatten_clause: 'Clause_Scan', because it has the field 'negatives'
of a type that can't be in a struct (like a slice), isn't supported
```

A dynamic-array field is also unsupported, and `&` on a `[dynamic]T` parameter was rejected as
`'&' on this type isn't supported` in `hornify_formula`. The workaround is a caller-provided
`[]Cnf_Literal` buffer plus scalar parameters; the recursive helper returns the updated count and
flags. This keeps the code inside odin-prover’s model but is noticeably more verbose than the Why3
version.

### 10. A constructor contract needs `result != nil` explicitly

`horn_right_variable` and `horn_right_proposition` originally promised only `result.kind == ...`.
The caller could not prove `horn_basic_clause`’s `right != nil` requirement. Adding
`result != nil` to each constructor contract fixed it. The same pattern appeared on formula
constructors; a `kind` clause does not imply non-nil to the caller.

### 11. A stale `index` in a copied contract is rejected clearly

`convert_right_side_atomic` was copied with:

```text
ensures result.kind == .Variable && result.variable == index
```

but the procedure has no `index` parameter. odin-prover reported:

```text
NOT VERIFIED in convert_right_side_atomic: 'index' isn't known here
```

It was replaced by `ensures result.kind == .Variable ==> result.variable == side.variable` and
proved. This is a good diagnostic; no change is needed.

### 12. Hornify’s semantic postcondition is still open; Horn has no formal postcondition yet

`flatten_clause` proves (42–53 ms) once it has the well-formed clause requirement and the buffer
bounds. `hornify_formula` is still `not proved` (about 4.2–5.0 s) for the semantic clause:

```text
ensures ok ==> eval_horn_clause(result, values) == eval_formula_cnf(phi, values)
```

The missing link is a postcondition on `flatten_clause` that connects the scan buffer to
`eval_clause_cnf`; without it, odin-prover knows only the bounds. This is the next proof step, not a
verifier defect.

`horn_satisfiable` in `horn.odin` is deliberately an executable port only: it is bounded by
`MAX_HORN_ROUNDS = 64` and has no `@Verif` contract. The Why3 proof is a large development over
abstract finite sets (`SAT`, `ListPlus`, `RemoveFromList`, `FindOneSubset`, `SetOfSymbols`,
`Horn_Logic`). Porting that proof is a separate project. The local `main` exercises the algorithm
on a satisfiable `Top -> x, x -> y` set and an unsatisfiable `Top -> x, x -> y, y -> Bot` set.

## Earlier whole-folder timeout

`ODIN_PROVER=playground/mistral/odin-prover-f2 sh playground/opus_codex/try.sh test/logicgallery` gives:

```text
== 1. odin run test/logicgallery
logicgallery: ok
== 2. playground/mistral/odin-prover-f2 test/logicgallery
STOPPED after a minute
== 3. The same without examples and lemmas, only to find something false that is proved.
STOPPED after a minute
== 0 right and proved, 0 false and not proved, right but not proved: none
```

The zero summary is an artifact of stopping before the run prints its per-procedure lines; it is
not evidence that nothing is proved. Focused `-only` runs are required until the recursive CNF
transformations are made cheap enough. Do not present this folder as accepted.

## Gallery coverage gap

Every gallery **page** has a port, but two alternate CNF implementations are not ported:
`T_CPS` and `T_Defunctionalized`. The first needs procedure-typed parameters/continuations, which
odin-prover does not support; the second duplicates the entire transformation with continuation ADTs.
The primary `T` algorithm is ported. The `horn` page’s helper modules are represented by the
executable algorithm and its data types, not by a line-by-line proof of every helper lemma.
This is recorded rather than hidden; do not describe the folder as a complete proof of the
gallery.
