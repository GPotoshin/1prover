# What was in the way

Notes from porting [verifythis_2015_parallel_gcd](https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2015_parallel_gcd.en.html). 3 not proved, none wrong.

- **Nothing here is concurrency**: the `Interleaving` module of the original models a thread with a program counter and a fair scheduler (`schedule`, `progress_thread`, `prog_index`), which odin-prover has no vocabulary for. Only module `ParallelGCD` is ported, and the `if any bool` choice between the two threads becomes taking both steps in one round, which is a refinement of any interleaving.
- **`gcd` is not in odin-prover's vocabulary** and `test/toccata/gcd` states it differently (`is_gcd` with a Bezout witness). Here it is Euclid's recursion, and odin-prover does not unfold it: ```NOT PROVED in gcd_sub: maybe what it says isn't always true / gcd_sub :: lemma(a, b: Nat) { requires a >= b ensures gcd(a, b) == gcd(a - b, b) } / 20000 runs of the code don't break it```, the same for `gcd_sym`, and ```parallel_gcd: maybe 'invariant gcd(a, b) == gcd(a0, b0)' isn't kept by an iteration```. A `gcd` that unfolds one step would settle all three.
- A first `gcd_sub` over `Zahl` was caught wrong, correctly: ```WRONG in gcd_sub: what it says isn't always true / with a = -3, b = -6```. The original's `for all a b: int` is about positives only, and `Nat` says so.
