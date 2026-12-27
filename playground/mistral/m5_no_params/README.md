# M5 — a `WRONG` without parameters says what it returns

Before:

```
case.odin:4: WRONG in seven: the return breaks 'ensures result == 7'
      4 | seven :: proc() -> int { return 3 }
```

The value was missing, so the reader had to evaluate the body to know why the
clause broke. With parameters the line existed (`with a = [1], n = 1, it returns
0`); without them it was skipped entirely.

After:

```
case.odin:4: WRONG in seven: the return breaks 'ensures result == 7'
      4 | seven :: proc() -> int { return 3 }
  it returns 3
```

## What changed

`libraries.odin`, two places:

- `report_run`: the old line was behind `if one.input != ""`, which guarded both
  the input and the result. The result is now printed on its own when there are
  no parameters.
- `report_endless`: the same condition existed by construction
  (`with %s it is still running` with an empty `%s`). It now has a sentence
  without `with` for that case.

## How it is checked

```sh
ODIN_PROVER=/tmp/odin-prover-m5 sh playground/mistral/m5_no_params/check.sh
```

Nine checks, all passing:

| Case | What is checked |
| --- | --- |
| `seven` | `it returns 3` |
| `greeting` | `it returns "hi"` (strings stay quoted) |
| `nothing` | `it returns 0` for a named result |
| `nothing_at_all` | no `it returns` line, because it has no result |
| `with_one(x)` | `with x = 1, it returns 3` — unchanged |
| `loop_break` | the return break says `it returns 3` |
| `loop_break` invariant | a break before the return does not claim one |
| JSON | the line is in `messages[].details` |

`try.sh test/control_flow` still 34 right and proved, 0 false; the M1 and M3
checks still pass on the same binary.

## What is not here

`pair :: proc() -> (int, int)` with `ensures result == 2` is `NOT VERIFIED`
(`'result' is all the results together`). That is F3 (results without names),
not M5: there is no single returned value to print until clauses can say
`result[0]`.

The `nothing` case shows the shape a reader gets for a named result: the name is
not repeated, only its value, because the clause already names it.
