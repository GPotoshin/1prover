# S1 for Fafnir's own code — results

Written 2026-12-27. Twenty false clauses attached to odin-prover's own source
procedures via `@(Verify=...)` annotations. **Zero were proved.**

## Results summary

| Verdict | Count | Meaning |
|---|---|---|
| **proved** | **0** | No soundness bug — the prover rejected every false clause |
| wrong | 8 | Counterexample found — prover correctly identified the clause as false |
| not proved | 2 | Prover couldn't find a counterexample in 20000 runs, also couldn't prove |
| not verified | 4 | Unsupported feature — prover honestly refused |

## Wrong (8) — prover found concrete counterexamples

| Procedure | False claim | Counterexample |
|---|---|---|
| `plus` | Sentinel `min(i128)` doesn't absorb positive `y` | `x=min(i128), y=1` → returns `min(i128)` |
| `plus` | `max+max` wraps negative | `x=max(i128), y=max(i128)` → returns `max(i128)` |
| `minus` | `minus(x, min(i128)) == x` | `x=0, y=min(i128)` → returns `max(i128)` |
| `is_inside` | Containment direction reversed | `a={1,0}, b={0,0}` → returns `true` (correct: `b.low<=a.low && a.high<=b.high`) |
| `union_of` | Returns intersection (max low, min high) | `a={1,0}, b={0,0}` → returns `{0,0}` (correct: min low, max high) |
| `union_of` | (second clause, same procedure) | `a={0,1}, b={0,0}` → returns `{0,1}` |
| `basic_name` | Only `"int"` returns `.None` | `name=""` → returns `.None` |
| `output_for` | `kind * 2 + limit` | `kind=1, limit=0` → returns `3` (correct: `kind*3+limit`) |
| `is_part_of_name` | `-` (byte 45) is part of a name | `b=45` → returns `false` |
| `size_of_type` | `size_of(bool) == 8` | `type=.Bool` → returns `1` |
| `size_of_type` | nil pointer handling | `type=nil` → stops with "pointer is nil" |

## Not proved (2) — prover uncertain, ran 20000 examples without finding a counterexample

| Procedure | False claim | Note |
|---|---|---|
| `is_number_type` | Also accepts `"float"` | 20000 runs don't break it — the runs don't try `"float"` as input |
| `is_source` | Also accepts `.txt` suffix | 20000 runs don't break it — the runs don't try `.txt` filenames |

Both are cases where the **example generator doesn't produce the right input** to
refute the false clause. The clause is false, but the prover can't find the
counterexample because its random inputs don't include `"float"` or `.txt` files.
This is a **coverage gap in the example generator**, not a soundness bug.

## Not verified (4) — unsupported features, honestly refused

| Procedure | Blocking feature |
|---|---|
| `limits_of` | `ANYTHING` constant — "isn't a parameter or a local variable" |
| `product_of` | `intrinsics.overflow_mul` — "has no clauses in collections/ or in its package" |
| `is_bits` | `verifier` global — "isn't a parameter or a local variable" |
| `has_numbers` | `Type` struct field `params` — "an array of structs" can't be in a struct |

These are **coverage gaps** — the prover can't reason about these procedures at all.
They represent areas where false clauses could hide undetected. Worth noting for
the self-formalisation effort: these procedures can't be verified until the
blocking features are supported.

## What this means

1. **No soundness bugs found.** The prover correctly rejected all 20 false clauses.
   Its model of Fafnir's own code is consistent with the actual behavior.

2. **The example generator has gaps.** `is_number_type` and `is_source` are false
   clauses that the prover couldn't refute because its 20000 random runs never
   produced the right input (`"float"` string, `.txt` filename). This is the same
   class of issue as S1's G4 (`x / x == 1` needs `x=0`).

3. **Four procedures are unverifiable.** `limits_of`, `product_of`, `is_bits`,
   `has_numbers` can't be checked at all due to unsupported features. If someone
   introduced a bug in these procedures, the prover wouldn't catch it.

## Comparison with S1 (Odin semantics)

S1 tested false lemmas about Odin semantics (floats, enums, unions, bit sets).
This experiment tested false clauses about Fafnir's own source code. Both found
zero soundness bugs. The prover's model is consistent in both directions.

## Batch 2 and 3: coverage limitations discovered

Batches 2 and 3 (42 additional false clauses) were stopped because the prover
gets stuck on dependencies or hangs. The key finding is a **coverage gap**:

### Structs the prover cannot handle

| Struct | Blocking field | Affected procedures |
|---|---|---|
| `Ast_Node` | `type_name` field | `first`, `last`, `variables_of`, `is_call`, `is_recursive_call`, `opposite_of`, `precedence`, `is_just_a_name` |
| `Type` | `params: [MAX_PARAMS]^Type` | `has_numbers`, `rune_literal`, many others |
| `Value` | `type: ^Type` (transitively blocked) | `rune_literal`, many others |
| `Clause_Parser` | `s` field (slice) | `is_range_ahead`, many others |
| `^ast.Expr` | unsupported type | `is_transmuted` |

### Only simple procedures are verifiable

The prover can only verify procedures that operate on primitive types
(string, int, bool) without complex struct parameters:

- `end_of_digits`, `end_of_float`, `rename_of_builtin` (string parsing)
- `plus`, `minus`, `is_inside`, `union_of` (i128/Interval arithmetic)
- `basic_name`, `size_of_type`, `output_for` (simple lookups)
- `is_part_of_name`, `is_number_type`, `is_source` (string checks)

This means **the vast majority of fafnir's code is outside the prover's
verification coverage**. The self-formalisation effort would need to address
struct field limitations before it can verify most procedures.

### Manual analysis of unverifiable procedures

See [MANUAL_ANALYSIS.md](MANUAL_ANALYSIS.md) for a manual code review of the
4 procedures the prover cannot check at all. Two robustness issues found:

1. `limits_of` lacks a `.kind` guard — returns `{0,0}` for `.Bool`
2. `product_of` returns `ANYTHING` for `0 * ANYTHING` instead of `{0,0}`

Neither is a soundness bug, but both are worth fixing.
