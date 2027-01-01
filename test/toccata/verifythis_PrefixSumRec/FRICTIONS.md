# verifythis_PrefixSumRec

[verifythis_PrefixSumRec](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_PrefixSumRec.en.html). The sums of all beginnings of an array with an upsweep and a downsweep.

## How it is proved

Both passes get the original array, a workspace, a start and half of the width. The invariant remembers the sums of the left halves for the second pass. The ensures compares every result with the original array.

## What was in the way

- All sums have to fit. With `[0, 0, max(int), 0, 0, 1]` the first version was false, and 1prover showed it.
