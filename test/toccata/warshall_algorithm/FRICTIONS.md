# Warshall’s transitive closure

The first outer-loop obligation for `transitive_closure` relates the copy
of the adjacency matrix to `path(m, n, x, y, 0)`. The inner loops then
mix rows and columns at two consecutive values of `k`. The search reached
its budget with the initial quantified equality and index bounds unresolved.
