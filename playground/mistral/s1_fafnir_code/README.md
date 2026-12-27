# S1 for Fafnir's own code — false conjectures

Part of the S1 audit series. This folder attaches **false clauses** to
odin-prover's own source procedures via `@(Verify=...)` annotations.
If the prover proves any of them, that is a soundness bug.

## What is tested

| Target | File | False claim |
|---|---|---|
| `plus` | `numbers.odin` | Sentinel `min(i128)` doesn't absorb positive addends |
| `plus` | `numbers.odin` | `max+max` wraps negative |
| `minus` | `numbers.odin` | `minus(x, min(i128)) == x` |
| `is_inside` | `numbers.odin` | Containment direction is reversed |
| `union_of` | `numbers.odin` | Returns intersection instead of union |
| `product_of` | `numbers.odin` | `{0,0} * {5,5}` returns `ANYTHING` |
| `limits_of` | `numbers.odin` | u8 high bound is 256 (off by one) |
| `limits_of` | `numbers.odin` | i8 low bound is -127 (off by one) |
| `size_of_type` | `types.odin` | Returns bits instead of bytes |
| `size_of_type` | `types.odin` | `size_of(bool) == 8` |
| `basic_name` | `types.odin` | `"uint"` maps to `.U32` |
| `basic_name` | `types.odin` | `"rune"` maps to `.U32` |
| `basic_name` | `types.odin` | `"byte"` maps to `.None` |
| `basic_name` | `types.odin` | Only `"int"` returns `.None` |
| `is_bits` | `types.odin` | All `.Sized` types are bit sets |
| `has_numbers` | `types.odin` | `bool` has numbers |
| `output_for` | `choices.odin` | `kind * 2 + limit` instead of `kind * 3 + limit` |
| `is_source` | `main.odin` | `.txt` files are source files |
| `is_part_of_name` | `clause_parser.odin` | `-` is part of a name |
| `is_number_type` | `discovery.odin` | `"float"` is a number type |

## Usage

```sh
sh playground/mistral/s1_fafnir_code/check.sh [binary]
```

Exit code 0: no false clause was proved (good).
Exit code 1: at least one false clause was proved (soundness bug).

## History basis

Target areas drawn from:
- `HISTORY/FRICTIONS_AND_FIXES.md` — past bugs in interval arithmetic, slice facts, shifts
- `HISTORY/NOT-GREEN-2026-12-27.md` — known limitations and diagnostic defects
- `HISTORY/WHAT_DID_NOT_WORK.md` — "nearly right" contract patterns
- `playground/mistral/s1_lemmas/FRICTIONS.md` — what S1 already covered (floats, enums, unions)
