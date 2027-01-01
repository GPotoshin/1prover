# maximum_subarray

[maximum_subarray](https://toccata.gitlabpages.inria.fr/toccata/gallery/maximum_subarray.en.html). The largest sum and the largest product of a part of an array, with six algorithms.

## Still open

- `algo3` is not proved: search budget exhausted
- `algo3_top` is not proved: without algo3

## How it is proved

The linear versions use a recurrence for the best end of what was read, and an induction covers all parts. For the product the smallest and the largest value are followed, so negative numbers are included. Each step relies on the requirement that the sums and products fit.

## What was in the way

- **The sum of a loop and the sum of a pred** only meet with a lemma that takes one more element. Without it `algo4` wasn't found in more than three minutes.
