# vstte10_max_sum

`not proved` — `max_sum`, and both clauses are `WRONG` with a concrete array:
`'invariant s == sum_of(a, 0, i)' isn't kept by an iteration ... with a = [1, 9223372036854775807], n = 2 ...
's += a[i]' on line 34 overflows there: 1 + 9223372036854775807 is -9223372036854775808`, and
`'invariant s <= i * m' ... 'i * m' overflows in this clause: 3 * 4611686018427387903 is -4611686018427387907`.

What it needs: Why3's `int` is unbounded, so neither `sum a 0 n` nor `i * m` can overflow. odin-prover's `int` is a machine
integer and the same two clauses are false for arrays near `max(int)`. Adding
`requires sum_of(a, 0, n) <= max(int) && n * sum_of(a, 0, n) <= max(int)` fixes the counterexamples, but the run then
takes 62 s and still does not prove it.

## Machine arithmetic witness

For `max_sum` on `[4611686018427387903, 0, 0]` and `n = 3`, the sum
and maximum both equal the first element. At the third iteration `i * m`
overflows signed 64-bit arithmetic, making `s <= i * m` false. Widening
only the accumulator leaves the bound itself vulnerable to overflow.
