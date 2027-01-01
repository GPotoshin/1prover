package euler_sieve

// All primes up to 'last' in linear time: every number that isn't prime is crossed out only once, for its smallest factor.
// The place i is about the odd number 2 * i + 1. a[i] is the place of the next number that is left, or len(a), and negative if 2 * i + 1
// itself is crossed out.

/* @Verif
divides :: pred(d, m: Zahl) -> bool { exists k: Zahl :: k >= 2 && m == d * k }
has_factor :: pred(m, n: Zahl) -> bool { exists d in 2..<n :: divides(d, m) }
is_multiple :: pred(i: int, n: Zahl) -> bool { has_factor(2 * Zahl(i) + 1, n) }

is_list :: pred(a: []int) -> bool {
	forall i in 1..<len(a) :: i < abs(a[i]) && abs(a[i]) <= len(a) && forall j in i+1..<abs(a[i]) :: a[j] < 0
}
is_crossed_out_below :: pred(a: []int, n: int) -> bool { forall i in 1..<len(a) :: (a[i] < 0) == is_multiple(i, n) }

// Where the product of the numbers at h and j is
product :: func(h, j: int) -> Zahl { (2 * Zahl(h) + 1) * j + h }

// The next one of what is left is left too, as far as anybody looks.
goes_on :: pred(a: []int, h, i: int) -> bool { a[i] > 0 && product(h, a[i]) < len(a) ==> a[a[i]] > 0 }

grows :: lemma(h, i, j: int) { requires 0 <= i && i < j && 1 <= h ensures product(h, i) < product(h, j) && j < product(h, j) }
grows_too :: lemma(h, g, j: int) { requires 0 <= j && 0 <= h && h < g ensures product(h, j) < product(g, j) }
is_inside :: lemma(h, j, count: int) {
	requires 1 <= h && 1 <= j && h <= count && count < MOST
	ensures (j <= (count - 1 - h) / (2 * h + 1)) == (product(h, j) < count)
}

its_factor :: lemma(h, j: int) {
	requires 1 <= h && 1 <= j && h < MOST
	ensures has_factor(2 * product(h, j) + 1, 2 * h + 2)
	assert 2 * product(h, j) + 1 == (2 * Zahl(h) + 1) * (2 * Zahl(j) + 1)
}

// An odd number has only odd factors.
is_product :: lemma(h, i: int, k: Zahl) {
	requires 2 * Zahl(i) + 1 == (2 * Zahl(h) + 1) * k && k >= 0
	ensures k == 2 * (k / 2) + 1 && i == (2 * Zahl(h) + 1) * (k / 2) + h
}
factor_of_factor :: lemma(d, k, m: Zahl) { requires divides(d, k) && divides(k, m) && d >= 1 ensures divides(d, m) }

other_factor :: lemma(h, i: int, k: Zahl) {
	requires 1 <= h && 1 <= i && h < MOST && i < MOST && k >= 2 && 2 * Zahl(i) + 1 == (2 * Zahl(h) + 1) * k && !is_multiple(i, 2 * h + 1)
	ensures h <= k / 2 && k / 2 < i && k == 2 * (k / 2) + 1 && i == (2 * Zahl(h) + 1) * (k / 2) + h && !has_factor(k, 2 * h + 1)
	assert divides(k, 2 * Zahl(i) + 1)
}
*/

MOST :: 1 << 60

// @Verif requires 0 <= i && i < len(a) && a[i] != min(int)
// @Verif ensures forall j in 0..<len(a) :: a[j] == (-abs(old(a)[i]) if j == i else old(a)[j])
cross :: proc(a: []int, i: int) { a[i] = -abs(a[i]) }

/* @Verif
// Up to the place 'end' the product of every number that was left at the start and of 2 * h + 1 is crossed out.
has_products :: pred(start, a: []int, h, end: int) -> bool { forall j in h..<end :: start[j] > 0 && product(h, j) < len(a) ==> a[product(h, j)] < 0 }

one_more :: lemma(start, before, a: []int, h, next, i: int) {
	requires 1 <= h && h <= next && i == product(h, next) && i < len(a) && len(before) == len(a) && len(start) == len(a) && before[i] != 0
	requires has_products(start, before, h, next) && forall j in 0..<len(a) :: a[j] == (-abs(before[i]) if j == i else before[j])
	ensures has_products(start, a, h, next + 1)
}

// Nothing changes for numbers that were crossed out at the start, or if nothing is there again.
up_to :: lemma(start, a: []int, h, from, to: int) { requires has_products(start, a, h, from) && forall j in from..<to :: start[j] <= 0 ensures has_products(start, a, h, to) }
stays :: lemma(start, before, a: []int, h, end: int) { requires has_products(start, before, h, end) && 0 <= h && len(before) == len(a) && forall j in 0..<len(a) :: before[j] < 0 ==> a[j] < 0 ensures has_products(start, a, h, end) }

one_product :: lemma(start, a: []int, h, end, i: int, k: Zahl) {
	requires 1 <= h && len(a) < MOST && len(start) == len(a) && 1 <= i && i < len(a) && k >= 2 && 2 * Zahl(i) + 1 == (2 * Zahl(h) + 1) * k
	requires is_crossed_out_below(start, 2 * h + 1) && has_products(start, a, h, end) && product(h, end) >= len(a) && !is_multiple(i, 2 * h + 1)
	requires h <= end && forall j in 1..<len(a) :: start[j] != 0
	ensures a[i] < 0
	use other_factor(h, i, k)
	assert start[int(k / 2)] > 0
}

last_factor :: lemma(m, n: Zahl) { requires has_factor(m, n + 1) ensures has_factor(m, n) || divides(n, m) }

all_products :: lemma(start, a: []int, h, end, i: int) {
	requires 1 <= h && h < len(a) && len(a) < MOST && len(start) == len(a) && 1 <= i && i < len(a) && h <= end
	requires is_crossed_out_below(start, 2 * h + 1) && has_products(start, a, h, end) && product(h, end) >= len(a) && forall j in 1..<len(a) :: start[j] != 0
	requires (start[i] < 0 ==> a[i] < 0) && is_multiple(i, 2 * h + 2)
	ensures a[i] < 0
	use forall k: Zahl :: one_product(start, a, h, end, i, k)
}
*/

/* @Verif
requires is_list(a) && is_crossed_out_below(a, 2 * h + 1) && 1 <= h && product(h, h) < len(a) && len(a) < MOST && a[h] > 0
requires forall i in 1..<len(a) :: goes_on(a, h, i)
ensures is_list(a) && is_crossed_out_below(a, 2 * h + 2)
ensures forall i in 1..<len(a) :: goes_on(a, h, i)
*/
cross_out :: proc(a: []int, h: int) {
	// @Verif label start
	n := 2 * h + 1
	p := h
	// @Verif assert n * h + h == product(h, h)
	cross(a, n * h + h)
	// @Verif invariant is_list(a) && h <= p && p < len(a) && has_products(at(a, start), a, h, a[p])
	// @Verif invariant forall i in 1..<len(a) :: a[i] < 0 ==> is_multiple(i, 2 * h + 2)
	// @Verif invariant forall i in 1..<len(a) :: (at(a, start)[i] < 0 ==> a[i] < 0) && (i > p ==> abs(a[i]) == abs(at(a, start)[i]))
	// @Verif invariant forall i in 1..<p :: goes_on(a, h, i)
	for a[p] <= (len(a) - 1 - h) / n {
		next := a[p]
		// @Verif use is_inside(h, next, len(a))
		// @Verif use its_factor(h, next)
		// @Verif use forall j in 0..<next :: grows(h, j, next)
		// @Verif label before
		cross(a, n * next + h)
		// @Verif use one_more(at(a, start), at(a, before), a, h, next, n * next + h)
		// @Verif label crossed
		if a[next] < 0 do a[p] = -a[next]
		else do p = next
	}
	// @Verif use is_inside(h, a[p], len(a))
	// @Verif use forall i in 1..<len(a) :: all_products(at(a, start), a, h, a[p], i)
	// @Verif use forall j: int :: grows(h, a[p], j)
}

/* @Verif
is_prime :: pred(m: Zahl) -> bool { m >= 2 && !has_factor(m, m) }
is_odd_prime :: pred(i: int) -> bool { is_prime(2 * Zahl(i) + 1) }

// A number that isn't prime has a factor up to its square root.
is_left :: lemma(h, i: int) {
	requires 1 <= h && 1 <= i && i < product(h, h)
	ensures is_multiple(i, 2 * Zahl(h) + 1) == !is_odd_prime(i)
}

// What is crossed out between h and g has a factor that was known before.
odd_factor :: lemma(i: int, d, k: Zahl) {
	requires 2 * Zahl(i) + 1 == d * k && d >= 0
	ensures d == 2 * (d / 2) + 1
	assert d == 2 * (d / 2) ==> d * k == 2 * (d / 2 * k)
}
known_factor :: lemma(a: []int, h, g, i: int, d: Zahl) {
	requires 1 <= h && h < g && g <= len(a) && len(a) < MOST && is_crossed_out_below(a, 2 * h + 2) && forall j in h+1..<g :: a[j] < 0
	requires 1 <= i && i < len(a) && 2 * h + 2 <= d && d < 2 * g + 1 && divides(d, 2 * Zahl(i) + 1)
	ensures is_multiple(i, 2 * h + 2)
	use forall k: Zahl :: odd_factor(i, d, k)
	assert a[int(d / 2)] < 0
	use forall e: Zahl :: factor_of_factor(e, d, 2 * Zahl(i) + 1)
}
next_one :: lemma(a: []int, h, g: int) {
	requires 1 <= h && h < g && g <= len(a) && len(a) < MOST && is_crossed_out_below(a, 2 * h + 2) && forall j in h+1..<g :: a[j] < 0
	ensures is_crossed_out_below(a, 2 * g + 1)
	use forall i: int, d: Zahl :: known_factor(a, h, g, i, d)
}
only_primes :: lemma(a: []int, h: int) {
	requires 1 <= h && h <= len(a) && len(a) < MOST && is_crossed_out_below(a, 2 * h + 1) && product(h, h) >= len(a)
	ensures forall i in 1..<len(a) :: (a[i] < 0) == !is_odd_prime(i)
}

even :: lemma(m: Zahl) { requires m > 2 && m % 2 == 0 ensures !is_prime(m) }

// The numbers between two places that are left aren't prime.
between :: lemma(p, next: int, m: Zahl) {
	requires 1 <= p && 2 * Zahl(p) + 1 < m && m <= 2 * Zahl(next) && next < MOST && forall i in p+1..<next :: !is_odd_prime(i)
	ensures !is_prime(m)
	use even(m)
	assert m % 2 == 1 ==> p < m / 2 && m / 2 < next
	assert m % 2 == 1 ==> m == 2 * (m / 2) + 1 && !is_odd_prime(int(m / 2))
}
*/

/* @Verif
are_primes :: pred(list: []int, most: int) -> bool {
	(forall i in 0..<len(list) :: is_prime(list[i]) && list[i] <= most && forall j in 0..<i :: list[j] < list[i]) &&
	forall m in 2..=most :: is_prime(m) ==> exists i in 0..<len(list) :: list[i] == m
}
one_more_prime :: lemma(before, after: []int, p, next: int) {
	requires 1 <= p && p < next && next < MOST && are_primes(before, 2 * p) && is_prime(2 * p + 1) && forall i in p+1..<next :: !is_odd_prime(i)
	requires len(after) == len(before) + 1 && after[len(before)] == 2 * p + 1 && forall i in 0..<len(before) :: after[i] == before[i]
	ensures are_primes(after, 2 * next)
	use forall m: int :: between(p, next, m)
}
*/

/* @Verif
requires is_list(a) && 2 <= len(a) && len(a) < MOST && a[1] > 0 && forall i in 1..<len(a) :: (a[i] < 0) == !is_odd_prime(i)
ensures 0 <= count && count <= len(a) && are_primes(a[:count], 2 * len(a))
*/
collect :: proc(a: []int) -> (count: int) {
	// @Verif label start
	a[0] = 2
	count = 1
	p := 1
	// @Verif invariant 1 <= count && count <= p && p <= len(a) && are_primes(a[:count], 2 * p)
	// @Verif invariant p < len(a) ==> 0 < at(a, start)[p] && p < a[p] && a[p] <= len(a) && forall i in p+1..<a[p] :: at(a, start)[i] < 0
	// @Verif invariant forall i in p+1..<len(a) :: a[i] == at(a, start)[i]
	// @Verif decreases len(a) - p, len(a) - (a[p] if p < len(a) else 0)
	for p < len(a) {
		next := a[p]
		if next < len(a) && a[next] < 0 do a[p] = -a[next]
		else {
			// @Verif label before
			a[count] = 2 * p + 1
			count += 1
			// @Verif use one_more_prime(at(a, before)[:count-1], a[:count], p, next)
			p = next
		}
	}
	return
}

/* @Verif
requires 3 <= last && last < MOST
ensures are_primes(primes, last)
*/
euler_sieve :: proc(last: int) -> (primes: []int) {
	a := make([]int, (last + 1) / 2)
	for &next, i in a do next = i + 1
	h := 1
	// @Verif invariant h <= len(a) && is_list(a) && is_crossed_out_below(a, 2 * h + 1) && (product(h, h) < len(a) ==> a[h] > 0)
	// @Verif invariant forall i in 1..<len(a) :: goes_on(a, h, i)
	// @Verif decreases len(a) - h
	// @Verif invariant (h <= (len(a) - 1 - h) / (2 * h + 1)) == (product(h, h) < len(a))
	for h <= (len(a) - 1 - h) / (2 * h + 1) {
		cross_out(a, h)
		// @Verif use next_one(a, h, a[h])
		// @Verif use forall j: int :: grows_too(h, a[h], j)
		h = a[h]
	}
	// @Verif use even(last + 1)
	count := collect(a)
	return a[:count]
}
