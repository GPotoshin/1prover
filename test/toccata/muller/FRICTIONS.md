# What was in the way

Notes from porting [muller](https://toccata.gitlabpages.inria.fr/toccata/gallery/muller.en.html): what isn't 0 in an array, in the same order. @RESULT@

- **`count <= nonzero(a, len(a))`** wasn't known in the second loop. A sum of what is never negative doesn't get smaller, and that is a general fact now, for every pred like that.
- There is no invariant to write.
