# binary_heaps

The [binary heaps](https://toccata.gitlabpages.inria.fr/toccata/gallery/vacid_0_binary_heaps.en.html) of the VACID-0 benchmarks, with heapsort and its test. All 5
are proved in 0.13 s, with one lemma. The original has 33 lemmas and 4 axioms about bags, parts of arrays and parents, and a part of it is proved by hand in Coq.

## Still open

- `extract_min` is not proved: search budget exhausted
- `heap_sort` is not proved: without extract_min
- `test_harness` is not proved: without heap_sort

## Solved in 1prover

1. **A procedure couldn't have a `^[dynamic]int`.** That is how one writes something that grows in Odin. Now `append`, `pop` and `clear` work on it, `len(old(h))` is the length before,
   and a call may change the length. As for slices, two of them need `is_disjoint` if something is written.
2. **What `count_equal` is after one element was set** wasn't known. Here a hole moves through the heap, so that happens in every round.
3. **A `[dynamic]int` in a clause** can be used where a pred wants a `[]int`.

## What had to be said

- What the original calls the bag of a heap is `count(h, e)` for all `e` here. The invariant with it is the same before and after the first round, so the original's two cases
  (`i == n` and `i < n`) are one.
- `extract_min` also promises that its result isn't more than what is left. The original gets that from its axioms about the smallest element of a bag.

## Still in the way

- `for x in a do append(&b, x)`: nobody guesses that `b` is a copy of what was read so far, so heapsort says how often everything is in the heap.

- `extract_min` takes 2 to 19 s, and with 20 s for a search it isn't found every time. Then `heap_sort` and `test_harness` are open as well, because they call it. The last
  commit has the same (one of three runs).
