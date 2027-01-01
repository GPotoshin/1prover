# verifythis_2019_ghc_sort

[verifythis_2019_ghc_sort](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2019_ghc_sort.en.html). The sort of GHC: it cuts the array into runs and merges them.

## Still open

- `ghc_sort` is not proved: maybe the call of merge_pair breaks its 'requires forall k in 0..<count :: 0 <= start[k] && 0 <= length[k] && length[k] <= len(tmp) - start[k]'

## What was in the way

- The original has a list of lists. Here the runs are in one buffer with `start` and `length`.
- **`start[k] <= len(tmp) - length[k]`** has to be written with the difference. With the sum `start = [max(int)]` overflows, and 1prover showed that.
- The merge is written out where it is needed, because two parts of one slice can't be passed to a procedure that writes one of them.
