# What was in the way

## Verification on 30 December 2026

16 of 16 declarations proved.

Fast doubling now handles index one directly. For larger indices the addition formulas at neighbouring indices give the two output bounds and justify the intermediate additions.

## Earlier notes from the port

Notes from porting [fibonacci](https://toccata.gitlabpages.inria.fr/toccata/gallery/fibonacci.en.html): Fibonacci numbers in many ways, the sums of Zeckendorf, and how fast they grow. @RESULT@

- **`fib(13) == 233`** is something to calculate, not to prove. 1prover does that for numbers that are written out.
- **A loop that is proved without guesses had no proof that it ends**, because the guesses were left out then. Now it gets a second try with them.
- **Clauses with `int` wrap around**, and that makes them hard. With `Zahl` all of the first nine took 0.4 s together.
- A name that is both a `ghost` and a parameter gave a message that nobody could understand.
- **`by_list` builds the answer out of fresh nodes.** `sum_of_list` clones two of them per step with nothing shared, so it is exponential in
  allocations: fine at 8, about a million nodes by 30. [examples.odin](examples.odin) stops at 8.
