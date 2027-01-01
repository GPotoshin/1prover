# schorr_waite_with_ghost_monitor

[schorr_waite_with_ghost_monitor](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite_with_ghost_monitor.en.html). The loop as a machine with a `step`, driven by a recursive monitor.

## How it is proved

The contract of `step` says which state comes next, and that what was marked stays marked. The monitor begins in the running state, and each descent makes the number of nodes without a mark smaller. The contract promises a marked root.
