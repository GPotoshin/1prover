# What was in the way

Notes from porting [verifythis_PrefixSumRec](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_PrefixSumRec.en.html):
the upsweep/downsweep parallel prefix sum, with the recursive `upsweep` and `downsweep` and their contracts.

- `WRONG in upsweep: the return breaks 'ensures a[right] == sum_range(old(a), left - (right - left) + 1, right + 1)'`,
  with `a = [0, 0, 9223372036854775807, 0, 0, 1], left = 3, right = 5`, and the note
  `'a[left] + a[right]' on line 55 overflows there: 9223372036854775807 + 1 is -9223372036854775808`. Why3's `int` is
  unbounded and Odin's is not, so the sum the source writes down is a different value once it wraps. Bounding the elements
  in a `requires` moves the problem (the bound is not inherited by the recursive calls of a slice that the recursion
  rewrites) and gives counterexamples against the recursive calls instead, so the clauses are kept as the source states
  them and the overflow stands as the reason.
- `WRONG in downsweep: the return breaks 'ensures partial_sum(a0, a, left, right)'` with
  `a0 = [0], a = [-1, 0, 0, 0, 0, 1], left = 0, right = 1`, and
  `WRONG in downsweep: the call of downsweep breaks its 'requires a[right] == sum_range(a0, 0, left - (right - left) + 1)'`:
  the recursive calls are only as strong as `is_power_of_2 (right - left)`, because the source's `phase1` is not there to
  say what the children hold.
- `WRONG in compute_sums: the return breaks 'ensures forall i in 0..<len(a) :: a[i] == sum_range(old(a), 0, i)'`: the two
  above, in the caller.
- What the source has and odin-prover cannot state: the inductive `phase1 left right a0 a`. It is what carries "the left child
  of this node holds its segment's sum" to the recursive calls, and without it the recursive preconditions are only as
  strong as `is_power_of_2 (right - left)`; `10 s` of the run is spent on exactly those calls. The tree shape itself
  (`go_left`, `go_right`, `is_power_of_2 x = exists k. x = power 2 k`) is written and does parse.
- `odin run` on the folder reproduces the source's own `test_harness` assertions (prefix sums `0 3 4 11 11 15 16 22` of
  `3 1 7 0 4 1 6 3`) and checks every power-of-two length from 2 to 32 against a running sum.
