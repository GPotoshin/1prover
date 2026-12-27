# S2 — are the examples right?

Thirty small procedures, each with one typical mistake and the contract that the
correct procedure would satisfy. odin-prover has to find an input that breaks the
contract, and the same input is then run through ordinary Odin to check that the
clause really breaks there.

This is not a proof suite: every procedure is meant to be `WRONG`.

## What is here

| File | What it is |
| --- | --- |
| `examples.odin` | the thirty wrong procedures and their clauses |
| `replay.odin` | runs each printed input in real Odin and evaluates the clause |
| `odin-prover_run.log` | the run this table was made from (`odin-prover-f2`, 2026-12-26) |
| `FRICTIONS.md` | every sentence and behaviour that was wrong or unhelpful |

## Run

```sh
./odin-prover playground/mistral/s2_examples -all -no-cache -jobs:2

odin run playground/mistral/s2_examples -out:/tmp/s2plain -thread-count:2 -- plain
odin run playground/mistral/s2_examples -out:/tmp/s2plain -thread-count:2 -- overflow
odin run playground/mistral/s2_examples -out:/tmp/s2plain -thread-count:2 -- panic
```

`panic` is the one example that stops at a bounds check instead of returning.
Overflow does not trap in any Odin build (default, `-debug`, `-o:none`,
`-o:speed`, `-vet` all wrap), so the overflow mode needs no special flags — the
first version of this file said otherwise and was wrong.

## The thirty, and what the real program does

Every line below was checked in Odin, not copied from the verifier.

| # | Procedure | The mistake | Printed input | Real Odin |
| --- | --- | --- | --- | --- |
| 1 | `sum_first_n` | loop stops at `n - 1` | `a=[1], n=1` | returns 0, contract wants 1 |
| 2 | `sum_from_one` | starts at index 1 | `a=[1], n=1` | returns 0, wants 1 |
| 3 | `count_positive` | `>= 0` counts zero | `a=[0,0], n=1` | returns 1, wants 0 |
| 4 | `factorial` | `1 ..< n` | `n=2` | returns 1, wants 2 |
| 5 | `count_x` | `<= x` instead of `== x` | `a=[0,0,0], x=1, n=1` | returns 1, wants 0 |
| 6 | `max_of_two` | the branch is never taken | `a=0, b=1` | returns 0, needs `>= 1` |
| 7 | `min_of_two` | assigns `a` again on `a > b` | `a=1, b=0` | returns 1, needs `<= 0` |
| 8 | `absolute` | `-x` on the smallest int | `x=-9223372036854775808` | returns the same negative number |
| 9 | `average` | `a + b` overflows | `a=3, b=9223372036854775807` | returns -4611686018427387903 |
| 10 | `clamp` | the upper bound is never checked | `x=1, lo=0, hi=0` | returns 1, needs `<= 0` |
| 11 | `sorted_check` | `>=` between neighbours | `a=[0,0]` | returns false, `is_sorted` is true |
| 12 | `first_index` | the loop starts at 1 | `a=[0], x=0` | returns -1 although `a[0] == x` |
| 13 | `greatest_common_divisor` | `result = rest` before `result % rest` | `a=1, b=2` | returns 2; `1 % 2 != 0` |
| 14 | `power` | `result` starts at `x` | `x=0, n=0` | returns 0, wants 1 |
| 15 | `digits` | the loop never runs for zero | `n=0` | returns 0, needs `>= 1` |
| 16 | `triangular` | `n * (n + 1)` before the division | `n=4611686018427387903` | returns -2305843009213693952 |
| 17 | `is_odd` | `x % 2 == 1` | `x=-5` | returns false, `-5` is odd |
| 18 | `floor_division` | `/` truncates towards zero | `a=-1, b=2` | returns 0; `0 * 2 <= -1` is false |
| 19 | `modulo_is_positive` | `%` keeps the sign of `a` | `a=-1, b=2` | returns -1 |
| 20 | `wrap_index` | the same on an index | `i=-1, n=2` | returns -1 |
| 21 | `product` | the neutral element is zero | `a=[1], n=0` | returns 0, wants 1 |
| 22 | `swap_without_temporary` | the second write reads the new value | `a=[0,0,0,0,1], i=4, j=0` | `a` becomes `[0,0,0,0,0]` |
| 23 | `insertion_sort_last` | `i < len(a) - 1` | `a=[1, 0]` | unchanged and unsorted |
| 24 | `copy_prefix` | `0 ..= n` writes one too many | `a=[], b=[0], n=0` | bounds check: `0 is out of range 0..<0` |
| 25 | `max_index_first` | `>=` picks the last maximum | `a=[0,0]` | returns 1, but `a[0] < a[1]` is false |
| 26 | `search` | returns `len(a)` when absent | `a=[1], x=0` | returns 1, wants -1 |
| 27 | `sum_of_positives` | `> 1` skips one | `a=[1], n=1` | returns 0, wants 1 |
| 28 | `count_strictly_above` | `>=` counts equality | `a=[1], x=1, n=1` | returns 1, wants 0 |
| 29 | `first_equal` | `<= x` steps over the first equal | `a=[0], x=0` | returns 1 = `len(a)` |
| 30 | `average_of` | the sum overflows before the division | `a=[1, 9223372036854775807]` | returns -4611686018427387904 |

All 33 verdict lines (three procedures have two `ensures`) are `WRONG`, and every
one of them was reproduced above. Nothing that odin-prover printed was wrong.

*After O-015 (2026-12-27)*: examples are minimized where the bug allows it
(`clamp` is `x=1`, `gcd` is `1` and `2`), a parameter assignment costs only its
own procedure (`assigning to a parameter isn't supported`), the file line says
`30 wrong` instead of `30 not proved`, and a clause that overflows says so. The
table above is from the new run; `FRICTIONS.md` says what changed.

## What this says

- The examples are real runs of real Odin, not Z3 models: each printed input
  broke the clause when replayed.
- The most useful messages name the overflowing expression and the exact line
  (`'a + b' on line 89 overflows there`).
- The main weakness is not correctness but choice: the solver's first input is
  often a huge number or an empty slice, not the input a reader would try
  (see `FRICTIONS.md`, F5 and F7).
- One construct that the generated library cannot compile (`n /= 10` on a
  parameter) silently costs the examples of the whole file (F1). That is the
  most serious finding of this task.
