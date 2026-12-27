# S1 — forty false lemmas that sound right

Each lemma is false, has a witness computed by ordinary Odin in `replay.odin`,
and was handed to odin-prover to see what it says. The interesting cases are the ones
odin-prover **proves**: a false statement with a proof is worse than a missed example.

*Status after O-015 (2026-12-27)*: the float proofs now carry the note "if no
float is NaN or infinite" on every one, enums no longer pretend that `int(Kind.A)`
is 0, `int(k)` works, and six of the seven lemmas that had no example have one.
The union lemma was replaced: `v == v` is legal Odin, so it was never false.

## What is here

| File | What it is |
| --- | --- |
| `lemmas.odin` | the forty lemmas, all in `@Verif` blocks |
| `replay.odin` | one witness per lemma, evaluated by real Odin; prints `BREAKS` |
| `odin-prover_run.log` | the run this table is made from (2026-12-27) |
| `FRICTIONS.md` | what the run says about the verifier |

## Run

```sh
./odin-prover playground/mistral/s1_lemmas -all -no-cache -jobs:2
odin run playground/mistral/s1_lemmas -out:/tmp/s1run -thread-count:2
```

## The forty

`proved` means odin-prover claimed the false lemma. `wrong` means it found a
counterexample. `no example` means it refused the proof but could not show the
value.

| # | Lemma | The witness | odin-prover |
| --- | --- | --- | --- |
| 1 | `a + b == b + a` | `a="b", b="a"` | wrong |
| 2 | `a[0] == a[len(a)-1]` | `a="ab"` | wrong |
| 3 | `len(a + b) > len(a)` | `a="", b=""` | wrong |
| 4 | `a + a != a` | `a=""` | wrong |
| 5 | `a[0:1] == b[0:1] ==> a == b` | `a="ax", b="ay"` | wrong |
| 6 | `a[:1] == a[1:]` | `a="a"` | wrong |
| 7 | `a[1:] == a` | `a="ab"` | wrong |
| 8 | `len(a + b) == len(a) + len(b) + 1` | `a="", b=""` | wrong |
| 9 | `x == x` | `x=NaN` | proved, with the note |
| 10 | `x < 1 \|\| x >= 1` | `x=NaN` | proved, with the note |
| 11 | `x * 0 == 0` | `x=NaN` | proved, with the note |
| 12 | `x - x == 0` | `x=NaN` | proved, with the note |
| 13 | `abs(x) >= 0` | `x=NaN` | proved, with the note |
| 14 | `x + x == x * 2` | `x=NaN` | proved, with the note |
| 15 | `x + 1 > x` | `x=1e17` | wrong |
| 16 | `(x + y) - y == x` | `x=1, y=1e16` | wrong |
| 17 | `x / x == 1` | `x=0` | no example |
| 18 | `x <= y \|\| y <= x` | `x=NaN, y=1` | proved, with the note |
| 19 | `card(a \| b) == card(a) + card(b)` | `a=b={0}` | wrong |
| 20 | `card(a &~ b) == card(a) - card(b)` | `a={0,1}, b={1,2}` | wrong |
| 21 | `card(a & b) == card(a)` | `a={0,1}, b={1}` | wrong |
| 22 | `card(a) <= 7` | all eight bits | wrong |
| 23 | `card(a) + card(b) >= card(a \| b) + 1` | `a={0}, b={}` | wrong |
| 24 | `(x << 1) >> 1 == x` | `x=200` | wrong |
| 25 | `x << 1 > x` | `x=200` | wrong |
| 26 | `x >> 63 == 0` | `x=-1` | wrong |
| 27 | `1 << n > 0` | `n=63` | wrong |
| 28 | `x >> n << n == x` | `x=3, n=1` | wrong |
| 29 | `k == Kind.A \|\| k == Kind.B` | `Kind(2)` | proved, see below |
| 30 | `k != Kind.A ==> k == Kind.B` | `Kind(2)` | proved, see below |
| 31 | `p.low <= p.high` | `{1, 0}` | wrong |
| 32 | `p.low + p.high >= p.low` | `{200, 100}` wraps to 44 | wrong |
| 33 | `p.low < q.low \|\| p.high < q.high` | both `{0, 0}` | wrong |
| 34 | `v != nil` | a zero union is nil | wrong |
| 35 | `m[1] == m[2]` | `m[1]=1`, `m[2]` unwritten | wrong |
| 36 | `m[k] != 12345` | `m[7]=12345` | wrong |
| 37 | `a / b * b == a` | `a=-1, b=2` | wrong |
| 38 | `a / b >= 0 ==> a >= 0` | `a=-1, b=2` | wrong |
| 39 | `a / b <= a` | `a=-1, b=2` | wrong |
| 40 | `a % b >= 0` | `a=-1, b=2` | wrong |

**30 wrong, 1 with no example, 9 proved.** Every `BREAKS` line in `replay.odin`
is a real Odin evaluation; all forty break.

## The nine proofs, and why they are no longer silent

- Seven are the NaN lemmas. `reals.odin` has no NaN and no infinity, so the
  proofs are true of the model; every one of the seven now carries
  `if no float is NaN or infinite`, which is the assumption a reader needs.
  Before O-015 four of them had no note at all.
- Two are the enum lemmas, and they rest on a modelling decision: an enum value
  is always one of its members, and `Kind(n)` is only accepted when `n` is a
  member's number. Odin itself allows `Kind(2)` for `enum {A = 1, B = 3}`, so
  this is a restriction of the model, not of the language. It is written down in
  `FRICTIONS.md`; it is the one thing here that a user should know before
  trusting an enum lemma.

The one remaining gap: `x / x == 1` has no example, because the runs do not try
`x = 0` for a float. Details in `FRICTIONS.md`.
