# What was in the way

## Verification on 30 December 2026

15 of 15 declarations proved.

All six algorithms retain their original range and optimality claims. The linear scans use a recurrence for the best suffix, then induction bounds every subarray. Product bounds track both extremes, so the proof also covers negative multipliers. Each update uses the original representability hypothesis.

## Earlier notes from the port

Notes from porting [maximum_subarray](https://toccata.gitlabpages.inria.fr/toccata/gallery/maximum_subarray.en.html). `algo1` and `algo2` are proved; `algo3`, `algo3_top`, `algo4`, `algo5`, `max_prod` are **not proved**.
- **Overflow first.** `WRONG in max_prod: the return breaks 'ensures forall l in 0..=len(a), h in l..=len(a) :: prod(a, l, h) <= maxprd'` with `with a = [9223372036854775807, 2], it returns 9223372036854775807` and `'curmaxp *= a[i]' on line 264 overflows there: 9223372036854775807 * 2 is -2`. Why3's integers do not wrap, so each procedure carries the bound of the file's own `BoundedIntegers` module: `requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)`.
- **`algo4: it is proved if this doesn't overflow: 's += a[i]' on line 202`** — `s` is `sum_of(a, l, i)` and the bound covers every subarray sum; joining the two is the step that does not go through, and it costs 211.68 s to find out. The same recursive-vs-iterative gap is what leaves `s == sum_of(a, l, i)` unkept in `algo5` and `prod` in `max_prod`. What it would need is a lemma unfolding `sum_of`/`prod` one step per iteration.
