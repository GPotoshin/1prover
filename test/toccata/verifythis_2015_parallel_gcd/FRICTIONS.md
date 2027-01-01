# verifythis_2015_parallel_gcd

[verifythis_2015_parallel_gcd](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2015_parallel_gcd.en.html). Two threads that subtract from each other's number.

## What was in the way

- Only the module with the algorithm is here. The one with the scheduler has program counters and fairness, and there are no words for that.
- Both threads take their step in one round. That is one of the orders that the original allows.
