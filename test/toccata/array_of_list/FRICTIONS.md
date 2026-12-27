# What was in the way

Notes from porting [array_of_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/array_of_list.en.html): the elements of a list go into a new array, and back.
2 proved in 0.2 s. The original has 2 loop invariants, here odin-prover finds all 6. 9 of 9 planted mistakes are noticed.

- **A procedure couldn't return a slice.** Now it can if the slice is new: from `make`, from a call, or nil. A parameter can't be returned, because then two would have it.
- **`1 + length(l.next)` overflowed.** Nothing said that a list has fewer elements than the memory has bytes. Now the size of every list and tree that is really there is limited.
- **The invariant "what is left of the list after i elements"** had to be written. Now it's one of the guesses.
