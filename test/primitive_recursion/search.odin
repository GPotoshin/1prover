package primitive_recursion

// Questions 3, 4 and 5: sums, products and searches up to a bound

/* @Verif
// The parameters from i on, as functions of all k: value(rest(i, k), x) == x[i:]
rest :: func(i, k: Nat) -> []Prim { decreases k - i {} if i >= k else {Proj{i, k}, ..rest(i + 1, k)} }
one_step :: lemma(x: []Nat, i: Nat) { requires i < len(x) decreases i ensures x[i:] == {x[i], ..x[i + 1:]} proof { if i > 0 { use one_step(x[1:], i - 1) } } }
nothing_left :: lemma(x: []Nat) { decreases len(x) ensures len(x[len(x):]) == 0 proof { if len(x) > 0 { use nothing_left(x[1:]) } } }
rest_is_right :: lemma(i, k: Nat, x: []Nat) {
	requires i <= k && len(x) == k
	ensures values(rest(i, k), x) == x[i:]
	decreases k - i
	proof {
		if i == k { use nothing_left(x) }
		if i < k {
			use one_step(x, i)
			use rest_is_right(i + 1, k, x)
			assert values(rest(i, k), x) == {x[i], ..values(rest(i + 1, k), x)}
		}
	}
}
rest_length :: lemma(i, k: Nat) { requires i <= k decreases k - i ensures len(rest(i, k)) == k - i }
rest_arity :: lemma(i, k: Nat) { decreases k - i ensures have_arity(rest(i, k), k) }

// 3.1: g(0, y) + g(1, y) + ... + g(z, y), and the product. y has k parameters.
sum_up_to :: func(g: Prim, z: Nat, y: []Nat) -> Nat { value(g, {0, ..y}) if z == 0 else sum_up_to(g, z - 1, y) + value(g, {z, ..y}) }
product_up_to :: func(g: Prim, z: Nat, y: []Nat) -> Nat { value(g, {0, ..y}) if z == 0 else product_up_to(g, z - 1, y) * value(g, {z, ..y}) }

first_of :: func(k: Nat, g: Prim) -> Prim { Comp{k, g, {Comp{k, Zero{}, {}}, ..rest(0, k)}} }
next_of :: func(k: Nat, g: Prim) -> Prim { Comp{k + 2, g, {Comp{k + 2, Succ{}, {Proj{1, k + 2}}}, ..rest(2, k + 2)}} }
SUM :: func(k: Nat, g: Prim) -> Prim { Rec{g = first_of(k, g), h = Comp{k + 2, PLUS, {Proj{0, k + 2}, next_of(k, g)}}} }
PRODUCT :: func(k: Nat, g: Prim) -> Prim { Rec{g = first_of(k, g), h = Comp{k + 2, TIMES, {Proj{0, k + 2}, next_of(k, g)}}} }

first_is_right :: lemma(k: Nat, g: Prim, y: []Nat) { requires len(y) == k ensures value(first_of(k, g), y) == value(g, {0, ..y}) use rest_is_right(0, k, y) }
next_is_right :: lemma(k: Nat, g: Prim, r, z: Nat, y: []Nat) {
	requires len(y) == k
	ensures value(next_of(k, g), {r, z, ..y}) == value(g, {z + 1, ..y})
	use rest_is_right(2, k + 2, {r, z, ..y})
}
sum_is_right :: lemma(k: Nat, g: Prim, z: Nat, y: []Nat) {
	requires len(y) == k
	ensures value(SUM(k, g), {z, ..y}) == sum_up_to(g, z, y)
	decreases z
	proof {
		use first_is_right(k, g, y)
		if z > 0 {
			use sum_is_right(k, g, z - 1, y)
			use next_is_right(k, g, sum_up_to(g, z - 1, y), z - 1, y)
			use plus_is_right(sum_up_to(g, z - 1, y), value(g, {z, ..y}))
		}
	}
}
product_is_right :: lemma(k: Nat, g: Prim, z: Nat, y: []Nat) {
	requires len(y) == k
	ensures value(PRODUCT(k, g), {z, ..y}) == product_up_to(g, z, y)
	decreases z
	proof {
		use first_is_right(k, g, y)
		if z > 0 {
			use product_is_right(k, g, z - 1, y)
			use next_is_right(k, g, product_up_to(g, z - 1, y), z - 1, y)
			use times_is_right(product_up_to(g, z - 1, y), value(g, {z, ..y}))
		}
	}
}
*/

/* @Verif
// 3.2: is there an x <= z with r(x, y)? Is it so for all of them? r is a predicate, so it is 0 or 1.
is_predicate_for :: pred(r: Prim, z: Nat, y: []Nat) -> bool { forall x: Nat :: x <= z ==> value(r, {x, ..y}) <= 1 }
is_somewhere :: pred(r: Prim, z: Nat, y: []Nat) -> bool { is_true(r, {0, ..y}) if z == 0 else is_somewhere(r, z - 1, y) || is_true(r, {z, ..y}) }
is_everywhere :: pred(r: Prim, z: Nat, y: []Nat) -> bool { is_true(r, {0, ..y}) if z == 0 else is_everywhere(r, z - 1, y) && is_true(r, {z, ..y}) }
somewhere_means :: lemma(r: Prim, z: Nat, y: []Nat) { ensures is_somewhere(r, z, y) == exists x: Nat :: x <= z && is_true(r, {x, ..y}) }
everywhere_means :: lemma(r: Prim, z: Nat, y: []Nat) { ensures is_everywhere(r, z, y) == forall x: Nat :: x <= z ==> is_true(r, {x, ..y}) }

ANY :: func(k: Nat, r: Prim) -> Prim { negation(k + 1, Comp{k + 1, IS_ZERO, {SUM(k, r)}}) }
ALL :: func(k: Nat, r: Prim) -> Prim { PRODUCT(k, r) }
sum_of_predicate :: lemma(r: Prim, z: Nat, y: []Nat) { requires is_predicate_for(r, z, y) decreases z ensures (sum_up_to(r, z, y) > 0) == is_somewhere(r, z, y) proof { if z > 0 { use sum_of_predicate(r, z - 1, y) } } }
product_of_predicate :: lemma(r: Prim, z: Nat, y: []Nat) { requires is_predicate_for(r, z, y) decreases z ensures product_up_to(r, z, y) == truth(is_everywhere(r, z, y)) proof { if z > 0 { use product_of_predicate(r, z - 1, y) } } }
any_is_right :: lemma(k: Nat, r: Prim, z: Nat, y: []Nat) {
	requires len(y) == k && is_predicate_for(r, z, y)
	ensures value(ANY(k, r), {z, ..y}) == truth(is_somewhere(r, z, y))
	use sum_is_right(k, r, z, y)
	use sum_of_predicate(r, z, y)
	use is_zero_is_right(sum_up_to(r, z, y))
	use is_zero_is_right(truth(sum_up_to(r, z, y) == 0))
}
all_is_right :: lemma(k: Nat, r: Prim, z: Nat, y: []Nat) {
	requires len(y) == k && is_predicate_for(r, z, y)
	ensures value(ALL(k, r), {z, ..y}) == truth(is_everywhere(r, z, y))
	use product_is_right(k, r, z, y)
	use product_of_predicate(r, z, y)
}

// What is made of well formed functions is one too.
logic_arity :: lemma(k: Nat, r, s: Prim) { requires has_arity(r, k) && has_arity(s, k) ensures has_arity(negation(k, r), k) && has_arity(both(k, r, s), k) && has_arity(either(k, r, s), k) }
first_arity :: lemma(k: Nat, g: Prim) { requires has_arity(g, k + 1) ensures has_arity(first_of(k, g), k) use rest_length(0, k) use rest_arity(0, k) }
next_of_arity :: lemma(k: Nat, g: Prim) { requires has_arity(g, k + 1) ensures has_arity(next_of(k, g), k + 2) use rest_length(2, k + 2) use rest_arity(2, k + 2) }
sum_arity :: lemma(k: Nat, g: Prim) { requires has_arity(g, k + 1) ensures has_arity(SUM(k, g), k + 1) use first_arity(k, g) use next_of_arity(k, g) use plus_arity() }
product_arity :: lemma(k: Nat, g: Prim) { requires has_arity(g, k + 1) ensures has_arity(PRODUCT(k, g), k + 1) use first_arity(k, g) use next_of_arity(k, g) use times_arity() }
any_arity :: lemma(k: Nat, r: Prim) { requires has_arity(r, k + 1) ensures has_arity(ANY(k, r), k + 1) use sum_arity(k, r) use is_zero_arity() }

// 4.1: the smallest v <= x with r(v, y), or x + 1. It is how many v <= x have no u <= v with r(u, y).
NONE :: func(k: Nat, r: Prim) -> Prim { PRODUCT(k, negation(k + 1, r)) }
MIN :: func(k: Nat, r: Prim) -> Prim { SUM(k, NONE(k, r)) }
least :: func(r: Prim, x: Nat, y: []Nat) -> Nat {
	(0 if is_true(r, {0, ..y}) else 1) if x == 0 else
	least(r, x - 1, y) if least(r, x - 1, y) < x else x if is_true(r, {x, ..y}) else x + 1
}
least_means :: lemma(r: Prim, x: Nat, y: []Nat) {
	decreases x
	ensures least(r, x, y) <= x + 1 && (least(r, x, y) <= x ==> is_true(r, {least(r, x, y), ..y}))
	ensures forall v: Nat :: v < least(r, x, y) ==> !is_true(r, {v, ..y})
	proof { if x > 0 { use least_means(r, x - 1, y) } }
}
is_least :: lemma(r: Prim, x, m: Nat, y: []Nat) {
	requires m <= x && is_true(r, {m, ..y}) && forall v: Nat :: v < m ==> !is_true(r, {v, ..y})
	ensures least(r, x, y) == m
	use least_means(r, x, y)
}
none_is_right :: lemma(k: Nat, r: Prim, z: Nat, y: []Nat) {
	requires len(y) == k && is_predicate_for(r, z, y)
	ensures value(NONE(k, r), {z, ..y}) == truth(least(r, z, y) == z + 1)
	decreases z
	proof {
		use product_is_right(k, negation(k + 1, r), z, y)
		use not_is_right(k + 1, r, {z, ..y})
		if z > 0 {
			use none_is_right(k, r, z - 1, y)
			use product_is_right(k, negation(k + 1, r), z - 1, y)
			use least_means(r, z - 1, y)
		}
	}
}
min_arity :: lemma(k: Nat, r: Prim) { requires has_arity(r, k + 1) ensures has_arity(MIN(k, r), k + 1) use logic_arity(k + 1, r, r) use product_arity(k, negation(k + 1, r)) use sum_arity(k, NONE(k, r)) }
min_is_right :: lemma(k: Nat, r: Prim, x: Nat, y: []Nat) {
	requires len(y) == k && is_predicate_for(r, x, y)
	ensures value(MIN(k, r), {x, ..y}) == least(r, x, y)
	decreases x
	proof {
		use sum_is_right(k, NONE(k, r), x, y)
		use none_is_right(k, r, x, y)
		if x > 0 {
			use min_is_right(k, r, x - 1, y)
			use sum_is_right(k, NONE(k, r), x - 1, y)
			use least_means(r, x - 1, y)
		}
	}
}
*/

/* @Verif
// 4.3: Cantor's pairs. They are numbered along the diagonals, and triangle(x + y) is where the one of (x, y) starts.
triangle :: func(n: Nat) -> Nat { 0 if n == 0 else triangle(n - 1) + n }
pair :: func(x, y: Nat) -> Nat { triangle(x + y) + x }
twice_triangle :: lemma(n: Nat) { ensures 2 * triangle(n) == n * (n + 1) }
pair_is_cantors :: lemma(x, y: Nat) { use twice_triangle(x + y) ensures 2 * pair(x, y) == (x + y) * (x + y) + 3 * x + y }
TRIANGLE :: Rec{g = Zero{}, h = Comp{2, PLUS, {Proj{0, 2}, Comp{2, Succ{}, {Proj{1, 2}}}}}}
PAIR :: Comp{2, PLUS, {Comp{2, TRIANGLE, {PLUS}}, Proj{0, 2}}}
triangle_is_right :: lemma(n: Nat) { ensures value(TRIANGLE, {n}) == triangle(n) decreases n proof { if n > 0 { use triangle_is_right(n - 1) use plus_is_right(triangle(n - 1), n) } } }
pair_is_right :: lemma(x, y: Nat) { ensures value(PAIR, {x, y}) == pair(x, y) use plus_is_right(x, y) use triangle_is_right(x + y) use plus_is_right(triangle(x + y), x) }

triangle_grows :: lemma(a, b: Nat) { requires a < b decreases b ensures triangle(a) + a < triangle(b) proof { if a < b - 1 { use triangle_grows(a, b - 1) } } }
pair_is_injective :: lemma(a, b, x, y: Nat) {
	requires pair(a, b) == pair(x, y)
	ensures a == x && b == y
	proof {
		if a + b < x + y { use triangle_grows(a + b, x + y) }
		if x + y < a + b { use triangle_grows(x + y, a + b) }
	}
}
// The next one is further down on the same diagonal, or at the start of the next.
left :: func(z: Nat) -> Nat { 0 if z == 0 || right(z - 1) == 0 else left(z - 1) + 1 }
right :: func(z: Nat) -> Nat { 0 if z == 0 else left(z - 1) + 1 if right(z - 1) == 0 else right(z - 1) - 1 }
pair_is_surjective :: lemma(z: Nat) { ensures pair(left(z), right(z)) == z }

IS_PAIR :: is_equal(3, Comp{3, PAIR, {Proj{1, 3}, Proj{0, 3}}}, Proj{2, 3}) // of y, x and z
IS_LEFT :: Comp{2, ANY(2, IS_PAIR), {Proj{1, 2}, Proj{0, 2}, Proj{1, 2}}}   // of x and z: is there a y?
LEFT :: Comp{1, MIN(1, IS_LEFT), {Proj{0, 1}, Proj{0, 1}}}
is_pair_is_right :: lemma(y, x, z: Nat) {
	ensures value(IS_PAIR, {y, x, z}) == truth(pair(x, y) == z)
	use pair_is_right(x, y)
	use equal_is_right(3, Comp{3, PAIR, {Proj{1, 3}, Proj{0, 3}}}, Proj{2, 3}, {y, x, z})
}
parts_are_small :: lemma(x, y: Nat) { ensures x <= pair(x, y) && y <= pair(x, y) }
left_means :: lemma(x, z: Nat) {
	ensures (exists y: Nat :: y <= z && pair(x, y) == z) == (x == left(z))
	use pair_is_surjective(z)
	use parts_are_small(left(z), right(z))
	use forall y: Nat :: pair_is_injective(x, y, left(z), right(z))
}
is_left_is_right :: lemma(x, z: Nat) {
	ensures value(IS_LEFT, {x, z}) == truth(x == left(z))
	use left_means(x, z)
	use forall y: Nat :: is_pair_is_right(y, x, z)
	use any_is_right(2, IS_PAIR, z, {x, z})
	use somewhere_means(IS_PAIR, z, {x, z})
}
left_is_found :: lemma(z: Nat) { ensures left(z) <= z && is_true(IS_LEFT, {left(z), z}) use is_left_is_right(left(z), z) use parts_are_small(left(z), right(z)) use pair_is_surjective(z) }
nothing_before_left :: lemma(z, v: Nat) { requires v < left(z) ensures !is_true(IS_LEFT, {v, z}) use is_left_is_right(v, z) }
left_is_least :: lemma(z: Nat) {
	ensures least(IS_LEFT, z, {z}) == left(z)
	use left_is_found(z)
	use forall v: Nat :: nothing_before_left(z, v)
	use is_least(IS_LEFT, z, left(z), {z})
}
is_left_is_predicate :: lemma(z: Nat) { ensures is_predicate_for(IS_LEFT, z, {z}) use forall x: Nat :: is_left_is_right(x, z) }
twice_the_same :: lemma(f: Prim, z: Nat) { ensures value(Comp{1, f, {Proj{0, 1}, Proj{0, 1}}}, {z}) == value(f, {z, z}) }
left_is_right :: lemma(z: Nat) {
	ensures value(LEFT, {z}) == left(z)
	use twice_the_same(MIN(1, IS_LEFT), z)
	use is_left_is_predicate(z)
	use min_is_right(1, IS_LEFT, z, {z})
	use left_is_least(z)
}
*/

/* @Verif
pair_arity :: lemma() { ensures has_arity(PAIR, 2) && has_arity(TRIANGLE, 1) }

// 5.1: two Fibonacci numbers in a pair, so that one step back is enough
fib :: func(n: Nat) -> Nat { 1 if n <= 1 else fib(n - 1) + fib(n - 2) }
two_fibs :: func(n: Nat) -> Nat { pair(1, 1) if n == 0 else pair(right(two_fibs(n - 1)), left(two_fibs(n - 1)) + right(two_fibs(n - 1))) }
parts_of_pair :: lemma(x, y: Nat) {
	ensures left(pair(x, y)) == x && right(pair(x, y)) == y
	use pair_is_surjective(pair(x, y))
	use pair_is_injective(left(pair(x, y)), right(pair(x, y)), x, y)
}
two_fibs_are_right :: lemma(n: Nat) {
	ensures two_fibs(n) == pair(fib(n), fib(n + 1))
	decreases n
	proof {
		if n > 0 {
			use two_fibs_are_right(n - 1)
			use parts_of_pair(fib(n - 1), fib(n))
		}
	}
}
*/
