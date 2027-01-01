# What was tried

Notes for whoever wants to change 1prover and doesn't want to find everything out again. They tell what was true when they were written. What is true today is in [REPORT.md](../REPORT.md) and
[test/STATUS.md](../test/STATUS.md).

| | |
|---|---|
| [WHAT_WORKED.md](WHAT_WORKED.md) | ideas that paid off, and why |
| [WHAT_DID_NOT_WORK.md](WHAT_DID_NOT_WORK.md) | dead ends, and ideas that were wrong proofs |
| [FRICTIONS_AND_FIXES.md](FRICTIONS_AND_FIXES.md) | the mistakes that were found in 1prover, in their order |
| [PERFORMANCE.md](PERFORMANCE.md) | where the time goes, and what made it less |
| [PORTING_PLAYBOOK.md](PORTING_PLAYBOOK.md) | how to port a program so that its proof says something |

## When

- **24 December 2026**: the parser for clauses, Z3, and the first ports, from sorts to an interpreter for a shell. Proofs in processes of their own, the cache, `.1prover` files and bits.
- **25 December**: lemmas that are found, packages, generics, unions, floats with rounding errors, Advent of Code, 30 more ports, and one induction for everything.
- **26 and 27 December**: several agents at once. Control flow, conversions of types, the contracts for `core:`, 1prover on its own source, and the rest of the Why3 gallery. Until the 27th this project was called
  fafnir, which was taken already.
- **28 to 30 December**: links between records, counterexamples that are only shown if a run breaks, and every test with its verdict and its reason.
- **31 December**: pointers, maps with any key and the rest of Odin's overview, exact numbers in clauses (`#Real`), contracts that find their code by what it says, `modifies`, `witness`, and results that are records.
- **1 January 2027**: cleaned up. The notes of the agents, their experiments and the reports of single days are gone. They are in the commits up to `68adc81`.

## Writing something down

What was asked, the smallest example, what came out (proved, wrong, refused, no time), what was changed, and why it worked or not. `WRONG with a = [1, 1]` is better than "did not work".
