# What was in the way

Notes from porting [vstte10_queens](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_queens.en.html): the N-queens problem by backtracking. Four of six procedures are proved; the counting variant is not.

- `check_is_consistent`, `bt_queens`, `queens` are **proved**.
- `NOT PROVED in count_bt_queens`: three issues. (1) The call of `check_is_consistent` breaks its `requires forall k in 0..<pos + 1 :: 0 <= board[k] && board[k] < len(board)` — after `board[pos] = i`, the proof does not know `i` is in range. (2) The recursive call of `count_bt_queens` breaks its `requires solution(board, pos)`. (3) The invariant `s >= 0` is not kept.
- `NOT PROVED in count_queens`: it relies on `count_bt_queens`, and that is not proved.
- The gap between the proved `bt_queens` and the unproved `count_bt_queens` is that `bt_queens` returns a `bool` (stop at the first solution) while `count_bt_queens` accumulates a count across all branches; the invariants that make `bt_queens` work do not directly transfer to the counting version.
- What it would need: the board-range invariant (`0 <= board[k] < len(board)`) carried as an explicit loop invariant, and the `solution` predicate propagated through the recursion.
