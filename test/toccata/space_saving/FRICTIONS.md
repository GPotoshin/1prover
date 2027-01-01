# space_saving

[space_saving](https://toccata.gitlabpages.inria.fr/toccata/gallery/space_saving.en.html). k counters for the values that are there most often.

## Still open

- `space_saving` is not proved: maybe 'invariant forall i in 0..<k :: c[i] >= 0' isn't kept by an iteration

## What was in the way

- The original reads a stream without an end. Here it is a slice, and `count_equal` says how often something was there. Every `y` with more than `len(s) / k` of them is one of the counters.
- `minimum`, `find` and `increment` are proved. For the main loop the counters need a limit, and the sum of all counters has to be the number of elements that were read.
