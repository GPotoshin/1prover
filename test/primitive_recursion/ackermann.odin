package primitive_recursion

// Question 6: Ackermann's function grows faster than every primitive recursive one.

/* @Verif
// 6.1: this isn't primitive recursion, because both parameters change, but x - (x - y) says the same.
smaller :: func(x, y: Nat) -> Nat { 0 if x == 0 || y == 0 else smaller(x - 1, y - 1) + 1 }
SMALLER :: Comp{2, MINUS, {Proj{0, 2}, MINUS}}
smaller_arity :: lemma() { ensures has_arity(SMALLER, 2) }
smaller_is_min :: lemma(x, y: Nat) { ensures smaller(x, y) == min(x, y) }
smaller_is_right :: lemma(x, y: Nat) {
	ensures value(SMALLER, {x, y}) == smaller(x, y)
	use smaller_is_min(x, y)
	use minus_is_right(x, y)
	use minus_is_right(x, minus(x, y))
}

// A(n, m) of the sheet
ack :: func(n, m: Nat) -> Nat {
	decreases n, m
	m + 1 if n == 0 else ack(n - 1, 1) if m == 0 else ack(n - 1, ack(n, m - 1))
}

// 6.2: with a fixed n it is primitive recursive.
ACK :: func(n: Nat) -> Prim { Succ{} if n == 0 else Rec{g = Comp{0, ACK(n - 1), {ONE}}, h = Comp{2, ACK(n - 1), {Proj{0, 2}}}} }
one_arity :: lemma(k: Nat) { ensures has_arity(ONE, 0) && has_arity(Proj{0, 2}, 2) }
ack_arity :: lemma(n: Nat) {
	ensures has_arity(ACK(n), 1)
	proof {
		use one_arity(n)
		if n > 0 {
			use ack_arity(n - 1)
			assert has_arity(Comp{0, ACK(n - 1), {ONE}}, 0)
			assert has_arity(Comp{2, ACK(n - 1), {Proj{0, 2}}}, 2)
		}
	}
}
ack_is_right :: lemma(n, m: Nat) {
	decreases n, m
	ensures value(ACK(n), {m}) == ack(n, m)
	proof {
		if n > 0 && m == 0 {
			use ack_is_right(n - 1, 1)
			assert value(ONE, {}) == 1
			assert value(Comp{0, ACK(n - 1), {ONE}}, {}) == ack(n - 1, 1)
		}
		if n > 0 && m > 0 {
			use ack_is_right(n, m - 1)
			use ack_is_right(n - 1, ack(n, m - 1))
			assert value(Comp{2, ACK(n - 1), {Proj{0, 2}}}, {ack(n, m - 1), m - 1}) == ack(n - 1, ack(n, m - 1))
		}
	}
}
ack_1 :: lemma(m: Nat) { ensures ack(1, m) == m + 2 }
ack_2 :: lemma(m: Nat) { ensures ack(2, m) == 2 * m + 3 }
ack_3 :: lemma(m: Nat) { ensures ack(3, m) == 8 * power(2, m) - 3 }

// 6.3
ack_is_larger :: lemma(n, m: Nat) { decreases n, m ensures ack(n, m) > m }
ack_grows :: lemma(n, m: Nat) { ensures ack(n, m) < ack(n, m + 1) }
ack_is_monotone :: lemma(n, a, b: Nat) { requires a <= b ensures ack(n, a) <= ack(n, b) }
ack_grows_strictly :: lemma(n, a, b: Nat) { requires a < b ensures ack(n, a) < ack(n, b) use ack_grows(n, a) use ack_is_monotone(n, a + 1, b) }
ack_next :: lemma(n, m: Nat) {
	decreases m
	ensures ack(n, m + 1) <= ack(n + 1, m)
	proof {
		if m > 0 {
			use ack_next(n, m - 1)
			use ack_is_larger(n, m)
			use ack_is_monotone(n, m + 1, ack(n + 1, m - 1))
		}
	}
}
ack_grows_with_n :: lemma(n, m: Nat) { ensures ack(n, m) < ack(n + 1, m) use ack_grows(n, m) use ack_next(n, m) }
ack_is_monotone_in_n :: lemma(a, b, m: Nat) { requires a <= b ensures ack(a, m) <= ack(b, m) decreases b proof { if a < b { use ack_is_monotone_in_n(a, b - 1, m) use ack_grows_with_n(b - 1, m) } } }
ack_of_ack :: lemma(k, m, n: Nat) {
	ensures ack(k, ack(m, n)) < ack(2 + max(k, m), n)
	use ack_is_monotone_in_n(k, max(k, m), ack(m, n))
	use ack_grows_with_n(max(k, m), n)
	use ack_is_monotone_in_n(m, max(k, m), n)
	use ack_grows_strictly(max(k, m), ack(m, n), ack(max(k, m) + 1, n))
	use ack_next(max(k, m) + 1, n)
}
*/

/* @Verif
// 6.4: every primitive recursive function stays below one of them. LEVEL says which one, and total is the sum of all parameters.
total :: func(x: []Nat) -> Nat { 0 if len(x) == 0 else x[0] + total(x[1:]) }
above :: func(a, b: Nat) -> Nat { 2 + max(a, b) }
level :: func(f: Prim) -> Nat {
	switch f in f {
	case Zero: 0
	case Succ: 1
	case Proj: 0
	case Comp: above(level(f.g), levels(f.h))
	case Rec:  above(above(level(f.g), 2), above(level(f.h), 2)) + 1
	}
}
levels :: func(h: []Prim) -> Nat { 0 if len(h) == 0 else above(2, max(level(h[0]), levels(h[1:]))) }

part_of_total :: lemma(x: []Nat, i: Nat) { requires i < len(x) decreases len(x) ensures x[i] <= total(x) proof { if i > 0 { use part_of_total(x[1:], i - 1) } } }

// Two of them together are below the next but one.
ack_twice :: lemma(a, b, m: Nat) {
	ensures ack(a, m) + ack(b, m) < ack(above(2, max(a, b)), m)
	use ack_is_monotone_in_n(a, max(a, b), m)
	use ack_is_monotone_in_n(b, max(a, b), m)
	use ack_2(ack(max(a, b), m))
	use ack_of_ack(2, max(a, b), m)
}
*/

/* @Verif
is_below :: pred(f: Prim, k, n: Nat) { forall x: []Nat :: len(x) == k ==> value(f, x) < ack(n, total(x)) }
are_below :: pred(h: []Prim, k, n: Nat) { forall x: []Nat :: len(x) == k ==> total(values(h, x)) < ack(n, total(x)) }

// What h gets is the result so far, n and y. Their sum is below ack(c + 1, n + total(y)), and ack(c, ...) of that is the next one.
rec_is_below :: lemma(g, h: Prim, k, a, b, n: Nat, y: []Nat) {
	requires is_below(g, k, a) && is_below(h, k + 2, b) && len(y) == k
	ensures value(Rec{g, h}, {n, ..y}) + n + total(y) < ack(above(above(a, 2), above(b, 2)) + 1, n + total(y))
	decreases n
	proof {
		c := above(above(a, 2), above(b, 2))
		if n == 0 {
			assert value(Rec{g, h}, {0, ..y}) == value(g, y)
			use ack_twice(a, 0, total(y))
			use ack_is_monotone_in_n(above(2, a), c + 1, total(y))
		}
		if n > 0 {
			so_far := value(Rec{g, h}, {n - 1, ..y})
			all := so_far + n - 1 + total(y)
			use rec_is_below(g, h, k, a, b, n - 1, y)
			assert value(Rec{g, h}, {n, ..y}) == value(h, {so_far, n - 1, ..y})
			assert total({so_far, n - 1, ..y}) == all
			assert value(h, {so_far, n - 1, ..y}) < ack(b, all)
			use ack_twice(b, 0, all)
			use ack_is_monotone_in_n(above(2, b), c, all)
			use ack_is_monotone(c, all, ack(c + 1, n - 1 + total(y)))
			assert ack(c + 1, n + total(y)) == ack(c, ack(c + 1, n - 1 + total(y)))
		}
	}
}

comp_is_below :: lemma(g: Prim, h: []Prim, k, m, a, b: Nat, x: []Nat) {
	requires is_below(g, len(h), a) && are_below(h, k, b) && len(x) == k && len(values(h, x)) == len(h)
	ensures value(Comp{m, g, h}, x) < ack(above(a, b), total(x))
	proof {
		assert value(Comp{m, g, h}, x) == value(g, values(h, x))
		use ack_is_monotone(a, total(values(h, x)), ack(b, total(x)))
		use ack_of_ack(a, b, total(x))
	}
}
as_many_values :: lemma(h: []Prim, x: []Nat) { ensures len(values(h, x)) == len(h) }
*/

/* @Verif
// The induction goes over a function and a list of them at the same time, because a Comp has both inside.
size :: func(f: Prim) -> Nat {
	switch f in f {
	case Comp: 1 + size(f.g) + sizes(f.h)
	case Rec:  1 + size(f.g) + size(f.h)
	case:      1
	}
}
sizes :: func(h: []Prim) -> Nat { 0 if len(h) == 0 else 1 + size(h[0]) + sizes(h[1:]) }
size_is_positive :: lemma(f: Prim) { ensures size(f) >= 1 }

is_comp :: pred(f: Prim) -> bool { switch f in f { case Comp: true case: false } }
is_rec :: pred(f: Prim) -> bool { switch f in f { case Rec: true case: false } }

comp_has_level :: lemma(g: Prim, h: []Prim, k: Nat) {
	requires is_below(g, len(h), level(g)) && are_below(h, k, levels(h))
	ensures is_below(Comp{k, g, h}, k, level(Comp{k, g, h}))
	use forall x: []Nat :: as_many_values(h, x)
	use forall x: []Nat :: comp_is_below(g, h, k, k, level(g), levels(h), x)
}
rec_has_level :: lemma(g, h: Prim, k: Nat) {
	requires is_below(g, k, level(g)) && is_below(h, k + 2, level(h))
	ensures is_below(Rec{g, h}, k + 1, level(Rec{g, h}))
	use forall x: []Nat :: rec_is_below(g, h, k, level(g), level(h), x[0], x[1:])
}
list_has_level :: lemma(f: Prim, h: []Prim, k: Nat) {
	requires is_below(f, k, level(f)) && are_below(h, k, levels(h))
	ensures are_below({f, ..h}, k, levels({f, ..h}))
	use forall x: []Nat :: ack_twice(level(f), levels(h), total(x))
}

simple_has_level :: lemma(f: Prim, k: Nat) {
	requires has_arity(f, k) && !is_comp(f) && !is_rec(f)
	ensures is_below(f, k, level(f))
	use forall x: []Nat :: part_of_total(x, 0)
	use forall x: []Nat :: part_of_total(x, f.(Proj).i)
	use forall m: Nat :: ack_1(m)
}
no_list_has_level :: lemma(k: Nat) { ensures are_below({}, k, levels({})) }

have_levels :: lemma(f: Prim, h: []Prim, k: Nat) {
	decreases size(f) + sizes(h)
	ensures has_arity(f, k) ==> is_below(f, k, level(f))
	ensures have_arity(h, k) ==> are_below(h, k, levels(h))
	proof {
		use no_list_has_level(k)
		if has_arity(f, k) && !is_comp(f) && !is_rec(f) { use simple_has_level(f, k) }
		if len(h) > 0 {
			use have_levels(h[0], h[1:], k)
			use list_has_level(h[0], h[1:], k)
		}
		if is_comp(f) {
			use size_is_positive(f.(Comp).g)
			use have_levels(f.(Comp).g, {}, len(f.(Comp).h))
			use have_levels(Zero{}, f.(Comp).h, k)
			use comp_has_level(f.(Comp).g, f.(Comp).h, k)
		}
		if is_rec(f) && k > 0 {
			use have_levels(f.(Rec).g, {}, k - 1)
			use have_levels(f.(Rec).h, {}, k + 1)
			use rec_has_level(f.(Rec).g, f.(Rec).h, k - 1)
		}
	}
}
*/

/* @Verif
bounded_by_ack :: lemma(f: Prim, k: Nat, x: []Nat) {
	requires has_arity(f, k) && len(x) == k
	ensures value(f, x) < ack(level(f), total(x))
	use have_levels(f, {}, k)
}

// 6.5: no f calculates ack(n, m). With a large m, f(m, m) stays below ack(level(f), 2 * m), and that is below ack(m, m).
ack_isnt_primitive_recursive :: lemma(f: Prim) {
	requires has_arity(f, 2)
	ensures exists n: Nat, m: Nat :: value(f, {n, m}) != ack(n, m)
	proof {
		m := above(level(f), 2)
		use bounded_by_ack(f, 2, {m, m})
		assert total({m, m}) == 2 * m
		use ack_2(m)
		use ack_is_monotone(level(f), 2 * m, ack(2, m))
		use ack_of_ack(level(f), 2, m)
		assert value(f, {m, m}) < ack(m, m)
	}
}
*/
