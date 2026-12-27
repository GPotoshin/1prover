# What was in the way

Notes from porting the AVL trees of Why3: https://toccata.gitlabpages.inria.fr/toccata/gallery/avl.en.html

The code has no assert, no `use`, no `decreases` and no invariant. There are 4 lemmas without proofs. All 31 versions that were broken on
purpose are refused.

## Solved in odin-prover

1. **Generic types.** `Node($T)`, `^Node(T)`, `List(T){x, rest}` and `less: proc(a, b: T) -> bool` work in preds, lemmas and structs in
   clauses, written as in Odin. A recursive pred with a procedure as parameter gets a version for each procedure.
2. **57 s without a proof, now 0.9 s.** `balance` looks two levels into the tree, but a pred was only opened once. Now it is opened for
   every node that the code looks at. There are only so many of them, so it always ends ("natural proofs").
3. **Constants calculate.** `MOST :: 1 << 60`
4. **`decreases` for two trees.** `join` and `concat` go down in one of two trees, and that is guessed too.

## What was different from Why3

- Heights and counts are `int` here and not unbounded, so there has to be a limit: `count_of(l) + count_of(r) < MOST`. That the height is
  less than that needs the lemma `height_is_less`. Without it 9 of the procedures aren't proved.
- Why3 has a module with the order as its parameter. Here the order is a property of the sequence and `less` is only a parameter of the
  procedures that need it, because `balance` and `join` know nothing about an order.
- The first `ensures` of `insert` said too little for its callers.

## Still there

- If a clause is too weak and the type is unknown (`$T`), then it's seldom that an example is found, only "no proof was found".
- Lemmas that nobody has written are only looked for with types without arguments, not for `Node(T)`.
- A struct can't have a constant as parameter, `$N: int`.
