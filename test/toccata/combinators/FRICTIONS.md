# What was in the way

Notes from porting [vstte12_combinators](https://toccata.gitlabpages.inria.fr/toccata/gallery/vstte12_combinators.en.html): the calculus of S and K from the VSTTE 2012 competition, with all three of its tasks. 11 proved in 2.2 s, one of them if it terminates: a term can be calculated for ever. 12 of 12 planted mistakes are noticed.

- **"Reaches in some steps" isn't a recursion.** `reaches(a, b)` is true if a step leads to a c that reaches b, and nothing gets smaller. That is a recursive set now: the least one with these rules, with an
  induction over the number of steps.
- **One step wasn't enough for `reaches`,** because nobody told Z3 to take b for the c in the middle. For such a set odin-prover also says now that `reaches(b, b)` is true.
- **`row(n)` reaches `row(n - 2)`** wasn't proved with the hypothesis for all smaller n, which Z3 didn't use for the right one. Now there is also an attempt with the hypothesis for n - 1 alone.
- **A counterexample that wasn't one:** Z3 can take more into a recursive set than the least one has. Such an example isn't shown any more.
