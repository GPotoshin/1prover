# What was in the way

Notes from porting [cursor_examples](https://toccata.gitlabpages.inria.fr/toccata/gallery/cursor_examples.en.html): a sum with a cursor, over a list and over a slice. 9 proved in 0.3 s with one invariant for each loop. 16 of 18 planted mistakes are noticed, the others are in the test.

- **A cursor is changed by `next(&c)`.** Pointers to structs that change are supported now, see [ring_buffer](../ring_buffer/FRICTIONS.md).
- **`for is_more(a, c)`** hides the condition of the loop behind a call, so it wasn't known that the loop terminates. Now the `ensures` of the procedure says what gets smaller.
- **`start_of_list(l)` for a `^List(int)` was "a value of another type".** The parser of `core:odin` doesn't see the `$T` in `^List($T)`, so the procedure wasn't taken as a generic one.
- **There is no sequence in clauses.** The original keeps the visited elements in a ghost sequence, here it is the number of them.
