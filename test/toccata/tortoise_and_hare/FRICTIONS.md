# tortoise_and_hare

[tortoise_and_hare](https://toccata.gitlabpages.inria.fr/toccata/gallery/tortoise_and_hare.en.html). Floyd's cycle detection.

## Still open

- `first_meeting_index` is not proved: maybe 'invariant n <= len(next) + 1' isn't kept by an iteration
- `tortoise_and_hare` is not proved: maybe 'invariant i <= len(next)' isn't kept by an iteration

## What was in the way

- The tortoise and the hare meet within `len(next)` steps because of the pigeonhole principle, and nothing here says that. So the number of steps has no limit in the proof.
- `is_onto(next)` is known at the beginning, but the second loop needs it for every index that it reads.
