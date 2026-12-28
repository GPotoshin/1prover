# What was in the way

Notes from porting [bellman_ford](https://toccata.gitlabpages.inria.fr/toccata/gallery/bellman_ford.en.html): shortest paths with negative weights. 13 proved in 1.4 s. 12 of 12
planted mistakes are noticed. In the original the graph is a set of vertices and a function for the weights, and paths come from its library. Here it is a slice of edges with `int`s,
so it's also proved that nothing overflows.

- **A path isn't something that gets smaller**, so there was no way to say what one is. Now a pred that uses itself without anything getting smaller is a recursive set: only what
  can be reached by its rules is in it. A lemma with such a pred in its `requires` is proved by induction on the number of steps, with the same code as every other induction.
- **Z3 looks for `path(a, b, w - x)` only where it says exactly the same.** So a proof failed because one side said `w + y - x`. Now odin-prover gives it `path(a, b, v)` with `v == w - x` too.
- **`forall i, j in 0..<n`** was an error: every variable needed its own range.
- **A slice together with another result**, `-> (d: []int, ok: bool)`, wasn't supported.
- **`for &x in d do x = FAR`** needed an invariant. Now what a loop writes is a guess: `d[i] == FAR` for what is done.
- **Two mistakes of mine that took long to find.** `before[a] + e.weight` in a clause wraps as in Odin, which makes the clause false for big numbers. And `abs(d[v]) <= MOST` is true for
  `min(int)`, because Odin's `abs(min(int))` is `min(int)`. odin-prover didn't show an example for that. Now the runs try the limits of `int` too, and what breaks a clause there is shown.

## Search with a 5,000 ms budget on 28 December

The proof of `not_too_long` depends on the lemma `shorter`. The latter
remained open, so the caller cannot rely on its shortening argument.
