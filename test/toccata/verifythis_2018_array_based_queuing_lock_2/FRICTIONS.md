# verifythis_2018_array_based_queuing_lock_2

[verifythis_2018_array_based_queuing_lock_2](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2018_array_based_queuing_lock_2.en.html). A lock with tickets in a ring.

## What was in the way

- **The lemma about the order of tickets is false when they wrap** at `k * n`, and 1prover showed it. The original has a ghost number without a limit for that. Here `Tick` has it as the field `v`.
- `t[i - n if i >= n else i]` stopped for some numbers, so the ring has `0 <= r.first && r.first < n` in its requires.
