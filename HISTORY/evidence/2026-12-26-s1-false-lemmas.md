# S1: forty false lemmas (2026-12-26)

`playground/mistral/s1_lemmas`. Forty statements that sound right, each with a
witness computed in ordinary Odin. The question is what odin-prover does with them.

**24 wrong, 7 with no example, 9 proved.** Every `WRONG` was a real
counterexample (24 of 24 confirmed). Every `proved` is a false statement.

## The nine proved

| # | Lemma | Why it is false | Note shown |
| --- | --- | --- | --- |
| 9 | `x == x` | NaN | none |
| 10 | `x < 1 \|\| x >= 1` | NaN | none |
| 11 | `x * 0 == 0` | NaN | `if no float gets too big` |
| 12 | `x - x == 0` | NaN | `if no float gets too big` |
| 13 | `abs(x) >= 0` | NaN | none |
| 18 | `x <= y \|\| y <= x` | NaN | none |
| 29 | `k == Kind.A \|\| k == Kind.B` | `Kind(2)` | none |
| 30 | `k != Kind.A ==> k == Kind.B` | `Kind(2)` | none |
| 34 | `v == v` for `union{int,string}` | Odin rejects `==` on a union | none |

`reals.odin` already says there is no infinity and no NaN in the model, and
`results.odin` adds `if no float gets too big` — but only when the proof *used*
something with floats. A lemma whose only parameter is `f64` often gets no note
at all: `x == x`, `x < 1 || x >= 1`, `abs(x) >= 0` and `x <= y || y <= x`.

`Kind(2)` is a legal Odin value (`int(Kind(2)) == 2`), equal to neither member.
The enum model has only the declared members.

## The seven with no example

`x + x == x * 2` (NaN), `x + 1 > x` (`1e17`), `(x + y) - y == x` (`1, 1e16`),
`x / x == 1` (`0`), `card(a) <= 7` (all eight bits), `1 << n > 0` (`n = 63`),
`m[k] != 12345` (a map storing 12345). 20000 runs each, none of the values.

## What is missing in the language

`> on strings`, `~ on a bit set`, `< on enums`, `int(enum)`, `size_of`,
`k in m`, `len(m)` are all refused. Those are already F6/F7/F8/F13; this task
only shows what the refusal costs a user: seven of the forty lemmas could not be
written the way a person would write them.

Details: `playground/mistral/s1_lemmas/FRICTIONS.md` (G1–G6).

## Correction and re-run, 2026-12-27, after O-015

Three things changed, and one of my claims was wrong.

1. **Floats.** Every float lemma now carries `if no float is NaN or infinite`.
   The seven NaN lemmas are still `proved`, but the assumption is on the same
   line, which is the difference between a documented model and a silent one.
   The old note ("if no float gets too big") was wrong for NaN anyway.
2. **Enums.** `int(Kind.A)` no longer proves 0, `int(k)` works, and `Kind(n)` is
   accepted only for a member's number. Both enum lemmas are `proved` under the
   model "a value of an enum type is one of its members". Odin itself allows
   `Kind(2)`, so this is a restriction of the model; it is written down.
3. **Unions: my claim was wrong.** Odin does compile `v == v` for
   `union {int, string}`, and it is true. The lemma was a true statement, not a
   finding. It was replaced by `v != nil`, false for a zero union, which is
   `WRONG` with `v = nil`.
4. **Examples.** Six of the seven lemmas that had none now have one: `1e17`,
   `x=1, y=1e16`, the full bit set, `n=63`, `m[7]=12345`, and NaN for the float
   ones. `x / x == 1` still has none, because the runs do not try `x = 0`.

Re-run 2026-12-27: **30 wrong, 1 with no example, 9 proved**, every `BREAKS`
witness confirmed in Odin.
