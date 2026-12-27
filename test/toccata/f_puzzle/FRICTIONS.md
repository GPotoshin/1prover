# What was in the way

Notes from porting Dijkstra's puzzle. There is no code, only a [.odin-prover](f_puzzle.odin-prover) file.

- **What is only supposed.** `f` is a `pred` without a body, and `axiom` says what is supposed about it. Both look like the rest. In the
  results the axiom is "supposed", and everything that relies on it is "proved with axioms", also when it comes from the cache.
- **An axiom could be nonsense**, and then it would prove everything. So odin-prover tries to prove `false` from the axioms, and says so if it
  can.
- **No proof is written.** `f_is_n` finds the two lemmas above it, and `is_at_least` its induction. Without the lemmas it isn't proved.
- **No example either.** There is no Odin code in this folder, only the [.odin-prover](f_puzzle.odin-prover) file: `f` is a `pred` without a body, with
  its axiom and its lemmas, so there is nothing to call and no `examples.odin`.
