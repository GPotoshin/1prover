# What was in the way

Notes from porting [residual](https://toccata.gitlabpages.inria.fr/toccata/gallery/residual.en.html): regular expression matching by Brzozowski residuals. @RESULT@

- The constructors are all proved from their clauses (`empty_re`, `epsilon_re`, `char_re`, `alt`, `concat`, `star`), so `mem_r` is understood where it is built, but never unfolded: `:119: NOT PROVED in accepts_epsilon: ... 20000 runs of the code can't tell: the pred 'mem_r' has no body`. A pred whose body is a `switch` (the same shape as `value_of` in test/toccata/double_wp) is treated as having no body, so nothing about it can be proved.
- Everything else follows from that one: `:153: NOT PROVED in residual: maybe the return breaks 'ensures forall w: string :: mem_w(w, result) == mem_first(c, w, r)'`, `:168` the loop invariant of `decide_mem`, `:171` its postcondition.
- It would need the `switch` case of a pred to be given to Z3 as a definition — the equations are already written out one by one in the constructors' clauses.
- Also: a `forall` variable of slice type can't be passed to a pred (`forall w: []i32 :: mem_r(w, ...)` gives `parameter 1 of 'mem_r' has to be 'w: []i32', but 'w' is '[]i32'`), which is why the word is a `string` here.
