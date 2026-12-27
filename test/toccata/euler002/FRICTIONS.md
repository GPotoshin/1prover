# euler002

`not proved` (2 of 2) — `f`: `maybe 'invariant sum == fib_sum_even(m, k)' isn't kept by an iteration`, and `x == fib_even(n)`,
`y == fib_even(n + 1)` (the step is never unfolded); `run` is `not proved` too: `maybe the call of f breaks its 'requires m >= 0'` / `it relies on f, and that isn't proved`.

What it needs: Why3 proves the four axioms `SumZero`, `SumEvenLe`, `SumEvenGt`, `SumOdd` about `fib_sum_even` and the
`fib_even n = 4 * fib_even (n-1) + fib_even (n-2)` lemma, then each loop step follows by computation. odin-prover has no
axioms, so `fib_sum_even` is the recursion those axioms describe, and a recursive predicate is not unfolded at the loop
step. It would also need a bound on `fib` (the sequence passes `max(int)` long before `m = 4 000 000`).
