# counting_sort

[counting_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/counting_sort.en.html). Counting sort, into another slice and in place.

## What was in the way

- **`count_equal` says nothing about a sum over the values.** So `count_below(a, v, n)` counts the elements below `v`, and one lemma says that it grows by `count_equal(a, v, 0, n)` from `v` to `v + 1`. That is also where the writing position is at the beginning of each value.
- **A write and a count under a `forall`** were too much at once. `count_equal_write` says what one write does to the count of one value, and takes 9 ms.
- **Counting and writing are procedures of their own**, `count_into`, `emit_counts` and `emit_counts_out`. In one piece the proof took more than a minute and wasn't found.
- `emit_counts` still takes several seconds, so with a small budget it can stay open.
