# verifythis_2024_challenge0

[verifythis_2024_challenge0](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge0.en.html). Ropes with `concat`, `split`, `delete` and `insert`.

## How it is proved

A split goes to a tree with fewer nodes. The length doesn't get smaller if the other child is empty. Only the length of the left part is stored as an `int`, so only that one has to fit. The example goes down past two empty children.

## What was in the way

- `is_short` is open in the original. Here it is a leaf with less than 8 bytes, and `concat2` uses nothing else.
