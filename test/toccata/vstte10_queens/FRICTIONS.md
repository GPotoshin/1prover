# vstte10_queens

[vstte10_queens](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_queens.en.html). N queens by backtracking, and the number of solutions.

## What was in the way

- `bt_queens` stops at the first solution. `count_bt_queens` goes through all of them, and its sum has to fit in an `int`. So its invariant limits what was counted so far with factorials.
