# sumrange

[sumrange](https://toccata.gitlabpages.inria.fr/toccata/gallery/sumrange.en.html). Sums of ranges with an array of the sums so far, and with an update.

## What was in the way

- `sum_right` and `sum_split` are the two lemmas that connect the recursion with the array of sums. `changed` says what one update does to all sums behind it.
- The sums have to fit in an `int`. Here the elements aren't negative and the whole sum fits, and `fits` gets the rest from that.
