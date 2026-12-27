# What was in the way

Notes from porting [sorted_list](https://toccata.gitlabpages.inria.fr/toccata/gallery/sorted_list.en.html): find a number in a sorted list, once by recursion and once with a loop. @RESULT@

- **Nothing was proved after 20 s**, because it needs an induction over the list. Now a check may assume that nothing smaller breaks it: if there is a counterexample then there is a smallest one. So no lemma has to be written.
- The loop needs an invariant about what was skipped, and odin-prover guesses it.
