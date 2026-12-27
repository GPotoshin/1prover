# What was in the way

Notes from porting the Esterel sets, and from the rewrite of odin-prover that followed. The port itself needs 4 lines of
clauses and no assert. The original has about 6 asserts and a ghost set.

## Solved in odin-prover

1. **No bits at all.** `bit_set`, `u8` to `u64`, `in`, `transmute`, `| & ~ &~ << >>`, `max(a, b)` and the bit intrinsics were
   missing. They are bit vectors in Z3 now, and a `forall` over the bits is written out for every bit.
2. **A new type touched a dozen switches**, because a type was a flat struct. Types are unique pointers now, and can nest.
3. **Everything was printed from everywhere.** There is a list of log entries now. Each belongs to one theorem and is only
   printed when it is finished, in the order of the file.
4. **Bounds, `decreases` and copies of the clauses in every loop.** They are inferred, see `loops.odin`: from the header of the
   loop, from the `ensures` with the index instead of the end, and from what is returned after the loop.
   `-inferred` prints them. All of them are proved like any other invariant.
5. **Helpers like `swap` needed a contract.** Without clauses they are executed where they are called.
6. **Only luck decided how long a difficult check takes.** An attempt isn't started again if nothing else is waiting, and a
   twin with other random numbers helps it. `-attempts` prints what was tried.
7. **The facts about `is_permutation` were tried last**, which had made the sorts 4 times slower.
8. **Loading took longer than reading the cache**: lines were counted from the start of the file for every word.
9. **A set of 60 numbers in an example.** It is printed as `{0, 2..=15}`.

## Still open

- `count_ones` is slow (5 to 9 s for "is a power of two").
- A proof that is wrong can take 20 s until it is refused, if Z3 finds neither a proof nor an example.
- Loops with a label, `#reverse`, and loops inside of helpers without clauses aren't supported.
- Lemmas still need their `decreases` and `use`. That is most of what is left in colis and symbolic.
