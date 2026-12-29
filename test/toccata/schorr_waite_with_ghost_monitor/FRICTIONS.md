# Recheck on 29 December 2026

All three declarations prove. The `step` contract now describes the transitions and the frame for previously marked nodes. The recursive monitor starts in the running state, preserves the incoming cursor and decreases the number of unmarked locations on each descent. The public contract guarantees a marked root.

# What was in the way

[schorr_waite_with_ghost_monitor](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite_with_ghost_monitor.en.html): the loop as a `step` state machine, driven by a recursive monitor.

- `NOT VERIFIED in step: assigning to 'right' of something other than a local struct isn't supported` — it reverses `p.right`/`p.left` of a local `p: ^Node`, and a field written through a local is refused, while `p.next = q` on a parameter proves. `monitor` then has only what `step` promises: `NOT PROVED in monitor: maybe it never ends`, `maybe the call of monitor makes nothing smaller`, `maybe the return breaks 'ensures m.t == nil || m.t.mark'`.
- The original's contracts are over ghost memory maps (`left`, `right`, `mark`, `color` as `loc -> ...`), an `inductive path` and `fset` operations; `update heap.right (old heap.right) ...` is a map a procedure both reads and writes.
- What it needs: a writable pointer field reached through a local pointer, and ghost maps of pointers. The code is the original's and the example checks the marking and every pointer.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/schorr_waite_with_ghost_monitor -all -no-cache -jobs:1 -budget:20000`

- `monitor` — **not proved** — maybe the call of monitor makes nothing smaller; maybe the return breaks 'ensures m.t == nil || m.t.mark'; maybe it never ends
- `schorr_waite` — **not proved** — maybe the return breaks 'ensures root.mark'
- `step` — **not verified** — assigning to 'right' of something other than a local struct isn't supported
