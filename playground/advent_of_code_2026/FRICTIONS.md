# odin-prover frictions from the 2026 puzzle solvers

## Reproduced in this folder

### A local array loop needs arithmetic facts beyond obvious dimension bounds

`count_squares` requires positive dimensions no larger than 1000 and a row-major slice whose length is `width * height`. odin-prover still leaves `result >= 0` unproved and reports that `width * height` and `side * height` might overflow. Random checking found no failing run, but it does not establish the proof. The code is ordinary finite enumeration and the bound is well inside `int`; the missing piece is carrying the dimension bounds into nested-loop index and accumulator proofs.

**Better behavior:** propagate simple precondition bounds through nested loops, and show which bound is missing for each potentially overflowing expression. A useful loop-invariant example for nested enumerations would also help.

### Loop-level `.odin-prover` anchors are difficult to place

I tried adding invariants to the waypoint and square-counting loops with line-level anchors. odin-prover reported either that the target line had no code or that the invariant block did not refer to the `for` line. The contract-only waypoint proof was much easier and proved after removing its lower bound; the square counter still needs a loop invariant to establish the result is nonnegative.

**Better behavior:** report the exact source line and accepted anchor for a loop, and distinguish a stale line anchor from an anchor that names a non-loop statement.

### Division by zero was found quickly, but the puzzle precondition was implicit

The first microwave interpreter implementation divided by an operand without guarding it. odin-prover found the concrete failing state `value = 0, op = 2, a = 0`. The implementation now treats a nonpositive divisor as a no-op; the contract covers the valid positive-divisor branch.

**Better behavior:** include the precondition needed to make an operation safe in the diagnostic, such as `a > 0` for integer division.

### Integer safety in aggregate answers needs loop invariants or explicit bounds

The first Day 1 contract allowed very large nonnegative IDs. odin-prover found a product overflow with a boundary-sized ID. I narrowed the contract to IDs at most one million, which keeps three-factor products within signed `int`, but odin-prover still cannot prove the result nonnegative through the top-three insertion loops. The Day 5 reachable-state sum similarly gets no useful fact at its final summation loop; random runs did not break it, but the aggregate proof remains open.

**Better behavior:** carry value ranges through fixed-size arrays and small bounded loops, and suggest an accumulator invariant that captures the current sum.

### Slice results can need explicit ownership-friendly copying

odin-prover rejected returning a subslice of the dynamically grown Day 8 expansion buffer because another owner could mutate it. The implementation now copies the requested range into a fresh allocation. odin-prover also found invalid empty-seed and overflowing-range states; the formal contract now states the valid seed and range assumptions, while the implementation returns an empty slice for invalid requests.

## Scope and input limitations

- The example runner uses small locally chosen inputs and passes.
- The public puzzle pages expose first prompts and examples. The second prompt for each day is unlocked after solving the first while signed in.
- Personal inputs are account-specific. They were not available in this workspace, so these solvers take parsed arrays and grids instead of embedding personal input files.
- Day 12’s recursive solution composes four-port room distance matrices, so it avoids materialising the expanded map. Its odin-prover run was stopped after more than a minute; odin-prover was still exploring dynamic queue index bounds in the leaf-room BFS.

## Verification snapshot

Command:

```sh
./odin-prover playground/advent_of_code_2026/proofs.odin-prover -no-cache
```

The last full run before the ownership-safe Day 8 change reported nine proved, five not proved, and two not verified. The latest targeted run for Day 5 membership and Day 8 password expansion reported two proved and one not proved: `contains_int` and `expand_password` proved, while `microwave_reachable_sum` still needs an invariant for the final sum loop. `count_squares` remains not proved. The Odin example runner passes. The Day 12 implementation is present, but its proof did not finish within the run window.
