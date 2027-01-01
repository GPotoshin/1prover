# schorr_waite

[schorr_waite](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite.en.html). Marking a graph without a stack, by reversing links on the way.

## How it is proved

A ghost stack describes the reversed links. What gets smaller is the number of nodes without a mark, then the depth of the stack, then the swing that is pending, so it ends on circles too. The contract promises that the root is marked. That everything reachable is marked and that every link is as before isn't proved: a path in a graph with circles has nothing that gets smaller.
