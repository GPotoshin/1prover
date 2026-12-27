# What was in the way

Notes from porting the second sudoku solver. Of what Why3 needs as help one invariant is left, and the folder takes about 0.5 s of work.

- **Less to type.** The loop in `check` needs no invariant: odin-prover finds "the result is `is_correct(g, c)`, up to i". That `solve_from` ends
  follows from `c in 0..=CELLS` in its `requires`. The invariant that is left says which grids are out already. It isn't in any other
  clause, so nothing could be guessed from it.
- **Numbers of rows and squares.** `c / 27 * 3 + c % 9 / 3` is a lot of `/` and `%`. Each of `row`, `column` and `square` has an
  `ensures`, so the others only have to know that.
- **A grid is a value here**, so there is nothing to put back, and no `old`.
