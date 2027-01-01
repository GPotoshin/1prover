# array_most_frequent

[array_most_frequent](https://toccata.gitlabpages.inria.fr/toccata/gallery/array_most_frequent.en.html). The value that occurs most often in a sorted array.

## What was in the way

- The count of the current value is right only because the array is sorted: if the next value is another one then it is a new one. That is the invariant of `c`, and it had to be written.
