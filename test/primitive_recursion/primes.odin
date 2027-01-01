package primitive_recursion

// Questions 3.3, 4.2 and 7: primes

/* @Verif
divides :: pred(d, n: Nat) -> bool { exists q: Nat :: q * d == n }
is_prime :: pred(n: Nat) -> bool { n >= 2 && forall d: Nat :: divides(d, n) ==> d == 1 || d == n }

// 3.3: d divides n if q * d == n for a q <= n, and only numbers up to n can divide n.
MULTIPLE :: is_equal(3, Comp{3, TIMES, {Proj{0, 3}, Proj{1, 3}}}, Proj{2, 3}) // q * d == n
DIVIDES :: Comp{2, ANY(2, MULTIPLE), {Proj{1, 2}, Proj{0, 2}, Proj{1, 2}}}
multiple_is_right :: lemma(q, d, n: Nat) {
	ensures value(MULTIPLE, {q, d, n}) == truth(q * d == n)
	use equal_is_right(3, Comp{3, TIMES, {Proj{0, 3}, Proj{1, 3}}}, Proj{2, 3}, {q, d, n})
	use times_is_right(q, d)
}
quotient_is_small :: lemma(q, d, n: Nat) { requires q * d == n && n > 0 ensures q <= n && d <= n }
divides_is_right :: lemma(d, n: Nat) {
	ensures value(DIVIDES, {d, n}) == truth(divides(d, n))
	use forall q: Nat :: multiple_is_right(q, d, n)
	use forall q: Nat :: quotient_is_small(q, d, n)
	use any_is_right(2, MULTIPLE, n, {d, n})
	use somewhere_means(MULTIPLE, n, {d, n})
}

TWO :: func(k: Nat) -> Prim { Comp{k, Succ{}, {Comp{k, ONE, {}}}} }
IS_ONE :: is_equal(2, Proj{0, 2}, Comp{2, ONE, {}})
IS_LAST :: is_equal(2, Proj{0, 2}, Proj{1, 2})
NO_FACTOR :: either(2, negation(2, DIVIDES), either(2, IS_ONE, IS_LAST)) // of d and n
PRIME :: both(1, is_at_most(1, TWO(1), Proj{0, 1}), Comp{1, ALL(1, NO_FACTOR), {Proj{0, 1}, Proj{0, 1}}})
or_of :: lemma(k: Nat, r, s: Prim, x: []Nat, a, b: bool) { requires value(r, x) == truth(a) && value(s, x) == truth(b) ensures value(either(k, r, s), x) == truth(a || b) use or_is_right(k, r, s, x) }
and_of :: lemma(k: Nat, r, s: Prim, x: []Nat, a, b: bool) { requires value(r, x) == truth(a) && value(s, x) == truth(b) ensures value(both(k, r, s), x) == truth(a && b) use and_is_right(k, r, s, x) }
not_of :: lemma(k: Nat, r: Prim, x: []Nat, a: bool) { requires value(r, x) == truth(a) ensures value(negation(k, r), x) == truth(!a) use not_is_right(k, r, x) }
one_is_right :: lemma(d, n: Nat) { ensures value(IS_ONE, {d, n}) == truth(d == 1) use equal_is_right(2, Proj{0, 2}, Comp{2, ONE, {}}, {d, n}) }
last_is_right :: lemma(d, n: Nat) { ensures value(IS_LAST, {d, n}) == truth(d == n) use equal_is_right(2, Proj{0, 2}, Proj{1, 2}, {d, n}) }
no_factor_is_right :: lemma(d, n: Nat) {
	ensures value(NO_FACTOR, {d, n}) == truth(divides(d, n) ==> d == 1 || d == n)
	use divides_is_right(d, n)
	use one_is_right(d, n)
	use last_is_right(d, n)
	use not_of(2, DIVIDES, {d, n}, divides(d, n))
	use or_of(2, IS_ONE, IS_LAST, {d, n}, d == 1, d == n)
	use or_of(2, negation(2, DIVIDES), either(2, IS_ONE, IS_LAST), {d, n}, !divides(d, n), d == 1 || d == n)
}
factor_is_small :: lemma(d, n: Nat) { requires divides(d, n) && n > 0 ensures d <= n }
prime_means :: lemma(n: Nat) {
	requires n >= 2
	ensures is_prime(n) == is_everywhere(NO_FACTOR, n, {n})
	use forall d: Nat :: no_factor_is_right(d, n)
	use everywhere_means(NO_FACTOR, n, {n})
	use forall d: Nat :: factor_is_small(d, n)
}
at_least_two :: lemma(n: Nat) { ensures value(is_at_most(1, TWO(1), Proj{0, 1}), {n}) == truth(n >= 2) use at_most_is_right(1, TWO(1), Proj{0, 1}, {n}) }
nowhere_a_factor :: lemma(n: Nat) {
	ensures value(Comp{1, ALL(1, NO_FACTOR), {Proj{0, 1}, Proj{0, 1}}}, {n}) == truth(is_everywhere(NO_FACTOR, n, {n}))
	use twice_the_same(ALL(1, NO_FACTOR), n)
	use forall d: Nat :: no_factor_is_right(d, n)
	use all_is_right(1, NO_FACTOR, n, {n})
}
prime_is_right :: lemma(n: Nat) {
	ensures value(PRIME, {n}) == truth(is_prime(n))
	use prime_means(n)
	use at_least_two(n)
	use nowhere_a_factor(n)
	use and_of(1, is_at_most(1, TWO(1), Proj{0, 1}), Comp{1, ALL(1, NO_FACTOR), {Proj{0, 1}, Proj{0, 1}}}, {n}, n >= 2, is_everywhere(NO_FACTOR, n, {n}))
}
*/

/* @Verif
// 4.2: the prime after p is at most p! + 1, because what divides p! + 1 doesn't divide p!, so it is larger than p.
factorial :: func(n: Nat) -> Nat { 1 if n == 0 else n * factorial(n - 1) }
FACTORIAL :: Rec{g = ONE, h = Comp{2, TIMES, {Comp{2, Succ{}, {Proj{1, 2}}}, Proj{0, 2}}}}
factorial_is_right :: lemma(n: Nat) { ensures value(FACTORIAL, {n}) == factorial(n) decreases n proof { if n > 0 { use factorial_is_right(n - 1) use times_is_right(n, factorial(n - 1)) } } }
factorial_is_positive :: lemma(n: Nat) { ensures factorial(n) >= 1 }
multiple_divides :: lemma(q, d: Nat) { ensures divides(d, q * d) }
quotient_of_product :: lemma(q, d, a, b: Nat) { requires q * d == a ensures divides(d, a * b) assert (q * b) * d == a * b }
divides_product :: lemma(d, a, b: Nat) { requires divides(d, a) ensures divides(d, a * b) use forall q: Nat :: quotient_of_product(q, d, a, b) }
divides_factorial :: lemma(d, n: Nat) {
	requires 1 <= d && d <= n
	ensures divides(d, factorial(n))
	decreases n
	proof {
		assert factorial(n) == factorial(n - 1) * n
		if d == n { use multiple_divides(factorial(n - 1), n) }
		if d < n { use divides_factorial(d, n - 1) use divides_product(d, factorial(n - 1), n) }
	}
}
*/

/* @Verif
divides_difference :: lemma(d, a: Nat) { requires divides(d, a) && divides(d, a + 1) ensures d == 1 }
// The smallest factor of n from d on. It is a prime, because a factor of it would be a smaller one of n.
factor_from :: func(d, n: Nat) -> Nat { decreases n - d n if d >= n else d if divides(d, n) else factor_from(d + 1, n) }
factor_is_first :: lemma(d, n: Nat) {
	requires 2 <= d && d <= n
	ensures d <= factor_from(d, n) && factor_from(d, n) <= n && divides(factor_from(d, n), n)
	ensures forall e: Nat :: d <= e && e < factor_from(d, n) ==> !divides(e, n)
	decreases n - d
	proof {
		use multiple_divides(1, n)
		if d < n { use factor_is_first(d + 1, n) }
	}
}
quotients :: lemma(p, q, a, b, c: Nat) { requires p * a == b && q * b == c ensures divides(a, c) assert (q * p) * a == c }
divides_further :: lemma(a, b, c: Nat) { requires divides(a, b) && divides(b, c) ensures divides(a, c) use forall p: Nat, q: Nat :: quotients(p, q, a, b, c) }
first_factor_is_prime :: lemma(n: Nat) {
	requires n >= 2
	ensures is_prime(factor_from(2, n))
	use factor_is_first(2, n)
	use forall e: Nat :: divides_further(e, factor_from(2, n), n)
	use forall e: Nat :: factor_is_small(e, factor_from(2, n))
}
there_is_a_next_prime :: lemma(p: Nat) {
	ensures exists q: Nat :: p < q && q <= factorial(p) + 1 && is_prime(q)
	proof {
		q := factor_from(2, factorial(p) + 1)
		use factorial_is_positive(p)
		use factor_is_first(2, factorial(p) + 1)
		use first_factor_is_prime(factorial(p) + 1)
		if q <= p {
			use divides_factorial(q, p)
			use divides_difference(q, factorial(p))
		}
		assert p < q && q <= factorial(p) + 1 && is_prime(q)
	}
}
*/

/* @Verif
// The next prime is the least q <= p! + 1 that is a prime and larger than p.
IS_NEXT :: both(2, Comp{2, PRIME, {Proj{0, 2}}}, is_less(2, Proj{1, 2}, Proj{0, 2})) // of q and p
FIRST_UP_TO_FACTORIAL :: func(r: Prim) -> Prim { Comp{1, MIN(1, r), {Comp{1, Succ{}, {FACTORIAL}}, Proj{0, 1}}} }
NEXT :: FIRST_UP_TO_FACTORIAL(IS_NEXT)
is_next :: pred(q, p: Nat) -> bool { p < q && is_prime(q) && forall r: Nat :: p < r && r < q ==> !is_prime(r) }
of_first :: lemma(f: Prim, x, y: Nat) { ensures value(Comp{2, f, {Proj{0, 2}}}, {x, y}) == value(f, {x}) }
of_two :: lemma(f, g, h: Prim, x: Nat) { ensures value(Comp{1, f, {g, h}}, {x}) == value(f, {value(g, {x}), value(h, {x})}) }
is_next_is_right :: lemma(q, p: Nat) {
	ensures value(IS_NEXT, {q, p}) == truth(is_prime(q) && p < q)
	use prime_is_right(q)
	use of_first(PRIME, q, p)
	use less_is_right(2, Proj{1, 2}, Proj{0, 2}, {q, p})
	use and_of(2, Comp{2, PRIME, {Proj{0, 2}}}, is_less(2, Proj{1, 2}, Proj{0, 2}), {q, p}, is_prime(q), p < q)
}
is_next_is_predicate :: lemma(x, p: Nat) { ensures is_predicate_for(IS_NEXT, x, {p}) use forall q: Nat :: is_next_is_right(q, p) }
one_more_than :: lemma(f: Prim, x: Nat) { ensures value(Comp{1, Succ{}, {f}}, {x}) == value(f, {x}) + 1 }
up_to_factorial :: lemma(f: Prim, p: Nat) {
	ensures value(Comp{1, f, {Comp{1, Succ{}, {FACTORIAL}}, Proj{0, 1}}}, {p}) == value(f, {factorial(p) + 1, p})
	use factorial_is_right(p)
	use one_more_than(FACTORIAL, p)
	use of_two(f, Comp{1, Succ{}, {FACTORIAL}}, Proj{0, 1}, p)
}
min_of_two :: lemma(r: Prim, x, p: Nat) { requires is_predicate_for(r, x, {p}) ensures value(MIN(1, r), {x, p}) == least(r, x, {p}) use min_is_right(1, r, x, {p}) }
first_is_least :: lemma(r: Prim, p: Nat) {
	requires is_predicate_for(r, factorial(p) + 1, {p})
	ensures value(FIRST_UP_TO_FACTORIAL(r), {p}) == least(r, factorial(p) + 1, {p})
	use up_to_factorial(MIN(1, r), p)
	use min_of_two(r, factorial(p) + 1, p)
}
next_is_least :: lemma(p: Nat) {
	ensures value(NEXT, {p}) == least(IS_NEXT, factorial(p) + 1, {p})
	use is_next_is_predicate(factorial(p) + 1, p)
	use first_is_least(IS_NEXT, p)
}
least_is_next :: lemma(p: Nat) {
	ensures is_next(least(IS_NEXT, factorial(p) + 1, {p}), p)
	use least_means(IS_NEXT, factorial(p) + 1, {p})
	use forall q: Nat :: is_next_is_right(q, p)
	use there_is_a_next_prime(p)
}
// f(f(...f(2)))
REPEATED :: func(f: Prim) -> Prim { Rec{g = Comp{0, Succ{}, {ONE}}, h = Comp{2, f, {Proj{0, 2}}}} }
repeated :: func(f: Prim, n: Nat) -> Nat { 2 if n == 0 else value(f, {repeated(f, n - 1)}) }
repeated_is_right :: lemma(f: Prim, n: Nat) { ensures value(REPEATED(f), {n}) == repeated(f, n) decreases n proof { if n > 0 { use repeated_is_right(f, n - 1) use of_first(f, repeated(f, n - 1), n - 1) } } }
NTH_PRIME :: REPEATED(NEXT)
nth_prime :: func(n: Nat) -> Nat { repeated(NEXT, n) }
nth_prime_is_right :: lemma(n: Nat) { ensures value(NTH_PRIME, {n}) == nth_prime(n) use repeated_is_right(NEXT, n) }
next_prime_is_right :: lemma(p: Nat) { ensures is_next(value(NEXT, {p}), p) use next_is_least(p) use least_is_next(p) }
once_more :: lemma(f: Prim, n: Nat) { ensures repeated(f, n + 1) == value(f, {repeated(f, n)}) }
next_of_nth_prime :: lemma(n: Nat) { ensures is_next(nth_prime(n + 1), nth_prime(n)) use once_more(NEXT, n) use next_prime_is_right(nth_prime(n)) }
*/

/* @Verif
// All of them are well formed, so they are primitive recursive.
multiple_arity :: lemma() { ensures has_arity(MULTIPLE, 3) use comparisons_arity(3, Comp{3, TIMES, {Proj{0, 3}, Proj{1, 3}}}, Proj{2, 3}) }
divides_arity :: lemma() { ensures has_arity(DIVIDES, 2) use multiple_arity() use any_arity(2, MULTIPLE) }
no_factor_arity :: lemma() {
	ensures has_arity(NO_FACTOR, 2)
	use divides_arity()
	use comparisons_arity(2, Proj{0, 2}, Comp{2, ONE, {}})
	use comparisons_arity(2, Proj{0, 2}, Proj{1, 2})
	use logic_arity(2, IS_ONE, IS_LAST)
	use logic_arity(2, DIVIDES, DIVIDES)
	use logic_arity(2, negation(2, DIVIDES), either(2, IS_ONE, IS_LAST))
}
prime_arity :: lemma() {
	ensures has_arity(PRIME, 1)
	use no_factor_arity()
	use product_arity(1, NO_FACTOR)
	use comparisons_arity(1, TWO(1), Proj{0, 1})
	use logic_arity(1, is_at_most(1, TWO(1), Proj{0, 1}), Comp{1, ALL(1, NO_FACTOR), {Proj{0, 1}, Proj{0, 1}}})
}
next_arity :: lemma() {
	ensures has_arity(NEXT, 1)
	use prime_arity()
	use comparisons_arity(2, Proj{1, 2}, Proj{0, 2})
	use logic_arity(2, Comp{2, PRIME, {Proj{0, 2}}}, is_less(2, Proj{1, 2}, Proj{0, 2}))
	use min_arity(1, IS_NEXT)
}
repeated_arity :: lemma(f: Prim) { requires has_arity(f, 1) ensures has_arity(REPEATED(f), 1) }
nth_prime_arity :: lemma() { ensures has_arity(NTH_PRIME, 1) use next_arity() use repeated_arity(NEXT) }
*/
