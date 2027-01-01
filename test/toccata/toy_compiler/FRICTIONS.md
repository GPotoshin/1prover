# toy_compiler

[toy_compiler](https://toccata.gitlabpages.inria.fr/toccata/gallery/toy_compiler.en.html). A compiler from expressions to a stack machine, and that it is right.

## What was in the way

- **The machine must not run out of its stack** and the numbers wrap around as in Odin. `safe` says the first one, and it is proved next to what is computed.
- **The induction is `soundness_gen`**, for any code behind the expression and any stack, as in the original. The steps `binary`, `constant` and `expression` are lemmas of their own.
- The kind of an expression is a number with a limit, `0 <= e.op && e.op <= 3`. Without it 1prover showed an expression with `op = 4`.
