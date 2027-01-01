# bresenham

[bresenham](https://toccata.gitlabpages.inria.fr/toccata/gallery/bresenham.en.html). The original asserts in the loop that the point is the best one. Here
the rows are returned, and the ensures is about all of them, with the same two invariants, one assert and one lemma.

## How it is proved

The closest-pixel argument now uses a separate lemma over mathematical integers. It bounds every alternative ordinate using the distance to the two neighbouring integers.

## What was in the way

- **`rows` has `width + 1` elements, and the clause is about `0..=width`.** The guess "it's true so far" was only made if both ends were the same.
- **`forall x in 0..=width :: is_best(width, ...)`**: the guess also replaced the other `width`, so it was about a shorter line. Now only the range gets shorter.
- **A pred that is a `forall` about products** was always replaced by its body, and then Z3 has nothing to hold on to. Now the first attempts only know that it's the same pred with the same arguments.
- The `use` isn't needed, but with it the proof takes 0.3 s and not 4 s.
- **Two planted mistakes aren't noticed**, rightly: with `error > 0` it also draws a best line, only the ties are different.
