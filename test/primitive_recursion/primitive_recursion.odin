package primitive_recursion

/* @Verif
Prim :: union #no_nil { Zero, Succ, Proj, Comp, Rec }
Zero :: struct {}                             // the constant 0, without parameters
Succ :: struct {}                             // x + 1
Proj :: struct { i, k: Nat }                  // x[i] of k parameters
Comp :: struct { k: Nat, g: Prim, h: []Prim } // g(h[0](x), h[1](x), ...) with k parameters
Rec  :: struct { g, h: Prim }                 // f(0, y) = g(y) and f(n + 1, y) = h(f(n, y), n, y)

has_arity :: pred(f: Prim, k: Nat) -> bool {
	switch f in f {
	case Zero: k == 0
	case Succ: k == 1
	case Proj: f.k == k && f.i < k
	case Comp: f.k == k && has_arity(f.g, len(f.h)) && have_arity(f.h, k)
	case Rec:  k > 0 && has_arity(f.g, k - 1) && has_arity(f.h, k + 1)
	}
}
have_arity :: pred(h: []Prim, k: Nat) -> bool { len(h) == 0 || has_arity(h[0], k) && have_arity(h[1:], k) }

value :: func(f: Prim, x: []Nat) -> Nat {
	decreases f, x[0]
	switch f in f {
	case Zero: 0
	case Succ: x[0] + 1
	case Proj: x[f.i]
	case Comp: value(f.g, values(f.h, x))
	case Rec:  value(f.g, x[1:]) if x[0] == 0 else value(f.h, {value(f, {x[0] - 1, ..x[1:]}), x[0] - 1, ..x[1:]})
	}
}
values :: func(h: []Prim, x: []Nat) -> []Nat { {} if len(h) == 0 else {value(h[0], x), ..values(h[1:], x)} }

// 1.1
PLUS :: Rec{g = Proj{0, 1}, h = Comp{3, Succ{}, {Proj{0, 3}}}}
plus_arity :: lemma() { ensures has_arity(PLUS, 2) }
plus_is_right :: lemma(x, y: Nat) { ensures value(PLUS, {x, y}) == x + y }

// 1.2
TIMES :: Rec{g = Comp{1, Zero{}, {}}, h = Comp{3, PLUS, {Proj{0, 3}, Proj{2, 3}}}}
times_arity :: lemma() { ensures has_arity(TIMES, 2) }
times_is_right :: lemma(x, y: Nat) {
	ensures value(TIMES, {x, y}) == x * y
	decreases x
	proof { if x > 0 { use times_is_right(x - 1, y) use plus_is_right((x - 1) * y, y) } }
}

power :: func(x, y: Nat) -> Nat { 1 if y == 0 else x * power(x, y - 1) }
ONE :: Comp{0, Succ{}, {Zero{}}}
POWER_OF :: Rec{g = Comp{1, ONE, {}}, h = Comp{3, TIMES, {Proj{0, 3}, Proj{2, 3}}}} // (y, x) -> x^y
POWER :: Comp{2, POWER_OF, {Proj{1, 2}, Proj{0, 2}}}
power_arity :: lemma() { ensures has_arity(POWER, 2) }
power_of_is_right :: lemma(x, y: Nat) {
	ensures value(POWER_OF, {y, x}) == power(x, y)
	decreases y
	proof { if y > 0 { use power_of_is_right(x, y - 1) use times_is_right(power(x, y - 1), x) } }
}
power_is_right :: lemma(x, y: Nat) { ensures value(POWER, {x, y}) == power(x, y) use power_of_is_right(x, y) }

// 2.1: x - y, or 0 if y is larger
minus :: func(x, y: Nat) -> Nat { x - y if x >= y else 0 }
PRED :: Rec{g = Zero{}, h = Proj{1, 2}}
pred_is_right :: lemma(x: Nat) { ensures value(PRED, {x}) == minus(x, 1) }
MINUS_FROM :: Rec{g = Proj{0, 1}, h = Comp{3, PRED, {Proj{0, 3}}}} // (y, x) -> x - y
MINUS :: Comp{2, MINUS_FROM, {Proj{1, 2}, Proj{0, 2}}}
minus_arity :: lemma() { ensures has_arity(MINUS, 2) }
minus_from_is_right :: lemma(x, y: Nat) { ensures value(MINUS_FROM, {y, x}) == minus(x, y) }
minus_is_right :: lemma(x, y: Nat) { ensures value(MINUS, {x, y}) == minus(x, y) use minus_from_is_right(x, y) }

// 2.2: a predicate is a function that is only 0 or 1
truth :: func(b: bool) -> Nat { 1 if b else 0 }
IS_ZERO :: Rec{g = ONE, h = Comp{2, Zero{}, {}}}
is_zero_arity :: lemma() { ensures has_arity(IS_ZERO, 1) }
is_zero_is_right :: lemma(x: Nat) { ensures value(IS_ZERO, {x}) == truth(x == 0) }

// 2.3: for functions f and g with k parameters
is_less :: func(k: Nat, f, g: Prim) -> Prim { Comp{k, IS_ZERO, {Comp{k, IS_ZERO, {Comp{k, MINUS, {g, f}}}}}} }
is_at_most :: func(k: Nat, f, g: Prim) -> Prim { Comp{k, IS_ZERO, {Comp{k, MINUS, {f, g}}}} }
both :: func(k: Nat, r, s: Prim) -> Prim { Comp{k, TIMES, {r, s}} }
is_equal :: func(k: Nat, f, g: Prim) -> Prim { both(k, is_at_most(k, f, g), is_at_most(k, g, f)) }
less_is_right :: lemma(k: Nat, f, g: Prim, x: []Nat) {
	ensures value(is_less(k, f, g), x) == truth(value(f, x) < value(g, x))
	use minus_is_right(value(g, x), value(f, x))
	use is_zero_is_right(minus(value(g, x), value(f, x)))
	use is_zero_is_right(truth(minus(value(g, x), value(f, x)) == 0))
}
at_most_is_right :: lemma(k: Nat, f, g: Prim, x: []Nat) {
	ensures value(is_at_most(k, f, g), x) == truth(value(f, x) <= value(g, x))
	use minus_is_right(value(f, x), value(g, x))
	use is_zero_is_right(minus(value(f, x), value(g, x)))
}
equal_is_right :: lemma(k: Nat, f, g: Prim, x: []Nat) {
	ensures value(is_equal(k, f, g), x) == truth(value(f, x) == value(g, x))
	use at_most_is_right(k, f, g, x)
	use at_most_is_right(k, g, f, x)
	use times_is_right(truth(value(f, x) <= value(g, x)), truth(value(g, x) <= value(f, x)))
}
comparisons_arity :: lemma(k: Nat, f, g: Prim) {
	requires has_arity(f, k) && has_arity(g, k)
	ensures has_arity(is_less(k, f, g), k) && has_arity(is_at_most(k, f, g), k) && has_arity(is_equal(k, f, g), k)
}

// 2.4: if r and s are predicates
is_true :: pred(r: Prim, x: []Nat) -> bool { value(r, x) == 1 }
is_predicate :: pred(r: Prim) -> bool { forall x: []Nat :: value(r, x) <= 1 }
negation :: func(k: Nat, r: Prim) -> Prim { Comp{k, IS_ZERO, {r}} }
either :: func(k: Nat, r, s: Prim) -> Prim { negation(k, both(k, negation(k, r), negation(k, s))) }
not_is_right :: lemma(k: Nat, r: Prim, x: []Nat) { requires value(r, x) <= 1 ensures value(negation(k, r), x) == truth(!is_true(r, x)) use is_zero_is_right(value(r, x)) }
and_is_right :: lemma(k: Nat, r, s: Prim, x: []Nat) { requires value(r, x) <= 1 && value(s, x) <= 1 ensures value(both(k, r, s), x) == truth(is_true(r, x) && is_true(s, x)) use times_is_right(value(r, x), value(s, x)) }
or_is_right :: lemma(k: Nat, r, s: Prim, x: []Nat) { requires value(r, x) <= 1 && value(s, x) <= 1 ensures value(either(k, r, s), x) == truth(is_true(r, x) || is_true(s, x))
	use not_is_right(k, r, x)
	use not_is_right(k, s, x)
	use and_is_right(k, negation(k, r), negation(k, s), x)
	use not_is_right(k, both(k, negation(k, r), negation(k, s)), x)
}

// 2.5: f where r is 1, and g everywhere else
sum_of :: func(k: Nat, f, g: Prim) -> Prim { Comp{k, PLUS, {f, g}} }
if_else :: func(k: Nat, r, f, g: Prim) -> Prim { sum_of(k, both(k, f, r), both(k, g, negation(k, r))) }
if_else_is_right :: lemma(k: Nat, r, f, g: Prim, x: []Nat) {
	requires value(r, x) <= 1
	ensures value(if_else(k, r, f, g), x) == (value(f, x) if is_true(r, x) else value(g, x))
	use not_is_right(k, r, x)
	use times_is_right(value(f, x), value(r, x))
	use times_is_right(value(g, x), value(negation(k, r), x))
	use plus_is_right(value(f, x) * value(r, x), value(g, x) * value(negation(k, r), x))
}
if_else_arity :: lemma(k: Nat, r, f, g: Prim) { requires has_arity(r, k) && has_arity(f, k) && has_arity(g, k) ensures has_arity(if_else(k, r, f, g), k) }
*/
