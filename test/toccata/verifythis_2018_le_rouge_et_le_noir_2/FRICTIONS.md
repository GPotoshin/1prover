# verifythis_2018_le_rouge_et_le_noir_2

[verifythis_2018_le_rouge_et_le_noir_2](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2018_le_rouge_et_le_noir_2.en.html). In how many ways can 50 tiles be red and black, if at least three red ones are next to each other? The second solution, with the number in a struct.

## How it is proved

The sum goes over the number of free places after the separator, so it visits the same first red tiles in the opposite order, and one more term is one more round of the loop. The sum is Odin's, so it can wrap for large inputs.

## What was in the way

- The original counts the elements of finite sets of sequences. Here the recurrence itself is the specification, `colorings` and `parts`, and not the set.
- The results are those of the original: 1, 1, 1, 2, 4, 7, and 16475640049 for 50.
