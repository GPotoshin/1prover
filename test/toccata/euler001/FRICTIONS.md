# euler001

`not proved` — `solve` (`maybe the return breaks 'ensures result == sum_multiple_3_5_lt(n)'`, 20000 runs break nothing) and
`by_loop` (`maybe 'invariant sum == sum_multiple_3_5_lt(i)' isn't kept by an iteration`, `it is proved if this doesn't
overflow: 'sum += i' on line 50`). The lemma `step_no_multiple` is proved.

What it needs: the induction of Why3's `Closed_formula_ind` (with the four cases mod 3 and mod 5), which is a lemma over
`sum_multiple_3_5_lt`, plus a bound so that the sum of the multiples stays inside a machine integer.
