# Logic Gallery in Odin

This package adapts the [six Why3 gallery pages](https://release.di.ubi.pt/diadem/logicgallery/).
The formulas, transformations and solver share one set of Odin types. Start with
[main.odin](main.odin) for executable examples and [horn.odin](horn.odin) for the satisfiability proof.

## What 1prover checks

The proofs assume enum values are declared members. A cast from an arbitrary integer or a
malformed representation needs a separate validity check before entering this model.

| Gallery page | Odin | Property | Proved |
|---|---|---|---:|
| [booltheory](https://release.di.ubi.pt/diadem/logicgallery/why/booltheory.html) | [booltheory.odin](booltheory.odin) | Four operations and five laws over Odin booleans | 9 |
| [formula](https://release.di.ubi.pt/diadem/logicgallery/why/formula.html) | [formula.odin](formula.odin) | Evaluation and substitution. A substituted formula contains no variables and its value is independent of later assignments. | 9 |
| [setstheory](https://release.di.ubi.pt/diadem/logicgallery/why/setstheory.html) | [setstheory.odin](setstheory.odin) | Literal lookup, positive and negative conjunctions, membership | 5 |
| [cnf](https://release.di.ubi.pt/diadem/logicgallery/why/cnf.html) | [cnf.odin](cnf.odin) | The direct transformation preserves well-formedness and value through implication elimination, negation normal form and distribution. | 25 |
| [hornify](https://release.di.ubi.pt/diadem/logicgallery/why/hornify.html) | [hornify.odin](hornify.odin) | Acceptance exactly matches Horn shape. Each accepted conversion preserves value. | 16 |
| [horn](https://release.di.ubi.pt/diadem/logicgallery/why/horn.html) | [horn.odin](horn.odin) | Tree-to-list conversion preserves evaluation. The solver returns true exactly when a list of rules has a model. | 16 |

These are **80 procedures and lemmas** in the Odin port. The runner in `main.odin` uses assertions.
The primary CNF algorithm is covered. The alternative `T_CPS` and `T_Defunctionalized` implementations
and a line-by-line translation of the Why3 helper lemmas are outside this port.

## How to read the contracts

- The trees and lists are finite and acyclic. Tagged records use pointers for children. The
  `well_formed_*` predicates require the children relevant to each tag. The code allocates
  nodes with the current allocator. Deep recursion, expansion during distribution and available
  memory are practical limits.
- A variable outside the supplied `[]bool` evaluates to false. The conversion procedures take an
  arbitrary assignment so their clauses can compare the input and output on that assignment.
  The executable transformations never branch on its values.
- Horn shape counts positive **variable occurrences** in each disjunction, including duplicates.
  Two positive occurrences are rejected. Positive Bottom contributes false and occupies no head.
  A negated Bottom makes the rule body false. An empty conjunction means true.
- `close_horn` first solves the remaining rules. If the first body holds in their least model,
  monotonicity makes its head necessary in every extension. A missing variable is added to the
  facts before solving the shorter list again. A required false head rules out every extension.
  Both calls descend through `entries.next`. There is no round limit.
- A model lists its true variables. Negative indices always evaluate to false. `model_agrees`
  relates such a model to slice evaluation whenever they agree on all nonnegative indices.
  Satisfiability quantifies over finite models, independently of any one supplied slice length.

## Run it

```sh
odin run test/logicgallery -out:/tmp/logicgallery
./1prover test/logicgallery -all
```

The first one prints `logicgallery: ok`. It has a chain of 64 rules that ends in a contradiction, a long disjunction, and all 4,096 subsets of twelve rules with two variables, compared with their truth
tables. `checks/check_logic.py` also runs [another program](../../checks/guards/cnf/check.odin) that compares 152,355 pairs of a formula and an assignment, and 14,583 answers of the Horn solver, with truth
tables. And it puts three mistakes into a copy, which must not be proved. What was in the way is in [FRICTIONS.md](FRICTIONS.md).
