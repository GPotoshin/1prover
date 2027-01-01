# euler001

[euler001](https://toccata.gitlabpages.inria.fr/toccata/gallery/euler001.en.html). The sum of the multiples of 3 and 5 below n, with a loop and with a formula.

## What was in the way

- **The formula needs the induction of the original**, with its cases modulo 3, 5 and 15. Each step is a lemma of its own (`step3`, `step5`, `step15`, `next_total`), and `closed_sum` puts them together.
- The sum has to fit in an `int`, and that is part of the clauses.
