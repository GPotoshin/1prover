# What was in the way

Notes from porting `verifythis_2018_mind_the_gap_1`. `left`, `right`, `delete_char` and `insert` are **proved**;
`growth`, `grow` and `insert_growing` are **not proved**.

- **`growth` cannot prove `ensures result > 0`**: odin-prover says `the return breaks 'ensures result > 0'` and, one line up, `maybe a pointer is nil at its field 'growth'`. A `^Gap` may be nil as far as it knows, so the field has no value; it would need `g != nil` in the requires, which odin-prover does not derive from the caller.
- **`grow` cannot show that a new slice has a non-negative length**: `maybe the length of a new slice is negative`, `it is proved if this doesn't overflow: 'len(data) + k' on line 75`. It needs `0 <= g.growth` upper-bounded so that the sum does not overflow, and odin-prover has no way to say that a struct field is bounded for every use.
- **Why3's `insert` does `if g.l = g.r then grow (); ...` in place**, which Odin cannot do because `grow` gives back a new array. The port splits it into `insert` (there is room in the hole) and `insert_growing` (make room first), and the split is where the proof of the original's single operation would have to be joined again.
