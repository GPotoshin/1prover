# verifythis_2017_odd_even_sort_rearranging

[verifythis_2017_odd_even_sort_rearranging](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2017_odd_even_sort_rearranging.en.html). The odd-even sort that swaps any two elements in the wrong order, and ends because of the entropy.

## What was in the way

- The weight of the array gets smaller with each swap. `difference` says by how much for one swap of neighbours, and `lighter` that it is less.
- The products in `swap_lowers_entropy` have to fit, so there `m` is at most 1,000,000 and `j` at most 1,000. Without these limits 1prover showed a counterexample.
