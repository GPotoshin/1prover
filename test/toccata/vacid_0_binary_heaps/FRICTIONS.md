# vacid_0_binary_heaps

[vacid_0_binary_heaps](https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_binary_heaps.en.html). The heap of VACID-0 on a dynamic array, with the number of times each element is in it. [binary_heaps](../binary_heaps/FRICTIONS.md) has the same with another contract.

## What was in the way

- `extract_min` takes long and isn't found with a small budget. `heap_sort` and `test_harness` depend on it.
