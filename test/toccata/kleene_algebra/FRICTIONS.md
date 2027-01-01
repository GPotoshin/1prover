# kleene_algebra

[kleene_algebra](https://toccata.gitlabpages.inria.fr/toccata/gallery/kleene_algebra.en.html). The algebra, and relations as matrices of `bool`.

## Still open

- `star_unfold_left` is not proved: search budget exhausted
- `star_unfold_right` is not proved: maybe what it says isn't always true

## What was in the way

- A relation is a `[]bool` with its `n` next to it, because a slice in a struct can only be read.
- `assoc_mul` is two implications. As one equation it depended on the budget.
- **`star_unfold_left` and `star_unfold_right`** need the pigeonhole: a walk with n + 1 edges visits a vertex twice, so the circle can be left out. That is an induction over a length that is hidden in an `exists`.
