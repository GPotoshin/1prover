# vstte10_max_sum

[vstte10_max_sum](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte10_max_sum.en.html). The sum and the maximum of an array, and sum <= n * max.

## What was in the way

- **`s <= i * m` is false in Odin** for `[4611686018427387903, 0, 0]`: the sum fits, but `i * m` overflows in the clause. It is `Zahl(i) * m` now, and the sums have to fit in the requires.
