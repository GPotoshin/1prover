# What was in the way

Notes from porting `verifythis_2019_ghc_sort`. `cutpoints`, `run_of`, `merge` and `copy_run` are proved; `merge_pair`
still has one check odin-prover calls wrong.

- **The list of lists has no counterpart**: `sorted_lists` returns `list (list int)` with `permut (fold_right (++) result Nil) ...` and `num_occ`; odin-prover has no nested slice, so the runs live in one buffer with `start`/`length`, and the merge is written out in `merge_pair` because `calling 'merge' with slices that may overlap isn't supported`.
- **The bounds of a run need `start[k] <= len(tmp) - length[k]`, not the sum**: with `start[k] + length[k] <= len(tmp)` odin-prover builds `start = [9223372036854775807]`, the sum overflows, and `dst[dst_at + x] = tmp[start[i] + x]` comes back `WRONG ... Bounds check failed: 9223372036854775807 is out of range 0..<1`. It needs the subtraction form in the requires, which is also what would stop the `scratch[k] = tmp[start[i] + a1]` report (`3 is out of range 0..<3`).
- **Every pair of slices a procedure touches needs `is_disjoint`**: `changing a slice without 'requires is_disjoint(tmp, dstart)', because they may overlap, isn't supported`, one pair per run.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2019_ghc_sort -all -no-cache -jobs:1 -budget:20000`

- `ghc_sort` — **not proved** — maybe 'invariant 0 < count' doesn't hold before the loop
- `merge_pair` — **not verified** — writing 'dstart', which may overlap 'dst', without 'requires is_disjoint(dstart, dst)' isn't supported
