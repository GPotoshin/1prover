# What worked

Ideas that survived real proofs, and why.

## The language

- **Clauses on ordinary Odin.** The code that is proved is the code that runs. A `.1prover` file is for code that shall stay as it is. A second language for specifications was never needed.
- **What nobody has to write**: an index is inside of its slice, nothing is divided by zero, a sum with `Zahl` in its clause doesn't wrap, every call keeps its `requires`, loops and recursion end, `panic` isn't
  reached. Contracts written by hand are incomplete exactly there.
- **`Nat` and `Zahl` are exact, `int` wraps.** One word in a clause says which of them is meant, and a lemma about one is never used for the other.
- **`#Real` in front of a proposition** (31 December). The clause is exact and the code stays as it is: `#Real result == x - y` is Sterbenz's theorem and not an identity. Numbers are tried first and bits second, so
  nobody chooses a model. "No float is NaN or infinite" is a question that is asked after the proof, and mostly the limits in the clauses answer it. Two facts about rounding were worth more than any strategy: below
  2^k the error is at most 2^(k-54), and a rounded result never crosses a float. Built during the proof, the terms for that question alone lost `slse`, so they come after it.
- **A contract that names its loop or quotes its code** (31 December) instead of a position and a hash. 280 blocks became 261 contracts, and the search for where a block might have gone is no longer there.
- **`modifies` was cheap, because there is one procedure that writes.** `places.odin` had made one out of all of them a week before. What callers and loops know in return replaced about 20 invariants of the kind "and
  the rest is as before".

## Finding proofs

- **Few clauses first.** In December 21 ports needed 115 helper clauses, and 196 in Why3. For the next five it was 8 against 77. Write the smallest contract, let 1prover guess, and add an invariant only if a
  message names a fact that is really missing. `-audit:hints` tells afterwards what isn't needed.
- **Guesses come from schemas, attempts from strategies**, and one proof decides if a guess is used: invariants from the `ensures` and the head of a loop, loops with few rounds written out, one induction over whatever gets
  smaller, witnesses for `exists`, lemmas that are found in calculated values.
- **Small procedures with small contracts.** The general counting sort failed for 100 seconds as one proof. With `count_into`, `emit_counts` and a lemma about one write (`count_equal_write`) it takes 7.
- **Every attempt is in one queue.** What isn't solved goes back and gets more time later. Nothing waits for a stage to end, and a query that hangs costs only itself, because every attempt is a process.

## Trust

- **A wrong claim for every feature.** First a folder in `test/`, then its false sibling in `test/wrong`, then the code. A feature that proves the false one is worse than none. Since 31 December there is also a
  folder for each rule of the clauses (`test/wrong/language`): the review of the syntax had found a false proof there within an hour.
- **`WRONG` needs a run.** The code is compiled with its clauses and runs with the example. In December all 33 examples of 30 wrong programs, and 77 of 77 for programs with a random mistake, did in Odin what was printed.
- **Programs that calculate the right answer** (31 December). Odin runs 222 small programs, and 1prover is asked if it's that value, another one, or one more. Two false proofs on the first evening: a loop that writes
  through `new(int)`, and a loop over an array that grows. Nobody had to write a clause.
- **Mistakes on purpose.** `-audit:mutations` changes the code and lists what the contract doesn't notice, `-audit:requires` leaves out one `requires` after the other, `-repeat` uses other random numbers.
- **The compiler's warnings.** Eleven "may keep a reference to the stack" led to a copied map that shared its slots, and to a panic that had looked random for weeks.

## 1prover on its own source

- It found an interval that was too narrow, a missing check for `nil`, two names that were declared twice in a library for the runs, and on 31 December a graph of calls that took the cube of 2,000 procedures. The tests are
  too small to show such a thing. With a bit for every pair it takes 2 seconds.
- The contract of `is_promise` was `WRONG` one minute after a new kind of goal was added. The contract was the outdated one that time. But somebody had to look, and that is what it is for.

## Code

- **Records instead of text** (31 December). `-ask` said yes to something false, and a row said `wrong` under a message that said `NOT PROVED`. Each part had looked for words in the text of another one. Now a goal
  and a message are records, and the terminal, the JSON, the cache and the runs read their fields. Six repairs became one.
- **One line that decides where output goes**, instead of a check in every procedure that writes. Then a search through the source can show that nothing else writes to stdout.
- **Do repeated work once.** Of all the changes to how data is laid out only this one made anything faster, see [PERFORMANCE.md](PERFORMANCE.md).
