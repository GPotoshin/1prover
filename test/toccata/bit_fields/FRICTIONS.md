# What was in the way

Notes from porting [bit_fields](https://toccata.gitlabpages.inria.fr/toccata/gallery/bit_fields.en.html). 2 proved in 1.4 s, without a hint. 12 of 12 planted mistakes are noticed.

- **A mistake that odin-prover found in my clauses:** `low + size <= 64` is also true for `low = 5` and a `size` near 2^64, because `uint` wraps. The example showed that at once.
- **`forall i in 0..<64 :: bit(x, i + int(low))`** never came to an end, because it changes from bits to an `int` and back 64 times. With `i: uint` it's a question about bits only.
- **That `get_field(set_field(x, v)) == v`** doesn't follow for Z3 from what the two ensures say about every single bit. It would have to try all 64 of them.
