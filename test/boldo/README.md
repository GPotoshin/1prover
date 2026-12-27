# The gallery of Sylvie Boldo, ported

Eleven programs from <https://pages.saclay.inria.fr/sylvie.boldo/research.html> (the "Gallery of proved programs": C with
ACSL contracts, originally proved with Frama-C/WP and Why3). Each folder has the Odin translation, the clauses that odin-prover
can state, and an `examples.odin` that runs the ported code in real Odin.

```sh
./odin-prover test/boldo -all -no-cache
odin run test/boldo/eps_line1   # and any other folder
```

On 2026-12-27: **22 files, 13 procedures: 11 proved, 2 not proved, 0 wrong** in 3.4 s.
All eleven examples run in Odin; `FRICTIONS.md` says what each contract had to become and why.

| folder | what it is | clauses | state |
|---|---|---|---|
| `sterbenz` | the exact subtraction, when the inputs are near | `requires y/2 <= x && x <= 2*y; ensures result == x - y` | proved |
| `malcolm` | the radix, found by `while (A != A+1) A *= 2` | `ensures result == 2` | **not proved** (and unprovable here: 2^53+1 == 2^53 is invisible in a model where a float is a real) |
| `dekker` | the exact error of a multiplication | `requires xy == x*y; ensures x*y == xy + result` | **not proved** (an identity about split factors; 5 s, 20000 runs don't break it) |
| `average_c` | the correctly rounded average | branch structure of the two returns, `absolute` is `\abs` | proved (2) |
| `average_s` | the average with 3/2 ulp accuracy | branch structure of the four returns | proved (2) |
| `discri` | Kahan's accurate discriminant | `fabs_only: result >= 0` (the 2-ulp bound needs `ulp`) | proved |
| `triangle` | Kahan's area of a needle-like triangle | none: the clause needs the exact `sqrt` | code ported, no clause |
| `rec_lin2` | a linear recurrence of order 2 | `requires u0 == u1; ensures result == u0` (the exact-arithmetic case) | proved |
| `dirichlet` | the 1-D acoustic wave scheme | none: the original is `double **` and a page of axiomatics | code ported (1-D), no clause |
| `eps_line1` | KB3D's sign decision, tolerance 2^-45 | the full ACSL contract, in odin-prover's terms | proved (2) |
| `eps_line2` | the same, tolerance 0x1.90641p-45 | the same | proved (2) |

## Why so few clauses

The gallery is about *rounding*: `\round_double`, `\exact`, `\round_error`, `ulp`. odin-prover models a float as a real number
and only adds "if no float is NaN or infinite", so a rounding statement cannot even be written, let alone proved. What is
left is the part of each program that is true of the reals and of the machine at the same time: the branch structure, the
decision logic, and the cases where exactness is genuine (`u0 == u1`). See `FRICTIONS.md` for the exact wording that
failed and the two bugs found on the way.
