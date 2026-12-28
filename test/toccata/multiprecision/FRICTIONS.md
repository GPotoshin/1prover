# What was in the way

Notes from porting a part of [Why3's multiprecision library](https://toccata.gitlabpages.inria.fr/toccata/gallery/multiprecision.en.html): numbers as slices of `u64`,
where `value(a, n)` is the exact number that the first n of them stand for.

19 procedures in 235 lines are proved with 21 `requires`, 23 `ensures`, 2 lemmas and **one invariant**. There is no assert and no `use`. In Why3 the procedures
for adding alone have 622 lines, 50 invariants and 49 asserts, and multiplying has 101 invariants and 69 asserts, but they cover more cases and prove more (see
below). The first time it takes 11 s, because most of that is searching, and 0.65 s once odin-prover knows how it was proved.

## What isn't there

This is the smaller part of the library. The files of Why3 with the same operations have about 2,500 of its 20,000 lines, and more variants than there are here. This one has: comparing, adding and subtracting (same length, different lengths, one digit,
in place), multiplying (by a digit, adding and subtracting a multiple, two whole numbers), dividing by one digit, copying, and signed numbers. It leaves out:

- shifts and the other operations on bits. `x << n` in an exact calculation isn't understood yet
- dividing by a number with several digits, Toom-Cook, square roots, powers, reading and writing text
- `mpz` with its memory: in Why3 that proves that nothing is freed twice, here a slice is simply given

`result` has to be another slice than `a` and `b` here. Why3 also allows the same one in a few places, here that's `add_to`.

## Solved in odin-prover

1. **Clauses wrapped around.** `quo * y + rem` with `u64` is calculated as in Odin, so it lost its upper half, also when it was compared with an exact number. I made this mistake
   twice, once in a contract that is trusted. Now **if one number in a calculation is exact then all of it is**. The four contracts for `core:math/bits` were
   checked against numbers of 128 bits, with 3.5 million samples.
2. **Products of whole numbers.** `Products` was only for real numbers. For whole ones it also splits into cases, solves the equations for one term after the other and
   puts them into the products.
3. **Parts of slices.** `add(result[:n], a[:n], b)` changes a part, and `value(a[m:], n - m)` is about one. That is new, see `subslices.odin`. The lemma `value_of_parts` is used without
   being mentioned.
4. **What a change does to a sum.** After `a[i] = x` the sum over a is larger by x and smaller by what was there. odin-prover finds and proves that by itself, for every pred
   that looks like a sum, see `frames.odin`.
5. **`result[i], carry = f(result[i], carry)`** and `a[i] = f(a[...])` weren't understood.
6. **Never ending instances.** `a == a[0:] == a[0:][0:]` and so on.
7. **`-only:mul` said "without power_of_sum"**, because lemmas that weren't chosen weren't proved, and tried it all again without them. Now what is needed is proved too.
8. **`-checks` crashed**, and a proof could be lost because of a mistake in `bounds.odin`. Both are old.

## A mistake that I made

The memory for how something was proved (`memory.odin`) had a serious one at first: if an invariant from the last time wasn't true anymore, its proof was thrown away but the
invariant stayed. So wrong code was "proved". `-mutate` showed it at once: 34 of 83 mistakes noticed instead of 78. It's corrected, and in the end odin-prover
now checks that every invariant that was used has a proof. With the mistake put back that check stops it.

## Still there

- The invariant of `div_limb` has to be written. It's about the part of the slice that is done already, from the end, and no guess looks like that.
- `mul` needs 13 s of work when it's proved for the first time, 0.3 s after that.
- `power_of_sum` and `value_of_parts` had to be written. odin-prover finds lemmas about lists, but not about slices with parts.
- 5 of the 83 small mistakes aren't noticed, and none of them matters: `compare` may return 2 instead of 1, and so may `is_not_zero`, and for a - b with a = b both ways are right.

<!-- what the prover says about the propositions of this folder -->

## Earlier sweep on 28 December 2026

Run with `./odin-prover test/toccata/multiprecision -all -no-cache -jobs:1 -budget:20000`

- `add_mul_limb` — **not proved** — maybe the return breaks 'ensures value(result, len(a)) + carry * power(len(a)) == value(old(result), len(a)) + value(a, len(a)) * x'
- `div_limb` — **not proved** — maybe 'invariant (value(result, len(a)) - value(result, i + 1)) * x + rest * power(i + 1) + value(a, i + 1) == value(a, len(a))' isn't kept by an iteration
- `mul` — **not proved** — maybe the return breaks 'ensures value(result, len(result)) == value(a, len(a)) * value(b, len(b))'
- `mul_limb` — **not proved** — maybe the return breaks 'ensures value(result, len(a)) + carry * power(len(a)) == value(a, len(a)) * x'
- `mul_signed` — **not proved** — maybe the return breaks 'ensures with_sign(value(result, len(result)), is_negative) == with_sign(value(a, len(a)), a_negative) * with_sign(value(b, len(b)), b_negative)'
- `sub_mul_limb` — **not proved** — maybe the return breaks 'ensures value(result, len(a)) - borrow * power(len(a)) == value(old(result), len(a)) - value(a, len(a)) * x'
