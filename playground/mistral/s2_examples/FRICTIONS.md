# Frictions found by S2

Written 2026-12-26. **Corrected 2026-12-27 after O-015**: the first version of
this file claimed that an overflowing `average` traps in an ordinary Odin build.
It does not. Everything below is the current state, with what was fixed marked.

## F1. One procedure that assigns a parameter costs the examples of the whole file — FIXED

`digits` originally did `n /= 10` on its parameter. The generated example
program did not compile:

```
it couldn't be tried: Odin says .../examples.odin(778:3) Error: Cannot assign to 'n' which is a procedure parameter
```

Line 778 of a 299-line source, no procedure named, and **all twenty** procedures
in the file became `NOT PROVED`.

Now:

```
examples.odin:151: NOT VERIFIED in digits: assigning to a parameter isn't supported
```

One procedure, its own line, its own reason; the other twenty-nine keep their
examples. Checked by putting `n /= 10` back into `digits` in a copy of the
folder: 29 wrong, 1 not verified, where it used to be 20 not proved.

## F2. `WRONG` was counted as `not proved` — FIXED

The file line used to say `30 not proved` above 33 `WRONG` verdicts. It says
`30 wrong` now, and `-json` has `"result": "wrong"`.

## F3. A clause that overflows is reported as a wrong program — TOLD NOW

`floor_division` has `ensures a < (result + 1) * b`. At `a = max(int), b = 1`,
`result + 1` overflows inside the clause and the line is reported as

```
WRONG in floor_division: the return breaks 'ensures a < (result + 1) * b'
  with a = 9223372036854775807, b = 1, it returns 9223372036854775807
  'result + 1' overflows in this clause: 9223372036854775807 + 1 is -9223372036854775808
```

The verdict is still `WRONG`, which is defensible: as written, the clause is
false for that input. What was missing was the note, and it is there now.

## F4. The printed `returns` assumes wrapping arithmetic — THE CLAIM WAS WRONG

The first version said "an ordinary `odin run` stops with an overflow panic; the
value above is only produced with `-o:speed`". Opus could not reproduce it, and
neither could I:

| Build | `max(int) + 1` |
| --- | --- |
| `odin run .` | `-9223372036854775808` |
| `-debug` | same |
| `-o:none` | same |
| `-o:speed` | same |
| `-vet` | same |

Every one wraps. There is no overflow trap to reproduce, so the sentence odin-prover
prints is true of every build, and `-o:speed` is not needed to replay it. The
mistake was mine: I had only seen a **bounds** check stop a run (`copy_prefix`),
and generalised it to arithmetic.

Consequence for the checks: `replay.odin` no longer needs `-o:speed`, and the
README's three modes are just "plain" and "panic".

## F5. Examples were correct but not minimized — MOSTLY FIXED

| Procedure | Before | Now |
| --- | --- | --- |
| `clamp` | `x=4611686018427387903, hi=0` | `x=1, lo=0, hi=0` |
| `greatest_common_divisor` | `a=4611686018427387903, b=max` | `a=1, b=2` |
| `insertion_sort_last` | `a=[4611686018427387903, 0]` | `a=[1, 0]` |
| `product` | `a=[]` | `a=[1]` |
| `search` | `a=[]` | `a=[1]` |

`triangular` still needs a huge `n`, because the bug only appears when
`n * (n + 1)` overflows; that is the smallest input that shows it.

## F6. `1 more check of X isn't proved` — MOSTLY FIXED

```
1 more check of greatest_common_divisor isn't proved: 'ensures b % result == 0'
```

The clause is named now. One case still is not:

```
examples.odin:174: 1 more check of floor_division isn't proved
```

That is the clause-overflow check of F3, and the detailed line above it does
name the clause, so the reader is not stuck — only the summary line is vague.

## F7. Empty slices were legal counterexamples and poor ones — FIXED

`product` and `search` now use `a=[1]`; see F5.

## F8. What was good

Worth keeping, because these sentences did the work:

- `changing a slice without 'requires is_disjoint(a, b)', because they may overlap, isn't supported`
  names the missing clause exactly.
- `'a + b' on line 89 overflows there: 3 + 9223372036854775807 is -9223372036854775806`
  names the operator, the line and both values.
- `1 is out of range 0..<0` is exactly what Odin says.
- All 33 `WRONG` verdicts were real counterexamples, before and after the fixes.
