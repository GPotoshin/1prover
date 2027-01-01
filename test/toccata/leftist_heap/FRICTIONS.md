# leftist_heap

[leftist_heap](https://toccata.gitlabpages.inria.fr/toccata/gallery/leftist_heap.en.html). Leftist heaps with `merge`, `insert` and `delete_min`.

## What was in the way

- `root_minimum` is the one lemma: the root is the smallest element of a heap. The original has it too.
- `merge` also promises what its root is, `result.value == min(h1.value, h2.value)`, so its caller can compare it with the value above.
