# What was in the way

## Verification on 30 December 2026

12 of 12 declarations proved.

The proof applies `chunks_stay_valid` separately to the columns, rows and squares before continuing the search.

## Earlier notes from the port

[sudoku](https://toccata.gitlabpages.inria.fr/toccata/gallery/sudoku.en.html): the gallery's solver, ported — eight of its twelve propositions are proved, and the four that are open all hang on `more_is_valid`, the lemma that a guess which keeps the chunks valid up to `i` keeps them valid up to `i + 1`. The prover does not establish it and says only `maybe what it says isn't always true`, so `solve_from` reports `it relies on more_is_valid`, `solve` on `solve_from`, and `check_then_solve` on `solve`. What it needs is the arithmetic the file already isolates in `chunks_stay_valid` — that only the chunks of `i` change when the cell at `i` changes, with `cell`, which the file marks `@(opaque)`, unfolded far enough for those indices to be compared.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./1prover test/toccata/sudoku -all -no-cache -jobs:1 -budget:20000`

- `check_then_solve` — **not proved** — it relies on solve, and that isn't proved
- `more_is_valid` — **not proved** — maybe what it says isn't always true
- `solve` — **not proved** — it relies on solve_from, and that isn't proved
- `solve_from` — **not proved** — it relies on more_is_valid, and that isn't proved
