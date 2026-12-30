# Proof obligations for colis

## Verification on 30 December 2026

52 of 54 declarations proved. `split` is trusted. `run_builtin` is trusted.

The short-circuit case of `three_or_from_left` uses the actual result as the witness. The continuing case still covers every pair of intermediate results.

## Earlier notes from the port

## Search with a 5,000 ms budget on 28 December

The semantic uniqueness lemma `one_result` and the reassociation lemmas
`three_and_from_left` and `three_or_from_left` remained open, blocking
`and_and` and `or_or`. The return of `run` still needs the quantified
correspondence with `evals`. Its callers `run_call`, `run_loop` and `run_text`
depend on it. The dependency continues through `run_text` to `run_words`,
and `run_program` needs both `one_result` and `run`.

<!-- what the prover says about the propositions of this folder -->

## The open propositions, on 2026-12-28

`./1prover test/toccata/colis -all -no-cache -jobs:1 -budget:5000` settles 42 of 54 propositions and leaves these open, with its own words:

- `and_and` — **not proved**: without three_and_from_left
- `one_result` — **not proved**: search budget exhausted
- `or_or` — **not proved**: without three_or_from_left, three_or_from_right
- `run` — **not proved**: search budget exhausted — the return breaks 'ensures forall r: Result :: evals(t, s, r, depth) ==> r == result && r.behaviour != .Nothing'
- `run_call` — **not proved**: without run
- `run_loop` — **not proved**: without run
- `run_program` — **not proved**: without one_result, run
- `run_text` — **not proved**: without run
- `run_words` — **not proved**: without run_text
- `three_and_from_left` — **not proved**: search budget exhausted — what it says isn't always true
- `three_or_from_left` — **not proved**: search budget exhausted — what it says isn't always true
- `three_or_from_right` — **not proved**: search budget exhausted

Every one of them is refused rather than proved — nothing here is claimed that the prover did not check. `three_or_from_right` is the one that is only `search budget exhausted`: the prover ran out of time rather than naming an obstruction, so at this budget it is an unknown, and a larger one is what would let its reason be written down.
