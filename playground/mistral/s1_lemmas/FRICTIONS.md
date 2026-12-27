# Frictions found by S1

Written 2026-12-26, **corrected and re-run 2026-12-27 after O-015**. What
follows is the current state; each item says what it was and what it is now.

## G1. Six false statements about floats — FIXED, by saying what is assumed

`reals.odin` has no NaN and no infinity, so `x == x` is true of the model and
false of Odin. That is a documented approximation, and the document did not reach
the output: four of the six `proved` lines had no note, because `results.odin`
decided on the note from what the proof *used* (`relied_on(theorem)`), not from
what the theorem is *about*. A lemma whose only parameter is `f64` used nothing.

Now every one of the seven float lemmas says:

```
nan_is_equal_wrong  proved  2.2 ms  if no float is NaN or infinite
```

That is the honest form of a proof about a model that has neither. The wording
also stopped being "if no float gets too big", which was wrong for NaN: `x == x`
is false for a NaN of any size.

## G2. Enums — FIXED, and one decision to know about

The first report was worse than what I wrote: `int(Kind.A)` was proved to be 0
although `A = 1`. That is fixed, `int(k)` works in clauses, and `Kind(n)` is
accepted only when `n` is the number of a member. Both enum lemmas are therefore
`proved` now:

```
every_kind_is_known_wrong  proved  k == Kind.A || k == Kind.B
not_a_means_b_wrong        proved  k != Kind.A ==> k == Kind.B
```

The decision behind it: a value of an enum type is always one of its members.
Odin itself allows `Kind(2)` for `enum {A = 1, B = 3}` — it compiles, and
`int(Kind(2)) == 2` — so this is a restriction of the model. It is the one thing
in this audit that a user should know before trusting an enum lemma, and it is
why these two stay in `proved` rather than being called a bug.

## G3. `v == v` on a union — MY CLAIM WAS WRONG

The first version said "Odin rejects `==` on a union, so the clause is not
Odin". It does not:

```odin
Value :: union {int, string}
v: Value = 3
v == v   // true, and it compiles
```

So `union_is_itself_wrong :: lemma(v: Value) { ensures v == v }` was a **true**
statement being proved, which is correct behaviour and not a finding. It was
replaced with a lemma that is false:

```
union_is_never_nil_wrong :: lemma(v: Value) { ensures v != nil }
```

which odin-prover reports `WRONG` with `v = nil`. The witness is a zero `Value`,
which is nil.

## G4. Seven false lemmas with no example — SIX OF SEVEN FIXED

The generator now tries floats, full bit sets, `1 << n`, the numbers written in
the lemma, and arbitrary values in a map. The table changed from 7 to 1:

| Lemma | Before | Now |
| --- | --- | --- |
| `x + x == x * 2` | no example | proved, with the NaN note |
| `x + 1 > x` | no example | wrong at `1e17` |
| `(x + y) - y == x` | no example | wrong at `x=1, y=1e16` |
| `x / x == 1` | no example | **still no example** |
| `card(a) <= 7` | no example | wrong with all eight bits |
| `1 << n > 0` | no example | wrong at `n = 63` |
| `m[k] != 12345` | no example | wrong with `m[7]=12345` |

`x / x == 1` needs `x = 0`, and 15514 runs do not produce it. A float generator
that includes zero (and negative zero) would close the last one.

## G5. Statements that cannot be written at all — SOME FIXED

| What | Before | Now |
| --- | --- | --- |
| `a > b` on strings | `'>' doesn't work here` | still refused |
| `~a` on a bit set | `not verified`, no reason | still refused without naming the operator |
| `k <= Kind.B` on an enum | `'<=' doesn't work here` | still refused; `==` and `!=` work |
| `int(k)` on an enum | `'int' only works on a number and on a bool` | works |
| `size_of(Pair)` | `'size_of' isn't known here` | still refused |
| `k in m` on a map | `'in' doesn't work here` | still refused |
| `len(m)` on a map | `nothing is known about the length` | still refused |

`~a` is still the only refusal that does not name the operation.

## G6. What was good

- Every one of the 30 `WRONG` verdicts was a real counterexample, confirmed in
  Odin. `a="b", b="a"` for string concatenation and `a=-1, b=2` for division are
  exactly the witnesses a person would give.
- The refusals are specific: `'>' doesn't work here, 'Kind.B' is Kind and
  'Kind.A' is Kind` tells the reader both the operation and the reason.
- `card(a | b) == card(a) + card(b)` being wrong at `a=b={0}` is the ideal
  small example: one bit, one line, no arithmetic beyond `1 + 1`.
