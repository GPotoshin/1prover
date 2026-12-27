# What was in the way

Notes from porting `verifythis_2019_cartesian_trees`. `find_smaller` and `par` are **proved**, the stack loops and the
tree construction are **not proved** (and take minutes).

- **The page of the gallery has `smaller_left` but not `smaller_right`**, which `construct_dirs` calls; the port writes `smaller_right` as the mirror (scan from the end), and says so in a comment.
- **Task 3 of the original is a `forall` over two pairs of indices**, `forall y z. 0 <= y < x -> left[y] < z < y -> s[z] >= s[y]`, and with the stack invariant next to it odin-prover needs 390 s for `smaller_left` and still says `the invariant that s[stack[top - 1]] >= s[x], for what top has passed isn't kept by an iteration`. It would need the stack to be the monotone sequence of the original, which is what `Decr.sorted my_stack` gives Why3 through a cloned `list.Sorted`.
- **Two slices written in one procedure need `is_disjoint`**: `changing a slice without 'requires is_disjoint(a, dleft)', because they may overlap, isn't supported`, now in the requires of `construct_dirs` and `traversal`.
- `option int` in `dir` has no `None`, so `-1` is the null index and every clause has to say `0 <= x` where the original says `Some`.
