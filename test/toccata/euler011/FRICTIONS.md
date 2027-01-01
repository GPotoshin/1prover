# euler011

[euler011](https://toccata.gitlabpages.inria.fr/toccata/gallery/euler011.en.html). The largest product of four numbers in a line, in a grid.

## What was in the way

- The listing in the gallery ends in the middle of `find_max` and only looks in one direction, but its ensures is about all four. The port looks at all four.
- Each direction has its own limits for the row and the column, and they have to be known where the product is calculated.
