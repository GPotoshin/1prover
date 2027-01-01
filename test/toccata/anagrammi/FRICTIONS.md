# anagrammi

## What was in the way

Notes from three small ports.

| | Why3 | 1prover | Time |
|---|---|---|---|
| [anagrammi](https://toccata.gitlabpages.inria.fr/toccata/gallery/anagrammi.en.html) | 1 `requires`, 1 `ensures`, 3 invariants, 2 asserts, 1 lemma, 7 definitions | 3 `ensures`, 2 definitions | 0.14 s |
| [ewd673](https://toccata.gitlabpages.inria.fr/toccata/gallery/ewd673.en.html) | 1 invariant, 1 variant | nothing | 0.03 s |
| [my_cosine](https://toccata.gitlabpages.inria.fr/toccata/gallery/my_cosine.en.html) | 4 `requires`, 5 `ensures`, 1 assert | 1 `requires`, 1 `ensures` | 0.03 s |

## Solved in 1prover

- **anagrammi**: a procedure couldn't return a dynamic array, and `Line{a, b, c, d}` with `Line :: [4]int` wasn't understood, neither in code nor in a clause. All loops have a known number of rounds, so
  they are executed and need no invariant. The clause "every permutation is in the list" is an `exists` inside of a `forall`. For up to 64 values it's written out now.
- **ewd673**: whenever x gets smaller, y gets any number. So neither gets smaller all the time, only the pair does. 1prover tries such pairs now for loops
  whose condition has an `||`.
- **my_cosine**: `cos` is new for `Real` in clauses, with `1 - x²/2 <= cos(x) <= 1 - x²/2 + x⁴/24`. Why3 needs Coq and Gappa for that step.

## Not noticed

`-audit:mutations` finds 8 of 14 changes in ewd673 that are still proved, like `x -= 2`. That is right: the program only promises to end, and it still does.
