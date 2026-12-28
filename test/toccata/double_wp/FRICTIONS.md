# What was in the way

Notes from porting [double_wp](https://toccata.gitlabpages.inria.fr/toccata/gallery/double_wp.en.html): a compiler for a small language with `while`, to the code of a stack machine. @RESULT@

- **`kind: enum {...}` inside of a struct** wasn't supported.
- **`runs` is what the machine does in any number of steps.** Every use of a lemma like "first this part, then that part" had to be written. Now odin-prover follows the steps of the machine itself, from the place where it is.
- **The next place of the machine was written out in full every time**, which made 8700 lines for Z3. It is one function with one definition now.
- **What a proof doesn't need is left out**, and that made some of them ten times faster.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/double_wp -all -no-cache -jobs:1 -budget:20000`

- `compile` — **not proved** — it relies on loops, and that isn't proved
- `compile_program` — **not proved** — it relies on compile, and that isn't proved
- `loops` — **not proved** — maybe what it says isn't always true

## Search with a 5,000 ms budget on 28 December

The two compiler postconditions left open were `computes(result, e)`
for `compile_expression` and `decides(result, c, jump_if, offset)`
for `compile_condition`. Each relates generated code to its source expression.
