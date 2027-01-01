# there_and_back_again

[there_and_back_again](https://toccata.gitlabpages.inria.fr/toccata/gallery/there_and_back_again.en.html). The convolution of two lists and the palindrome, walking there and back once (Danvy and Goldberg).

## How it is proved

`split_last` connects the head of what is left with the last element of a beginning that isn't empty. `take_all` is for two lists of the same length. Both are proved by induction.

## What was in the way

- The `exists` of the original, a beginning `y0` with `y = y0 ++ ys`, is an explicit argument here: `ys == drop(y, length(x))` and `result == pairs(x, take(y, length(x)))`.
- The palindrome is about a slice with two indices and not about a list of twice the length. `return false` is the exception of the original.
