# array_of_list

[array_of_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/array_of_list.en.html). The elements of a list go into a new array, and back.
The original has 2 loop invariants, here 1prover finds all 6. 9 of 9 planted mistakes are noticed.

## What was in the way

- **A procedure couldn't return a slice.** Now it can if the slice is new: from `make`, from a call, or nil. A parameter can't be returned, because then two would have it.
- **`1 + length(l.next)` overflowed.** Nothing said that a list has fewer elements than the memory has bytes. Now the size of every list and tree that is really there is limited.
- **The invariant "what is left of the list after i elements"** had to be written. Now it's one of the guesses.
