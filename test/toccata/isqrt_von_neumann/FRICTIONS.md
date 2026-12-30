# What was in the way

## Verification on 30 December 2026

4 of 4 declarations proved.

The public function still accepts every `u32`. The scaled trial and remainder use wider integer arithmetic. The shift lemma tracks the square of the trial bit, and the trial lemma proves the lower and upper bounds after either branch.

## Earlier notes from the port

Notes from porting [isqrt_von_neumann](https://toccata.gitlabpages.inria.fr/toccata/gallery/isqrt_von_neumann.en.html): the bit-by-bit root, VonNeumann32 with 0x40000000 and 0x8000. The code, the ghosts m/bits_g/res_g and nine of the ten invariants are here.

- 1prover says `NOT PROVED in isqrt32: maybe 'invariant Zahl(x) - Zahl(num) == sqr(Zahl(res_g))' isn't kept by an iteration`, `20000 runs of the code don't break it`, and `8 more checks of isqrt32 aren't proved`, after 1613 s of work.
- What it needs: Why3 states the invariants in the ring of bit vectors (`mul`, `add`, `lsl_bv` mod 2^32) and proves them there; here they are over `Zahl`, and each step has to show that `res | bits` is `res + bits` and that doubling `res` and halving `bits` keep `res = res_g * 2^m`. 1prover has no lemma for those shifts.
- Why3's `is_pow2 res_g m` (a multiple of 2^m) is written in the file but taken out of the clause list: with the existential in, the run did not finish in a quarter of an hour.
- `assert` lines of the original (`b = add !res !bits`, `!res = mul ...`) are left out: they are hints for the BV solver, and here they would each be an unproved obligation.
