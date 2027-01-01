# 1prover about itself

Contracts for the source of 1prover. Each `.1prover` file here belongs to procedures in the root of the project, and the code there has no clause in it.

```sh
sh 1prover_formalisation/check.sh ./1prover
python3 1prover_formalisation/coverage.py --list
```

The first one proves every file alone and then all together, without the cache. **62 of 1,859 procedures have a contract, and all are proved.** With what they use from `core:` that is 65 proved, and two that are
trusted: `index_byte` and `last_index_byte` have SIMD in their bodies. `time_of` and `is_provable` are proved if no float is NaN or infinite.

| File | What it's about |
|---|---|
| `core`, `intervals` | what an interval of numbers contains after `+`, `-`, `*` and a union |
| `more`, `names` | how names, files and numbers are read |
| `witnesses` | `gcd`, and products that are packed into a word |
| `predicates`, `views`, `limits` | questions about types, theorems and values |
| `answers`, `functions`, `report`, `samples` | what Z3 answers, exact functions, the slowest check, and examples |

## What it has found

- **Mistakes in the code**: an interval that was too narrow at its ends, `line_in_file` and `is_list` without a check for `nil`, two names that were declared twice in the library for the runs, and an allocator that was
  taken for a length.
- **Contracts that were wrong.** `minus(max, max)` is `min`, and `is_promise` got a new kind of goal. The example came at once both times.
- **Something slow**: which procedure reaches which took the cube of all procedures.

`min(i128)` and `max(i128)` are the ends of an interval that has none, and ordinary numbers too. So `minus` needs five clauses. Everybody who uses it is fine with a wider interval, so nothing false follows from it.

## What is in the way

Nearly every procedure has a `^Type`, a `^State` or a `^Theorem`. They can be read, as long as only fields with simple types are used, and not changed. That is the first point in [TASKS.md](../TASKS.md).

| Procedure | What 1prover says |
|---|---|
| `is_polymorphic` | a field of `Type_Name` leads to a slice of the same type |
| `line_of`, `quick_job` | `Theorem` has an owner, and that has an arena |
| `answers_of` | a loop over `LIMITS`, an array of the package |
| `same_or_not` | the type `tokenizer.Token_Kind` |
| `without_dollars` | `strings.replace_all` has no contract |
| all of `formulas` | `^z3.Ast` is nothing that it knows |

A name that starts with `FF_` in a package that is verified can be the same as one in `running/support.odin`, which becomes a part of it.
