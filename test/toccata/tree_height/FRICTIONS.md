# What was in the way

Notes from porting [tree_height](https://toccata.gitlabpages.inria.fr/toccata/gallery/tree_height.en.html): the height of a tree without a deep recursion: with a loop over a stack, with a recursion over one, and with little space. 7 proved in 1 s. 47 of 50 planted mistakes are noticed; the others divide the limit differently, and that only costs time.

- **The loop has two kinds of iterations,** down and up, and needed a `decreases` that counts both. That one is still written by hand, as in the original.
