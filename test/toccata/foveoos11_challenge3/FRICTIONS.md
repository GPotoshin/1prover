# What was in the way

Notes from porting [foveoos11_challenge3](https://toccata.gitlabpages.inria.fr/toccata/gallery/foveoos11_challenge3.en.html): the two values that are in the array twice. The code and every clause of the original are here; the proof is not.

- odin-prover says `NOT PROVED in two_equal_elements: maybe the return breaks 'ensures appear_twice(a, v1, n + 2)'` (and the same for `v2`), with `1122 runs of the code don't break it, so it may be right and only need another clause`.
- What it needs is the pigeonhole step the original gets from Why3's `appear_twice` reasoning: n + 2 slots hold at most n values, so two values repeat, and the loop that flags each value it has seen meets both of them. With n + 2 elements over n values that is arithmetic over a `count_equal` per value, which no clause here states.
- The rest — that `deja_vu[v]` is set exactly when v is in `a[0 ..< i]` — is written as `deja_vu[v] == (count_equal(a, v, 0, i) >= 1)` and is kept.
