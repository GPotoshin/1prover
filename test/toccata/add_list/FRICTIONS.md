# add_list

[add_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/add_list.en.html). A list of integers and floats, summed once with a recursion and once with a loop.

## What was in the way

- **The sum of the floats isn't claimed.** Why3 adds exact reals, where `3.3 + 1.4 = 4.7`. Odin rounds, and the two ways can even differ: for `[1.0, 1e16, -1e16]` one gives `1.0` and the other one `0.0`. An error bound could be said with `#Real` today, but nobody has done that yet. `examples.odin` compares the floats when it runs.
- **The sum of the integers is exact**, also where an `int` overflows, because a sum that wraps around doesn't depend on the order.
- One invariant had to be written, in the loop: `si + add_int(ll) == add_int(l)`. The recursive version needs nothing.
- Why3 leaves its loop with an exception. Here it is a loop over the list.
