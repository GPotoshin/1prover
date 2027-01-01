# split_string

[split_string](https://toccata.gitlabpages.inria.fr/toccata/gallery/split_string.en.html). A string is cut at a separator, at most so many times.

## What was in the way

- `concat ss sep == s` of the original isn't here. As the length of everything together it needs an induction over the pieces, and that didn't come to an end. The number of pieces, the limit, and that no piece but the last one has a separator in it are proved.
