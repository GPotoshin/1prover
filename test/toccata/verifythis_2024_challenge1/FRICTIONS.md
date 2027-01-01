# verifythis_2024_challenge1

[verifythis_2024_challenge1](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge1.en.html). Copying an array in blocks with a permuted order.

## What was in the way

- `permute` gives back a permutation and its inverse. Here they are written into two slices that the caller gives.
- `all_subsegments` is the theorem: if every block was copied then everything was. `one_block` uses the inverse to find out when block `j` was copied, `inside` has the product that Z3 needs for the limits, and `prefix_copied` is the induction.
