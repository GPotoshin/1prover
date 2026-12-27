# What was in the way

Notes from porting [vstte12_bfs](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte12_bfs.en.html): the shortest way in a graph with breadth-first search. The original takes the graph and its paths from a library, here it is a slice of edges. @RESULT@

- **The inner loop repeated the invariants of the outer one.** Two of six were only copies. Now what the enclosing loops know is a guess for the inner one.
- **`count_equal(a, x, l, u) <= u - l`** wasn't known, so it wasn't clear that the search ends.
- **An invariant was too weak** and the message only said that it isn't kept. What was missing (`steps[t] < 0`) had to be found by hand. That is still so.
