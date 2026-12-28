# What was in the way

Notes from porting the amortized queue, and what became of them.

|                                         | before          | now    |
|-----------------------------------------|-----------------|--------|
| the original's `client`                 | not expressible | proved, without an invariant |
| `real_client`                           | 20.5 s, no answer | 30 ms |
| `client` with the original's invariants | 700 ms          | 80 ms  |

## Solved in odin-prover

1. **There was no way to count steps.** Now there are ghost variables: `ghost clock: Zahl` next to the definitions, and
   `ghost clock += 1` between two statements. They only exist in clauses, and the code can't use them.
2. **A procedure could only return one thing.** `x, q = pop(q)` works, in clauses the results have their names, or
   `result0`, `result1` and so on.
3. **The invariants of a type had to be repeated everywhere.** Now they can be above the struct.
4. **`2*n` in a clause overflows like in Odin**, so the theorem of the original is wrong for n = 2^62. `Zahl(2) * n` doesn't
   overflow, and an example with such numbers says so.
5. **`-> Nat` was only a comment.** Now it is proved when the pred is defined, and then the proofs can use it.
   There is a warning if it can't be proved.
6. **`&List{l.value, l.next} == l` couldn't be proved**, and so not even `joined(l, nil) == l`.
7. **The invariants had to be written.** What something costs is often only known together with what was saved for it, so
   now it is also tried whether `clock + credits` or `clock - credits` changes like the index.
8. **A wrong clause had to wait for all of the others.** When one check has failed the others don't get a long time anymore.

## Solved later

- Definitions, ghost variables and procedures are known in the whole package.
- The four lemmas about lists in [queue.odin](queue.odin) are used without a `use` and proved without help. They still have to be
  written: without them `real_push` and `real_pop` aren't proved.
- Invariants of a type can't be in a .odin-prover file, and they say nothing about the elements of a slice or behind a pointer.

## Search with a 5,000 ms budget on 28 December

The search for `length_turned` did not settle the length relation after
turning the structure. No failing execution was reported for this lemma.
