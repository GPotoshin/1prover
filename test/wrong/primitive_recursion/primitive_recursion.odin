package primitive_recursion

// Claims about the same functions that aren't true. In test/primitive_recursion are the ones that are.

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

PLUS :: Rec{g = Proj{0, 1}, h = Comp{3, Succ{}, {Proj{0, 3}}}}
TIMES :: Rec{g = Comp{1, Zero{}, {}}, h = Comp{3, PLUS, {Proj{0, 3}, Proj{2, 3}}}}
minus :: func(x, y: Nat) -> Nat { x - y if x >= y else 0 }
PRED :: Rec{g = Zero{}, h = Proj{1, 2}}
MINUS_FROM :: Rec{g = Proj{0, 1}, h = Comp{3, PRED, {Proj{0, 3}}}} // (y, x) -> x - y
truth :: func(b: bool) -> Nat { 1 if b else 0 }
ONE :: Comp{0, Succ{}, {Zero{}}}
IS_ZERO :: Rec{g = ONE, h = Comp{2, Zero{}, {}}}
is_true :: pred(r: Prim, x: []Nat) -> bool { value(r, x) == 1 }
negation :: func(k: Nat, r: Prim) -> Prim { Comp{k, IS_ZERO, {r}} }
ack :: func(n, m: Nat) -> Nat {
	decreases n, m
	m + 1 if n == 0 else ack(n - 1, 1) if m == 0 else ack(n - 1, ack(n, m - 1))
}
ACK :: func(n: Nat) -> Prim { Succ{} if n == 0 else Rec{g = Comp{0, ACK(n - 1), {ONE}}, h = Comp{2, ACK(n - 1), {Proj{0, 2}}}} }
total :: func(x: []Nat) -> Nat { 0 if len(x) == 0 else x[0] + total(x[1:]) }
above :: func(a, b: Nat) -> Nat { 2 + max(a, b) }
is_below :: pred(f: Prim, k, n: Nat) { forall x: []Nat :: len(x) == k ==> value(f, x) < ack(n, total(x)) }
triangle :: func(n: Nat) -> Nat { 0 if n == 0 else triangle(n - 1) + n }
pair :: func(x, y: Nat) -> Nat { triangle(x + y) + x }
least :: func(r: Prim, x: Nat, y: []Nat) -> Nat {
	(0 if is_true(r, {0, ..y}) else 1) if x == 0 else
	least(r, x - 1, y) if least(r, x - 1, y) < x else x if is_true(r, {x, ..y}) else x + 1
}
is_somewhere :: pred(r: Prim, z: Nat, y: []Nat) -> bool { is_true(r, {0, ..y}) if z == 0 else is_somewhere(r, z - 1, y) || is_true(r, {z, ..y}) }
fib :: func(n: Nat) -> Nat { 1 if n <= 1 else fib(n - 1) + fib(n - 2) }
divides :: pred(d, n: Nat) -> bool { exists q: Nat :: q * d == n }
is_prime :: pred(n: Nat) -> bool { n >= 2 && forall d: Nat :: divides(d, n) ==> d == 1 || d == n }
factorial :: func(n: Nat) -> Nat { 1 if n == 0 else n * factorial(n - 1) }

// The parameters are the wrong way round.
minus_wrong :: lemma(x, y: Nat) { ensures value(MINUS_FROM, {x, y}) == minus(x, y) }
// A Rec needs one parameter more.
arity_wrong :: lemma() { ensures has_arity(PLUS, 1) }
any_arity_wrong :: lemma(f: Prim, k: Nat) { requires has_arity(f, k) ensures has_arity(f, k + 1) }

ack_wrong :: lemma(n, m: Nat) { requires n <= 2 && m <= 2 ensures ack(n, m) <= 2 * m + 2 }
ack_is_strict_wrong :: lemma(k, m, n: Nat) { ensures ack(k, ack(m, n)) < ack(max(k, m), n) }
// One level for all functions: that there is one for each doesn't say so.
one_level_wrong :: lemma(f: Prim) { requires has_arity(f, 1) ensures is_below(f, 1, 3) }

least_wrong :: lemma(r: Prim, x: Nat, y: []Nat) { ensures least(r, x, y) <= x }
somewhere_wrong :: lemma(r: Prim, z: Nat, y: []Nat) { requires is_true(r, {z + 1, ..y}) ensures is_somewhere(r, z, y) }
pair_wrong :: lemma(x, y: Nat) { ensures pair(x, y) == pair(y, x) }
fib_wrong :: lemma(n: Nat) { requires n <= 7 ensures fib(n) <= 2 * n + 1 }

// Without 'd isn't 0'
divides_factorial_wrong :: lemma(d, n: Nat) { requires d <= n ensures divides(d, factorial(n)) }
prime_wrong :: lemma(n: Nat) { requires n >= 2 && n < 10 ensures is_prime(n * n - n - 1) || n == 2 }
*/
