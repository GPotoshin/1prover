# same_fringe

[same_fringe](https://toccata.gitlabpages.inria.fr/toccata/gallery/same_fringe.en.html). Do two trees have the same leaves from left to right, without building the lists?

## How it is proved

Two asserts connect the rest of the enumeration at `i` with the whole one at `i + 1`. That separates the first element from the recursive comparison.
