# double_wp

[double_wp](https://toccata.gitlabpages.inria.fr/toccata/gallery/double_wp.en.html). A compiler for a small language with `while`, to the code of a stack machine.

## Still open

- `loops` is not proved: search budget exhausted
- `compile` is not proved: search budget exhausted
- `compile_program` is not proved: without compile

## What was in the way

- **`kind: enum {...}` inside of a struct** wasn't supported.
- **`runs` is what the machine does in any number of steps.** Every use of a lemma like "first this part, then that part" had to be written. Now 1prover follows the steps of the machine itself, from the place where it is.
- **The next place of the machine was written out in full every time**, which made 8700 lines for Z3. It is one function with one definition now.
- **What a proof doesn't need is left out**, and that made some of them ten times faster.
