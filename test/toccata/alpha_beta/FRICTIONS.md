# What was in the way

Notes from porting alpha-beta pruning. There are 6 clauses, none of them trusted, and nothing about the
loop. Why3 has 18: 2 `requires`, 12 `ensures` and 4 `variant`.

The specification is one line: `clamp(result, alpha, beta) == clamp(evaluate(g), alpha, beta)`. Why3 says the same with three cases for a
game (below alpha, in between, above beta) and two for a list of moves.

## Solved in odin-prover

1. **A loop through a list that calculates a maximum** had no invariant. For `max(first, rest)`, `min` and `+` there is a guess now: what was
   calculated so far, together with the rest of the list, is the result for the whole list.
2. **`max(int)` and `min(int)`** weren't numbers in a clause or a constant.
3. **`clamp`** is built in, for the code and for clauses.
4. **`decreases` for a circle**: `evaluate` calls `best_of`, and that calls `evaluate`. The order of the two is found.

## Still there

- `ensures result >= -INF` is there three times. It is about Odin's `int`: `-min(int)` overflows. In Why3 the numbers have no end.
- Of 19 changes that should break something, 16 are refused. The other three are harmless: two search more than they have to, and one never ends.
- `search_all` could be a lemma, but as a procedure it is what somebody would call.
