package maximum_subarray

/*
The maximum subarray problem, Why3 gallery entry `maximum_subarray`
(https://toccata.gitlabpages.inria.fr/toccata/gallery/maximum_subarray.en.html). The Why3 file has six
modules that solve it six ways, and all six are here:

	algo1  cubic      - every l, every h, and the sum recomputed from scratch
	algo2  quadratic  - the sum carried along as h grows
	algo3  divide and conquer
	algo4  linear     - Kadane, with the start of the best-ending-here range kept in `l`
	algo5  linear     - the same, written as Why3's Algo5 with `cl` as the start of curmax
	max_prod         - the same shape for a product instead of a sum, module MaxProd

Why3 passes the answer's bounds as `ghost ref lo hi`; Odin has no ghost, so they are ordinary results
of the procedure, which is also what makes the postcondition readable.
*/

/* @Verif
sum_of :: pred(a: []int, lo, hi: Zahl) -> Zahl {
	decreases hi - lo
	0 if hi <= lo else sum_of(a, lo, hi - 1) + a[hi - 1]
}

sum_left :: lemma(a: []int, i, j: Zahl) {
	requires 0 <= i && i < j && j <= len(a)
	decreases j - i
	ensures sum_of(a, i, j) == a[i] + sum_of(a, i + 1, j)
}

// Extend every range crossing stop by the same next element.
advance :: lemma(a: []int, start, stop, i, best, next, record, after: Zahl) {
	requires 0 <= start && start <= stop && stop <= i && i < len(a)
	requires forall l in start..=stop :: sum_of(a, l, i) <= best
	requires forall l in start..=stop, h in stop..=i :: sum_of(a, l, h) <= record
	requires best + a[i] <= next && next <= after && record <= after && after >= 0
	ensures forall l in start..=stop :: sum_of(a, l, i + 1) <= next
	ensures forall l in start..=stop, h in stop..=i + 1 :: sum_of(a, l, h) <= after
}

// s is at least the sum of every subarray that starts before maxlo
maxsublo :: pred(a: []int, maxlo: Zahl, s: Zahl) -> bool {
	forall l in 0..<maxlo, h in l..=len(a) :: sum_of(a, l, h) <= s
}

// s is at least the sum of every subarray
maxsub :: pred(a: []int, s: Zahl) -> bool {
	forall l in 0..=len(a), h in l..=len(a) :: sum_of(a, l, h) <= s
}

prod :: pred(a: []int, lo, hi: Zahl) -> Zahl {
	decreases hi - lo
	1 if lo == hi else prod(a, lo, hi - 1) * a[hi - 1]
}
*/

// The three loops of the Why3 Algo1, unchanged: for every l, for every h, add up a[l..h).
/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
ensures 0 <= lo && lo <= hi && hi <= len(a) && ms == sum_of(a, lo, hi)
ensures maxsub(a, ms)
*/
algo1 :: proc(a: []int) -> (ms: int, lo: int, hi: int) {
	n := len(a)
	lo, hi = 0, 0
	/* @Verif
	invariant 0 <= lo && lo <= l && lo <= hi && hi <= n && ms == sum_of(a, lo, hi)
	invariant maxsublo(a, l, ms)
	*/
	for l in 0..<n {
		/* @Verif
		invariant 0 <= lo && lo <= l && lo <= hi && hi <= n && ms == sum_of(a, lo, hi)
		invariant maxsublo(a, l, ms)
		invariant forall h2 in l..<h :: sum_of(a, l, h2) <= ms
		*/
		for h in l..=n {
			s := 0
			/* @Verif
			invariant s == sum_of(a, l, i)
			invariant 0 <= lo && lo <= l && lo <= hi && hi <= n && ms == sum_of(a, lo, hi)
			*/
			for i in l..<h {
				s += a[i]
			}
			if s > ms {
				ms = s
				lo = l
				hi = h
			}
		}
	}
	return
}

// Why3's Algo2: the innermost loop is gone, the sum of a[l..h) is a running one.
/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
ensures 0 <= lo && lo <= hi && hi <= len(a) && ms == sum_of(a, lo, hi)
ensures maxsub(a, ms)
*/
algo2 :: proc(a: []int) -> (ms: int, lo: int, hi: int) {
	n := len(a)
	lo, hi = 0, 0
	/* @Verif
	invariant 0 <= lo && lo <= l && lo <= hi && hi <= n && 0 <= ms && ms == sum_of(a, lo, hi)
	invariant maxsublo(a, l, ms)
	*/
	for l in 0..<n {
		s := 0
		/* @Verif
		invariant 0 <= lo && lo <= l && lo <= hi && hi <= n && 0 <= ms && ms == sum_of(a, lo, hi)
		invariant maxsublo(a, l, ms)
		invariant forall h2 in l..<h :: sum_of(a, l, h2) <= ms
		invariant s == sum_of(a, l, h - 1)
		*/
		for h in l + 1..=n {
			s += a[h - 1]
			if s > ms {
				ms = s
				lo = l
				hi = h
			}
		}
	}
	return
}

// Why3's Algo3: the best range that contains the middle, then the two halves recursively. The ghost
// bounds that Why3 passes as `ghost ref lo hi` are two more results here.
/* @Verif
requires 0 <= l && l <= h && h <= len(a)
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
decreases h - l
ensures l <= lo && lo <= hi && hi <= h && ms == sum_of(a, lo, hi)
ensures forall l2 in l..=h, h2 in l2..=h :: sum_of(a, l2, h2) <= ms
*/
algo3 :: proc(a: []int, l, h: int) -> (ms: int, lo: int, hi: int) {
	if h == l {
		return 0, l, h
	}
	mid := l + (h - l) / 2
	lo, hi = mid, mid
	ms = 0
	s := ms
	/* @Verif
	invariant l - 1 <= i && i < mid
	invariant l <= lo && lo <= mid && mid == hi && ms == sum_of(a, lo, hi)
	invariant forall l2 in i + 1..=mid :: sum_of(a, l2, mid) <= ms
	invariant s == sum_of(a, i + 1, mid)
	*/
	for i := mid - 1; i >= l; i -= 1 {
		// @Verif use sum_left(a, i, mid)
		s += a[i]
		if s > ms {
			ms = s
			lo = i
		}
	}
	s = ms
	/* @Verif
	invariant l <= lo && lo <= mid && mid <= hi && hi <= h && ms == sum_of(a, lo, hi)
	invariant forall l2 in l..=mid, h2 in mid..=i :: sum_of(a, l2, h2) <= ms
	invariant s == sum_of(a, lo, i)
	invariant forall p in l..=mid :: sum_of(a, p, i) <= s
	*/
	for i in mid..<h {
		// @Verif label Before
		s += a[i]
		if s > ms {
			ms = s
			hi = i + 1
		}
		// @Verif use advance(a, l, mid, i, at(s, Before), s, at(ms, Before), ms)
	}
	// The two halves, and the better answer wins.
	left, left_lo, left_hi := algo3(a, l, mid)
	if left > ms {
		ms = left
		lo = left_lo
		hi = left_hi
	}
	right, right_lo, right_hi := algo3(a, mid + 1, h)
	if right > ms {
		ms = right
		lo = right_lo
		hi = right_hi
	}
	return
}

/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
ensures 0 <= lo && lo <= hi && hi <= len(a) && ms == sum_of(a, lo, hi)
ensures maxsub(a, ms)
*/
algo3_top :: proc(a: []int) -> (ms: int, lo: int, hi: int) {
	return algo3(a, 0, len(a))
}

// Why3's Algo4: Kadane's single pass. Why3 keeps the start of the current range in a ghost `l`; here it
// is an ordinary local, and the invariants are the ones from the source.
/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
ensures 0 <= lo && lo <= hi && hi <= len(a) && ms == sum_of(a, lo, hi)
ensures maxsub(a, ms)
*/
algo4 :: proc(a: []int) -> (ms: int, lo: int, hi: int) {
	n := len(a)
	lo, hi = 0, 0
	l := 0
	s := 0
	/* @Verif
	invariant 0 <= lo && lo <= hi && hi <= i && 0 <= ms && ms == sum_of(a, lo, hi)
	invariant forall l2 in 0..=i, h2 in l2..=i :: sum_of(a, l2, h2) <= ms
	invariant 0 <= l && l <= i && s == sum_of(a, l, i)
	invariant forall l2 in 0..<i :: sum_of(a, l2, i) <= s
	*/
	for i in 0..<n {
		if s < 0 {
			s = a[i]
			l = i
		} else {
			s += a[i]
		}
		if s > ms {
			ms = s
			lo = l
			hi = i + 1
		}
	}
	return
}

// Why3's Algo5: curmax is the best sum ending at i, maxsum the best seen so far.
/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= sum_of(a, l, h) && sum_of(a, l, h) <= max(int)
ensures maxsub(a, maxsum)
ensures exists l in 0..=len(a), h in l..=len(a) :: sum_of(a, l, h) == maxsum
*/
algo5 :: proc(a: []int) -> (maxsum: int) {
	curmax := 0
	lo, hi, cl := 0, 0, 0
	/* @Verif
	invariant forall l in 0..=i :: sum_of(a, l, i) <= curmax
	invariant 0 <= cl && cl <= i && curmax >= 0
	invariant forall l in 0..=i, h in l..=i :: sum_of(a, l, h) <= maxsum
	invariant 0 <= lo && lo <= hi && hi <= i && sum_of(a, lo, hi) == maxsum
	*/
	for i in 0..<len(a) {
		curmax += a[i]
		if curmax < 0 {
			curmax = 0
			cl = i + 1
		}
		if curmax > maxsum {
			maxsum = curmax
			lo = cl
			hi = i + 1
		}
	}
	return
}

// Module MaxProd: the same walk for products, which needs both the most positive and the most negative
// product ending at i, because a negative times a negative is the big one.
/* @Verif
requires forall l in 0..=len(a), h in l..=len(a) :: min(int) <= prod(a, l, h) && prod(a, l, h) <= max(int)
ensures forall l in 0..=len(a), h in l..=len(a) :: prod(a, l, h) <= maxprd
ensures exists l in 0..=len(a), h in l..=len(a) :: prod(a, l, h) == maxprd
*/
max_prod :: proc(a: []int) -> (maxprd: int) {
	maxprd = 1
	curmaxp, curmaxn := 1, 0
	lo, hi, clp, cln := 0, 0, 0, 0
	/* @Verif
	invariant 0 <= clp && clp <= i && prod(a, clp, i) == curmaxp && curmaxp >= 1
	invariant forall l in 0..=i :: 0 <= prod(a, l, i) ==> prod(a, l, i) <= curmaxp
	invariant curmaxn <= 0
	invariant curmaxn < 0 ==> (0 <= cln && cln <= i && prod(a, cln, i) == curmaxn)
	invariant curmaxn < 0 ==> forall l in 0..=i :: prod(a, l, i) < 0 ==> curmaxn <= prod(a, l, i)
	invariant curmaxn == 0 ==> forall l in 0..=i :: prod(a, l, i) >= 0
	invariant forall l in 0..=i, h in l..=i :: prod(a, l, h) <= maxprd
	invariant 0 <= lo && lo <= hi && hi <= i && prod(a, lo, hi) == maxprd && maxprd >= 1
	*/
	for i in 0..<len(a) {
		if a[i] == 0 {
			curmaxp = 1
			clp = i + 1
			curmaxn = 0
			cln = i + 1
		} else if a[i] > 0 {
			curmaxp *= a[i]
			curmaxn *= a[i]
		} else if curmaxn < 0 {
			curmaxp, curmaxn = curmaxn * a[i], curmaxp * a[i]
			clp, cln = cln, clp
		} else {
			curmaxp, curmaxn = 1, curmaxp * a[i]
			clp, cln = i + 1, clp
		}
		if curmaxp > maxprd {
			maxprd = curmaxp
			lo = clp
			hi = i + 1
		}
	}
	return
}
