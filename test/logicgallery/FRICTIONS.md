# logicgallery

The [six pages of the gallery](https://release.di.ubi.pt/diadem/logicgallery/). What is proved is in the [README](README.md).

## What was in the way

- **Two false claims of mine that 1prover showed.** `assign_formula` was compared for `values[i:]`, which gives variable 0 another value. And distribution was said to give `left && right`, where it makes
  clauses out of `left || right`.
- **Every node needs its children.** The trees are pointers with a tag, so each procedure requires that the children that belong to the tag are there (`well_formed_*`). In Why3 the type says that.
- **Procedures that call each other.** `to_nnf` called itself with a new negation, and that isn't a part of the formula. With `to_nnf_negated` every call goes to a child, and then no `decreases` has to be written.
- **`Formula{kind = .Proposition, proposition = value}`** gave "if it terminates", because 1prover takes the name of a field for a call of the procedure with the same name. Without the names of the fields it is fine.
- **A buffer with 64 places** was needed for the literals of a clause at first. Now the value of the clause and the one positive variable are carried through both children.
- **The first Horn solver stopped too early.** For a chain of 64 rules it returned true although the last fact broke a rule. `check_long_chain` has this case. The one that is here has no limit, and its
  contract is about the smallest model.
- **`model_agrees` and `close_horn` have a `use`** that 1prover also finds alone. Without automatic lemmas they are needed.
