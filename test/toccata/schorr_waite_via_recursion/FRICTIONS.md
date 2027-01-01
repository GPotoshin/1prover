# schorr_waite_via_recursion

[schorr_waite_via_recursion](https://toccata.gitlabpages.inria.fr/toccata/gallery/schorr_waite_via_recursion.en.html). The same with a recursion, for nodes with any number of children.

## How it is proved

A node holds a dynamic array of pointers. The proof checks each index and allows that two nodes share an array. The descent visits exactly the number of children that was recorded, and puts the parent back. The contract promises a marked root. The example has a graph with a shared child and one with a circle, and `checks/check_heap.py` runs the code on all 614,125 ordered graphs with three nodes: there every node that can be reached is marked and every link is as before.
