# verifythis_2015_dancing_links

[verifythis_2015_dancing_links](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2015_dancing_links.en.html). Taking an element out of a circular list and putting it back.

## How it is proved

The first and the last index are handled on their own, and not with `%`. Before the links come back, the proof looks at the last one and at the element that isn't in the circle.

## What was in the way

- Both arrays are written, so they have to be disjoint. 1prover names the pair that is missing.
- The sequence of the original is a slice, and `is_list` says which element comes after which one.
