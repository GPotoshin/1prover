# What was in the way

Notes from porting the register allocation. In the end there is no assert, no `use` and no lemma. `is_complete` is the only thing
that Why3 doesn't need: its expressions can't be nil.

## Solved in odin-prover

1. **Clauses had no structs of their own.** The state of the machine only exists in the clauses, and it has maps in it. Now
   `State :: struct { memory: map[int]int, ... }` can be in a clause, written as in Odin, and so can enums.
2. **22 s without a proof, now 60 ms.** A `forall s: State` was used for every state with the same memory, and using it made
   the next one. A forall like that has two versions now, see `with_strict_patterns()`, and one of the attempts uses the strict one.
3. **`int(x)` did nothing in a clause if x was the result of a pred.** These have no limits, but `int(...)` has to overflow as in Odin.
4. **A helper that calls itself needed a `@Verif`.** `needed()` has no clauses, so it had to be executed where it is called, which
   has no end. Now it is proved like the others, and its callers know what it returns.

5. **An `Expression` had fields that only some of the kinds use.** In Why3 it is a sum type, and now it is a union here too:
   `Expression :: union { Variable, ^Negation, ^Sum }`. The clauses use `switch part in e { case ^Sum: ... }` as the code does, and
   a pred may go on with any part of a union, like `part.left`. What it took:
   - With the union the same proofs needed 49 s of work instead of 5 to 12 s. In `case ^Sum` Z3 still had to find out for every pred
     which variant it is. Now the union is written as `make_sum(...)` in the whole formula there, see `with_known_variants()`.
   - Where two ways through the code come together, the path was `(A && B) || (A && C)`. Now it is `A && (B || C)`, so what is
     known in both is known without a decision, see `either()`.
   - One attempt with bad luck used all of its 5 s, and with other random numbers it was 0.2 s. The long ones start again several times.
   - After this it is 6 to 9 s of work, and proved with all of the random numbers that were tried (`-seed`).
6. **A walk through a formula never ended, about once in 100 runs.** `contains()` looked at a part again wherever it is used, and with
   parts that are shared on every level that is exponential. All such walks use `subterms()` now, with each part once.
7. **`unreachable()` and `panic()`** are understood: they have to be proved to be never reached.

## Still there

- A pred with the result `int` isn't limited to an int. That is right for something like a sum, where it shows that the
  code can overflow, but here it was only "no proof was found". See the notes on explaining what is wrong.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/registers -all -no-cache -jobs:1 -budget:20000`

- `compile_for` — **not proved** — maybe the return breaks 'ensures computes(result, e, r)'

## Search with a 5,000 ms budget on 28 December

At return, `compile_best` must establish `computes(result, e, r)`. The
register allocation argument still needs to connect the chosen instruction
sequence with evaluation of the expression.
