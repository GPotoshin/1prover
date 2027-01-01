# ring_buffer

[vstte12_ring_buffer](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte12_ring_buffer.en.html). A queue in a slice of a fixed size, from the VSTTE 2012 competition. It needs no hint. 25 of 28 planted mistakes are noticed, the others are in the test and make no difference: a larger buffer works too.

## What was in the way

- **`r.count += 1` for a `^Ring` wasn't supported,** so the first version returned a new struct from each procedure. Now a pointer to a struct can be changed: the caller passes `&r`, and `old(r.count)` is the
  value before.
- **`assert(pop(data, &r) == x)`** wasn't possible either, because a call that changes something was only allowed on its own. Now it is where the order of the evaluation can't matter.
- **The slice isn't in the struct.** A struct with a slice in it can only be read: two structs could have the same slice, and 1prover would have to know it.
