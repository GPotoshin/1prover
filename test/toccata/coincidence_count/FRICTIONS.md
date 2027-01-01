# coincidence_count

[coincidence_count](https://toccata.gitlabpages.inria.fr/toccata/gallery/coincidence_count.en.html). How many numbers are in both of two increasing slices? With one invariant. 16 of 17 planted mistakes are noticed; without the `j += 1` the next iteration does it.

## What was in the way

- **How to count.** The original takes the size of the intersection of two sets. Here it is a pred that counts the elements of a that are in b.
- The variant for slices with duplicates isn't here.
