# defunctionalization

[defunctionalization](https://toccata.gitlabpages.inria.fr/toccata/gallery/defunctionalization.en.html). The direct semantics of a language of constants and differences, and the machine that gives the same number without a recursive interpreter. The variants with continuations, errors and reductions aren't here.

## What was in the way

- **Why3's `int` has no limit.** Here every clause of the machine has `fits` and `is_cont`, which leave room for one subtraction. Without them 1prover showed a program whose numbers reach `min(int)`.
- Rule a1 of `eval_cont` pushes an `A2`, and a2 subtracts it. Written as one subtraction the recursion goes to a field, and that is something smaller.
