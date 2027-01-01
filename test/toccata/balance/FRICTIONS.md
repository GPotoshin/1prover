# balance

The puzzles with a balance. Nothing in here is written only to help with a proof: no assert, no `use`, no lemma, no
invariant. The whole folder takes about 5 s of work, at first one of the procedures got no proof in 350 s.

## How it is proved

Each position contributes either its weight or zero to the total. The solver can check this expression directly against the sum specification. The blind solvers still use only the balance outcomes and their original weighing budgets.

## What was in the way

- **Nobody may cheat.** In Why3 a type hides the weights. In [no_cheating.odin](no_cheating.odin) the solution only says which balls go
  on which side, and `weigh` counts the weighings with a ghost variable.
- **`for i in 0..<8 do if i in set`** is a loop with a known number of rounds, so it's executed round by round and needs no invariant.
- A loop like that over a set still takes the most time of all: up to 2 s for `weigh`.
