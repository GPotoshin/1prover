# What was in the way

## Recheck on 28 December 2026

All three declarations prove. The public operation initializes every position to −1. DFS checks for completed vertices before detecting a cycle, preserves all assigned predecessors and decreases the number of unvisited vertices. Native checks include a backward edge and a cycle. See [the audit](../../STATUS.md) for individual verdicts.

## Earlier observations

Notes from porting [topological_sorting](https://toccata.gitlabpages.inria.fr/toccata/gallery/topological_sorting.en.html): topological sort by depth-first search. The code and the clauses are here; the proof is not.

- `NOT PROVED in dfs`: the recursive call `dfs(edges, m, edges[i].from, place, seen)` breaks its own `requires is_inv(edges, m, next)`. The invariant `is_inv` is about the map `m` and the counter `next`; the recursive call passes `place` (a local) as `next`, and the proof cannot show `is_inv` holds for that intermediate state.
- `NOT PROVED in dfs`: the recursive call "makes nothing smaller" — the `decreases len(m) - v` clause is on the wrong parameter. The recursion is on the graph structure (following edges), not on `v`.
- `NOT PROVED in dfs`: the return breaks `ensures result.ok ==> m[v] >= 0`, with an Odin type error: `Cannot address value '(ff_behind(result).ok)' as it has not got a determined type yet`. The named return `(ok: bool, after: int)` confuses the clause parser.
- `NOT PROVED in topological_sort`: both loop invariants (`forall x in 0..<v :: m[x] >= 0` and `partial_sort(len(m), edges, m)`) are not kept by an iteration, because they depend on `dfs` being proved, which it is not.
- What it would need: a well-founded relation on the graph (e.g. the number of unvisited vertices reachable from `v`), and a restatement of the return type that odin-prover's clause parser can handle.

## Counterexample at entry to DFS

With no edges and `m = [0]`, `topological_sort` starts with `next = 0`.
The graph precondition holds. The first call of `dfs` requires every
nonnegative entry to be strictly less than `next`, so it fails at vertex
zero. Initializing unassigned entries to a negative sentinel would address
this particular call.
