# euler002

[euler002](https://toccata.gitlabpages.inria.fr/toccata/gallery/euler002.en.html). The sum of the even Fibonacci numbers up to a limit.

## How it is proved

The loop checks that there is room before it calculates the next even number, and the last one or two terms are handled on their own. So nothing overflows up to `max(int)`. The statement with `exists` of the original is in `answer`, and the example compares the limits with a second calculation in 128 bits.

## What was in the way

- Why3 has four axioms about the sum. Here it is the recursion that they describe, and `advance` and `finish` are the two steps of the loop as lemmas.
