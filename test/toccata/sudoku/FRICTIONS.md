# sudoku

[sudoku](https://toccata.gitlabpages.inria.fr/toccata/gallery/sudoku.en.html). A solver for sudoku that tries one cell after the other.

## What was in the way

- `chunks_stay_valid` says that only the chunks of a cell change with it. It is used for the columns, the rows and the squares one after the other, and then the search goes on.
