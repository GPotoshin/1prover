# M5: a `WRONG` without parameters says what it returns (2026-12-27)

Before: a procedure without parameters reported only `the return breaks
'ensures result == 7'` and the source line. With parameters the same message had
`with a = [1], n = 1, it returns 0`; without them the whole line was skipped,
because `if one.input != ""` guarded the input and the result together.

After: `  it returns 3`. The result is printed on its own when there are no
parameters; a break before the return (a loop invariant) still claims no result.
The same condition in `report_endless` had the same hole and now has a sentence
without `with`.

## Files

`libraries.odin` — `report_run` and `report_endless`.

## Checks

`ODIN_PROVER=/tmp/odin-prover-m5 sh playground/mistral/m5_no_params/check.sh` — 9 of 9:
int, string, named result, no result at all, a parameterised procedure
(unchanged), a return inside a loop, a loop invariant break, and the JSON
details. `try.sh test/control_flow`: 34 right and proved, 0 false. The M1 and M3
checks still pass on the same binary.

## Not here

`pair :: proc() -> (int, int)` with `ensures result == 2` is still `NOT
VERIFIED`; that is F3 (results without names), and there is no single value to
print until clauses can write `result[0]`.
