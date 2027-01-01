# patience

[patience](https://toccata.gitlabpages.inria.fr/toccata/gallery/patience.en.html). The card game of VSCOMP 2014, problem 1: the smallest number of piles is the length of the longest increasing subsequence.

## Still open

- `play_game` is not proved: maybe the return breaks 'ensures exists s: ^Cards :: increasing(s) && subsequence(s, input) && pile_length(s) == count_piles(result)'

## What was in the way

- The game itself is proved. The theorem is stated in `play_game`, for lists, and it is open.
- The original has a ghost record with seven maps: where a card lies, how high the piles are, and which card was on top of the pile before. The increasing subsequence is found by going back from the last pile. A pile alone doesn't say where its cards came from.
- The other half, that no subsequence is longer, is the [pigeonhole](../pigeonhole/FRICTIONS.md).
