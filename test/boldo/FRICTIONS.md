# `test/boldo`: what porting the gallery took, and what it says about floats

Source: <https://pages.saclay.inria.fr/sylvie.boldo/research.html> → eleven `progs/*.c.html` pages, each a C program with
ACSL contracts. Ported to `test/boldo/<name>/` with `/* @Verif ... */` clauses and an `examples.odin` that runs.

## Numbers

`./odin-prover test/boldo -all -no-cache`: **22 files, 13 procedures: 11 proved, 2 not proved, 0 wrong**, 3.4 s for 266 lines
(12.8 s per 1000). All eleven `odin run test/boldo/<name>` work.

| example | ACSL contract | what is in the port | result |
|---|---|---|---|
| Sterbenz | `requires y/2. <= x <= 2.*y; ensures \result == x-y` | the same sentence | proved |
| Malcolm | `ensures \result == 2.` | the same sentence | not proved |
| Dekker | `requires xy == \round_double(\NearestEven,x*y) && ...; ensures ((x*y == 0 \|\| 0x1.p-969 <= \abs(x*y)) ==> x*y == xy+\result)` | `requires xy == x*y; ensures x*y == xy + result` | not proved |
| averageC | `ensures \result == \round_double(\NearestEven, (x+y)/2)` | the two branches as they are written | proved |
| averageS | `ensures \result == l_average(x,y)`, then five more about `ulp_d` | the four branches as they are written | proved |
| discri | `ensures \result==0. \|\| \abs(\result-(b*b-a*c)) <= 2.*ulp(\result)` | `fabs` only | 1 proved |
| triangle | `ensures 0x1p-513 < \result ==> \abs(\result-S(a,b,c)) <= (4.75*0x1p-53 + 33*0x1p-106)*S(a,b,c)` | none | code only |
| rec_lin2 | `ensures \exact(\result)==u0+N*(u1-u0) && \round_error(\result) <= N*(N+1.)/2.*\pow(2,-53)` | the `u0 == u1` case | proved |
| dirichlet | a page of axiomatics about `psol`, Taylor remainders and `\valid_range(\result,...)` | none | code only |
| eps_line1/2 | `ensures (\result != 0 ==> \result == l_sign(\exact(x))) && \abs(\result) <= 1` | the whole thing, `\exact(x)` = `x` | proved (2 + 2) |

## The one thing to know: a float is a real number, and the runs know better

A clause that is about reals and false in IEEE arithmetic is *proved* by Z3 and then *refuted* by the runs, because the run
library executes the real code. Dekker is where this shows: the two intermediate assertions

```odin
assert(r2 == -xy + hx*(hy + ty))       // after r2 += hx*ty
assert(r2 == -xy + (hx + tx)*(hy + ty))
```

are true of the reals (they are ring identities) and false of the machine (`hx*hy + hx*ty != hx*(hy+ty)` after rounding),
and odin-prover answered

```
test/boldo/dekker/dekker.odin:25: WRONG in dekker: it stops here, runtime assertion: r2 == ff_add(...)
  with x = 3, y = 0.1, xy = 0.30000000000000004
```

So the runs catch it — but only when they generate inputs that hit it. The lesson for anyone writing float clauses:
**anything that depends on how a sum is bracketed is a statement about rounding, and it must not be written.** That is why
Dekker's contract, which is exactly about the bracketing, stays unproved: in the model the right-hand side collapses to
`result == 0`, and getting there needs ring normalisation across four products, which 5 s of Z3 did not find.

Two more that are worth knowing:

- **Malcolm cannot be ported.** The loop `while (A != A+1) A *= 2` ends because `2^53 + 1 == 2^53` in double precision.
  With floats as reals the condition is always true, so the loop never ends in the model. odin-prover does not hang — it says
  "there is a loop on line 16, and without an invariant the proof knows nothing about what it does" and "20000 runs of the
  code don't break it" — but no clause can be proved, and an invariant cannot be written because the fact it needs is not
  in the vocabulary. The port is there to make that concrete.
- **`sqrt` cannot be used.** `sqrt` in a clause is the exact square root of `reals.odin`, and the prover knows it, but the
  clause is also *compiled into the run library* to make examples, and there `sqrt` is not declared:

  ```
  12440 runs of the code can't tell: Odin says: Undeclared name: sqrt
  ```

  `math.sqrt` is the other way round: known to Odin, unknown to a clause (`'math.sqrt' isn't known here`). `exp`, `ln`,
  `log2` and `cos` are in the same state. **Fix**: give the exact real functions a shim in `running/support.odin` (and
  rewrite them in the generated clause text, the way `ff_abs` is rewritten), then `triangle` can state its formula.

## Smaller things, from porting

- **No hex float literals.** `-0x1p-45` and `0x1.90641p-45` from the ACSL sources do not parse in Odin
  (`expected ')' after argument list, got 'identifier'`). The ports use the decimal values
  `2.842170943040401e-14` and `4.4452316176959994e-14` with the hex form in a comment.
- **`then ... else` is not clause syntax.** `a if c then b else d` parses in Odin but the clause parser wants
  `(b if c else d)`; the averageS clause was rewritten that way.
- **A pending `requires` is fine, a missing one is not.** `triangle` needs "the product under the root is not negative",
  which the ACSL hypotheses imply but Z3 does not derive on its own in 5 s; it is stated as a second `requires`.
- **`\valid_range`, `\exact`, `\round_error`, `ulp`, `\pow`, `\log`, `\round_double`, axiomatic blocks** have no
  equivalent. Each port's header says what was dropped.

## Files

`test/boldo/<name>/<name>.odin` (the code and its clauses), `examples.odin` (runs it), this file, `README.md`.
Everything else in the repository was left alone.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/boldo -all -no-cache -jobs:1 -budget:20000`

- `dekker` — **not proved** — maybe the return breaks 'ensures x*y == xy + result'
- `malcolm1` — **not proved** — maybe the return breaks 'ensures result == 2'
