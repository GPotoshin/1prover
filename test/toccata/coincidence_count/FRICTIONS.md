# What was in the way

Notes from porting [coincidence_count](https://toccata.gitlabpages.inria.fr/toccata/gallery/coincidence_count.en.html): how many numbers are in both of two increasing slices? 2 proved in 0.4 s with one invariant. 16 of 17 planted mistakes are noticed; without the `j += 1` the next iteration does it.

- **How to count.** The original takes the size of the intersection of two sets. Here it is a pred that counts the elements of a that are in b.
- The variant for slices with duplicates isn't here.
