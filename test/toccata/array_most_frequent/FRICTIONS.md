# What was in the way

Notes from porting [array_most_frequent](https://toccata.gitlabpages.inria.fr/toccata/gallery/array_most_frequent.en.html): the value that occurs most often in a sorted array. @RESULT@

- `array_most_frequent.odin:18: NOT PROVED in most_frequent: maybe 'invariant m == count_equal(a, r, 0, i)' isn't kept by an iteration`. The invariant of `c` (`c == count_equal(a, a[i - 1], 0, i)`) holds only because the array is sorted: when the value changes at the next position, the run of the old value ends and the new one has count 1. odin-prover would have to use `is_sorted(a)` to see that a value that is bigger than everything before it occurs 0 times before it, which needs the fact `count_equal(a, x, 0, i) == 0` for an x that is not in the prefix — that fact is nowhere for Z3 to trigger on.
- One clause only, so the folder is one failing check away from proved; the code and the example are what the original says.
