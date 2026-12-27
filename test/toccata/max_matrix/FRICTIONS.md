# What `max_matrix` leaves unproved

- The sum the best is made of, and with it Why3's `sum_ind` and `result >= sum_from(...)`: `NOT PROVED in sum_ind: maybe what it says isn't always true - 178 runs of the code don't break it`. It would need an induction over the recursive `sum_from` at a symbolic offset; `decreases rows - i` and a `sum_same` companion next to it do not get it either.
- `inv table`, that an entry is the best for its key: a key must be an `int` (`expected 'int', got 'Key'` for `map[Key]int`, `a map with other keys than int, in a struct, or in anything else isn't supported` for `map[Set]int`), and no clause turns a set of columns back into an `int`. It would need keys or values of a struct or a `bit_set`, or the bits of one readable as an `int`.
