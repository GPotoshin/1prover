# The gallery of Sylvie Boldo in Odin

Eleven C programs with floats from her [gallery of proved programs](https://pages.saclay.inria.fr/sylvie.boldo/research.html). Each folder has the port with its clauses, and an `examples.odin` that runs it.

```sh
./1prover test/boldo -all
odin run test/boldo/eps_line1 -out:/tmp/eps_line1
```

Since 31 December 2026 a clause can be about the exact numbers, with `#Real` or `@Verif @Real`. `\exact(x)` is `x` in there, `\round_double(e)` is `f64(e)`, and the code goes on rounding. So the ports state the theorems now, and not only the shape of the code.

| example | ACSL contract | what is in the port | result |
|---|---|---|---|
| `sterbenz` | `requires y/2. <= x <= 2.*y; ensures \result == x-y` | the same | proved |
| `malcolm` | `ensures \result == 2.` | the same | not proved |
| `dekker` | `requires xy == \round_double(\NearestEven,x*y) && ...; ensures ... x*y == xy+\result` | the same, for `1e-140 <= abs(x), abs(y) <= 1e140` | not proved |
| `average_c` | `ensures \result == \round_double(\NearestEven, (x+y)/2)` | the error of one rounding, and no overflow for any two floats | proved |
| `average_s` | `ensures \result == l_average(x,y)`, then five more about `ulp_d` | the error of two roundings, and no overflow | proved |
| `discri` | `ensures \result==0. \|\| \abs(\result-(b*b-a*c)) <= 2.*ulp(\result)` | `fabs` only, the rest needs Dekker | 1 proved |
| `triangle` | `ensures 0x1p-513 < \result ==> \abs(\result-S(a,b,c)) <= (4.75*0x1p-53 + 33*0x1p-106)*S(a,b,c)` | that `a - b` is exact, the relative error of the four factors, `result >= 0` | proved (2) |
| `rec_lin2` | `ensures \exact(\result)==u0+N*(u1-u0) && \round_error(\result) <= N*(N+1.)/2.*\pow(2,-53)` | the case `u0 == u1`, without any error | proved |
| `dirichlet` | a page of axiomatics about `psol`, Taylor remainders and `\valid_range(\result,...)` | none | code only |
| `eps_line1`, `eps_line2` | `ensures (\result != 0 ==> \result == l_sign(\exact(x))) && \abs(\result) <= 1` | the same, with the exact products and the tolerance of the original | proved (2 + 2) |

[FRICTIONS.md](FRICTIONS.md) says what the two open ones need, and what was in the way.
