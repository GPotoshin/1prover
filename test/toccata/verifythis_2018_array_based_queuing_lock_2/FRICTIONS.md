# What was in the way

Notes from porting `verifythis_2018_array_based_queuing_lock_2`. `fetch_and_add` is proved; the ring of waiting tickets
is not.

- **`consecutive_implies_sorted` is false once the tickets wrap at `k * n`**: odin-prover answers `WRONG in consecutive_implies_sorted: what it says isn't always true`, so the lemma stays a comment. The original's `tick` has a ghost `v` that is unbounded, which is what makes it true there.
- **The ring index needs clamping in the code**: `t[i - n if i >= n else i]` gave `Bounds check failed: -1 is out of range 0..<1`, so `enqueue` now normalises `j` with `for j >= n { j -= n }` and says `0 <= r.first && r.first < n` in the requires.
- **The postconditions on `r.count` are dropped**: with `r` a `^Ring` that may be nil for odin-prover (`maybe a pointer is nil at its field 'count'`), `ensures r.count == old(r.count) + 1` is not provable, so `dequeue` and `head` only carry the requires.
- What is left is the faithful ticket machinery: `Tick{b, v}` with `b` wrapping at `k * n`, `fetch_and_add`, `enqueue`/`dequeue`/`head`, and `queue_ok` as a property of a consecutive queue.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/verifythis_2018_array_based_queuing_lock_2 -all -no-cache -jobs:1 -budget:20000`

- `acquire` — **not proved** — maybe the return breaks 'ensures r.count == old(r.count) + 1'
- `release` — **not proved** — maybe the return breaks 'ensures r.count == old(r.count) - 1'
