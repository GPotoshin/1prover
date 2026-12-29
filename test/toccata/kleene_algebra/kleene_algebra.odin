package kleene_algebra

/*
Kleene algebra, from the Toccata gallery of Why3: examples/kleene_algebra.mlw.

	https://toccata.gitlabpages.inria.fr/toccata/gallery/kleene_algebra.en.html

The source is four modules, and only the last one has values that Odin can hold:

	module SemiRing       an abstract type t with zero, one, +, *, and the power x^n
	module Dioid          SemiRing with Idem (x + x = x), and the order x <= y defined as x + y = y
	module KleeneAlgebra  Dioid with the star !x, fixed by four axioms, and sum_pow
	module RelAlgebra     the instance the file ends with: t = set (a, a), a relation on an abstract
	                      set a, with zero = empty, one = the diagonal, + = union, * = composition,
	                      and ! = the reflexive transitive closure, given inductively by in_star

What is concretized here, and how:

	- the abstract set `a` is the numbers 0 ..< n, so a relation is an n by n boolean matrix. Why3's
	  `set (a, a)` would be `Rel{n: int, entries: []bool}`, but odin-prover has no struct with a slice in
	  it, so a relation is the flat `[]bool` with its dimension `n` beside it, exactly as
	  `warshall_algorithm` does with Why3's `matrix`, and `mem (i, j) s` reads `s[i * n + j]`.
	- an equation between relations is an equation between boolean matrices, and two of those are
	  equal exactly when they agree on every pair. So each Why3 equation below is a clause about
	  `mem`, and the lemmas take `i` and `j` where the source writes the equation.
	- `zero` is `empty`, `one` is `map (fun a -> (a, a)) all`, `post` and `pre` are a row and a
	  column, `(+)` is `union`, `(*)` keeps the pairs with a vertex between them (the source's
	  `not (disjoint (post s1 a1) (pre s2 a2))`, which is `exists x`), `(^)` is the recursive power,
	  `sum_pow` the recursive sum, and `!` is `one + x + x^2 + ... + x^n`.
	- `in_star` is inductive in Why3: reflexive, and one more edge at the end. Here the closure is
	  the sum of the powers instead, which is the same relation over finitely many vertices, because
	  a walk of more than n edges passes the same vertex twice and what lies between the two visits
	  can be left out. The step of `in_star` adds an edge at the *end* of a walk, while Why3's `(^)`
	  is `x * x^(n-1)`, an edge at the *start*; both build the same walks.
	- the Kleene algebra axioms are what the closure satisfies. Over these relations they are
	  theorems, so they are stated as lemmas below where a clause can say them (an equation of
	  values, said pair by pair) and kept in the comment of module KleeneAlgebra where it cannot.
*/

/* @Verif
// (i, j) in s. Why3 writes `mem (i, j) s`, and the matrix keeps that in row i.
mem :: pred(s: []bool, n, i, j: Zahl) -> bool { s[i * n + j] }

// What every relation here is: a dimension that is not negative, and n * n entries.
is_rel :: pred(s: []bool, n: Zahl) -> bool { 0 <= n && len(s) == n * n }

// The dimension of a matrix here is an int, so n * n has to fit in one. Why3's `set (a, a)` has
// no such limit; this is the price of a matrix, and every procedure below asks for it.
small :: pred(n: Zahl) -> bool { 0 <= n && n * n <= max(int) }

// `constant zero : t = empty`, with its `zero_def : forall x. not mem x zero`.
is_zero :: pred(s: []bool, n: Zahl) -> bool { forall i in 0..<n, j in 0..<n :: !mem(s, n, i, j) }

// `constant one : t = map (fun a -> (a, a)) all`, with `one_def : forall x : a. mem (x, x) one`.
// The map of the source gives exactly the pairs with two equal sides, so this says both ways:
// that is what makes `one` a value here and not an assumption.
is_one :: pred(s: []bool, n: Zahl) -> bool { forall i in 0..<n, j in 0..<n :: mem(s, n, i, j) == (i == j) }

// s1 + s2, which Why3 defines as `union s1 s2`:
//   ensures { forall x. mem x result <-> mem x s1 \/ mem x s2 }
union_mem :: pred(s1, s2: []bool, n, i, j: Zahl) -> bool { mem(s1, n, i, j) || mem(s2, n, i, j) }

// s1 * s2, which Why3 defines as the pairs (a1, a2) whose `post s1 a1` and `pre s2 a2` are not
// disjoint, that is the pairs with a vertex between them:
//   ensures { forall a1 a2. mem (a1, a2) result <->
//                          exists x. mem (a1, x) s1 /\ mem (x, a2) s2 }
mul_mem :: pred(s1, s2: []bool, n, a1, a2: Zahl) -> bool {
	exists x in 0..<n :: mem(s1, n, a1, x) && mem(s2, n, x, a2)
}

// Why3's `let rec ghost function (^) (x : t) (n : int) : t`, `one` at n = 0 and `x * x^(n-1)`
// above it: the first edge of a walk comes before the rest of it.
power_mem :: pred(s: []bool, n, k, i, j: Zahl) -> bool {
	decreases k
	(k == 0 && i == j) ||
	(0 < k && exists x in 0..<n :: mem(s, n, i, x) && power_mem(s, n, k - 1, x, j))
}

// Why3's `sum_pow x a b`, which is x^a + ... + x^(b-1), and zero when b = a.
sum_pow_mem :: pred(s: []bool, n, a, b, i, j: Zahl) -> bool {
	decreases b - a
	0 < b - a && (power_mem(s, n, b - 1, i, j) || sum_pow_mem(s, n, a, b - 1, i, j))
}

// one + x + ... + x^k: `sum_pow x 0 (k + 1)` in the source, with the bound named because the
// loop of `star` walks it.
upto_mem :: pred(s: []bool, n, k, i, j: Zahl) -> bool { exists m in 0..=k :: power_mem(s, n, m, i, j) }

// Why3's `let ghost function (!_) (s : t) = filter all (in_star s)`: the reflexive transitive
// closure of s. Over n vertices one + x + ... + x^n is that closure, see `star` below.
star_mem :: pred(s: []bool, n, i, j: Zahl) -> bool { upto_mem(s, n, n, i, j) }

// The order of Dioid, `predicate (<=) (x : t) (y : t) = x + y = y`, which for relations is that
// every pair of x is a pair of y: that is its `lemma le_mem`.
le :: pred(s, t: []bool, n: Zahl) -> bool {
	forall i in 0..<n, j in 0..<n :: mem(s, n, i, j) ==> mem(t, n, i, j)
}

// Why3 writes the value of `s1 + s2` as an equation between two relations; a clause can only say
// that this relation is that value, pair by pair. The same for a product, a power, and a closure:
// that is what the lemmas of the three algebra modules below need to name.
sum_of :: pred(r, s1, s2: []bool, n: Zahl) -> bool {
	forall i in 0..<n, j in 0..<n :: mem(r, n, i, j) == union_mem(s1, s2, n, i, j)
}
product_of :: pred(r, s1, s2: []bool, n: Zahl) -> bool {
	forall i in 0..<n, j in 0..<n :: mem(r, n, i, j) == mul_mem(s1, s2, n, i, j)
}
power_of :: pred(p, s: []bool, n, k: Zahl) -> bool {
	forall i in 0..<n, j in 0..<n :: mem(p, n, i, j) == power_mem(s, n, k, i, j)
}
star_of :: pred(st, s: []bool, n: Zahl) -> bool {
	forall i in 0..<n, j in 0..<n :: mem(st, n, i, j) == star_mem(s, n, i, j)
}
*/

// `constant zero : t = empty` of SemiRing: nothing is in it. Why3 has one zero for the whole
// algebra; a matrix has to be told how many rows and columns of nothing it has.
/* @Verif
requires small(n)
ensures len(result) == n * n
ensures is_rel(result, n)
ensures is_zero(result, n)
*/
zero :: proc(n: int) -> []bool {
	return make([]bool, n * n)
}

// `constant one : t = map (fun a -> (a, a)) all` of SemiRing: the diagonal.
/* @Verif
requires small(n)
ensures len(result) == n * n
ensures is_rel(result, n)
ensures is_one(result, n)
*/
one :: proc(n: int) -> []bool {
	entries := make([]bool, n * n)
	/* @Verif
	invariant forall x in 0..<n, y in 0..<n :: entries[x * n + y] == (x == y && x < i)
	*/
	for i in 0..<n {
		entries[i * n + i] = true
	}
	return entries
}

// Why3's `post s x`, the second parts of the pairs of s whose first part is x:
//   ensures { forall y. mem y result <-> mem (x, y) s }
// Why3's `post` gives a subset of the whole abstract set a; here the vertices are 0 ..< n, so the
// result is a []bool of that length, and x has to be one of the vertices.
/* @Verif
requires is_rel(s, n)
requires small(n)
requires 0 <= x && x < n
ensures len(result) == n
ensures forall y in 0..<n :: result[y] == mem(s, n, x, y)
*/
post :: proc(s: []bool, n: int, x: int) -> (result: []bool) {
	result = make([]bool, n)
	/* @Verif
	invariant len(result) == n
	invariant forall z in 0..<n :: result[z] == (mem(s, n, x, z) && z < y)
	*/
	for y in 0..<n {
		result[y] = s[x * n + y]
	}
	return
}

// Why3's `pre s y`, the first parts of the pairs of s whose second part is y:
//   ensures { forall x. mem x result <-> mem (x, y) s }
// It is the column y, where `post` is the row x.
/* @Verif
requires is_rel(s, n)
requires small(n)
requires 0 <= y && y < n
ensures len(result) == n
ensures forall x in 0..<n :: result[x] == mem(s, n, x, y)
*/
pre :: proc(s: []bool, n: int, y: int) -> (result: []bool) {
	result = make([]bool, n)
	/* @Verif
	invariant len(result) == n
	invariant forall z in 0..<n :: result[z] == (mem(s, n, z, y) && z < x)
	*/
	for x in 0..<n {
		result[x] = s[x * n + y]
	}
	return
}

// Why3's `let ghost function (+) (s1 s2 : t)`, which is `union s1 s2`:
//   ensures { forall x. mem x result <-> mem x s1 \/ mem x s2 }
/* @Verif
requires is_rel(s1, n) && is_rel(s2, n)
requires small(n)
ensures len(result) == n * n
ensures is_rel(result, n)
ensures forall i in 0..<n, j in 0..<n :: mem(result, n, i, j) == union_mem(s1, s2, n, i, j)
*/
add :: proc(s1, s2: []bool, n: int) -> []bool {
	entries := make([]bool, n * n)
	/* @Verif
	invariant forall x in 0..<n, y in 0..<n :: entries[x * n + y] == (union_mem(s1, s2, n, x, y) && x < i)
	*/
	for i in 0..<n {
		/* @Verif
		invariant forall x in 0..<n, y in 0..<n ::
			entries[x * n + y] == (union_mem(s1, s2, n, x, y) && (x < i || (x == i && y < j)))
		*/
		for j in 0..<n {
			entries[i * n + j] = s1[i * n + j] || s2[i * n + j]
		}
	}
	return entries
}

// Why3's `let ghost function (*) (s1 s2 : t)`, the pairs (a1, a2) with a vertex between them:
//   ensures { forall a1 a2. mem (a1, a2) result <->
//                          exists x. mem (a1, x) s1 /\ mem (x, a2) s2 }
// The source filters all of `all` on `not (disjoint (post s1 a1) (pre s2 a2))`: a vertex x that is
// in the row of a1 and in the column of a2, which is the exists below.
/* @Verif
requires is_rel(s1, n) && is_rel(s2, n)
requires small(n)
ensures len(result) == n * n
ensures is_rel(result, n)
ensures forall a1 in 0..<n, a2 in 0..<n :: mem(result, n, a1, a2) == mul_mem(s1, s2, n, a1, a2)
*/
mul :: proc(s1, s2: []bool, n: int) -> []bool {
	entries := make([]bool, n * n)
	/* @Verif
	invariant forall x in 0..<n, y in 0..<n :: entries[x * n + y] == (mul_mem(s1, s2, n, x, y) && x < a1)
	*/
	for a1 in 0..<n {
		/* @Verif
		invariant forall x in 0..<n, y in 0..<n ::
			entries[x * n + y] == (mul_mem(s1, s2, n, x, y) && (x < a1 || (x == a1 && y < a2)))
		*/
		for a2 in 0..<n {
			found := false
			/* @Verif
			invariant found == (exists x in 0..<k :: mem(s1, n, a1, x) && mem(s2, n, x, a2))
			*/
			for k in 0..<n {
				found = found || (s1[a1 * n + k] && s2[k * n + a2])
			}
			entries[a1 * n + a2] = found
		}
	}
	return entries
}

// Why3's `let rec ghost function (^) (x : t) (n : int) : t`, with `requires { n >= 0 }` and
// `variant { n }`:
//   if n = 0 then one else x * x^(n-1)
/* @Verif
requires is_rel(s, n)
requires small(n)
requires 0 <= k
decreases k
ensures len(result) == n * n
ensures is_rel(result, n)
ensures forall i in 0..<n, j in 0..<n :: mem(result, n, i, j) == power_mem(s, n, k, i, j)
*/
power :: proc(s: []bool, n: int, k: int) -> []bool {
	if k == 0 {
		return one(n)
	}
	r := power(s, n, k - 1)
	return mul(s, r, n)
}

// Why3's `let rec ghost function sum_pow (x : t) (a b: int) : t`, with `requires { b >= a >= 0 }`
// and `variant { b - a }`:
//   if b = a then zero else sum_pow x a (b - 1) + x ^ (b - 1)
/* @Verif
requires is_rel(s, n)
requires small(n)
requires 0 <= a && a <= b
decreases b - a
ensures len(result) == n * n
ensures is_rel(result, n)
ensures forall i in 0..<n, j in 0..<n :: mem(result, n, i, j) == sum_pow_mem(s, n, a, b, i, j)
*/
sum_pow :: proc(s: []bool, n: int, a, b: int) -> []bool {
	if b == a {
		return zero(n)
	}
	m1 := sum_pow(s, n, a, b - 1)
	m2 := power(s, n, b - 1)
	return add(m1, m2, n)
}

/*
Why3's `let ghost function (!_) (s : t) = filter all (in_star s)`.

In the source the closure is the inductive predicate

	inductive in_star t (a, a) =
	 | Star_0 : forall x s. in_star s (x, x)
	 | Star_s : forall x y z s. in_star s (x, y) -> mem (y, z) s -> in_star s (x, z)

and the file proves `star_spec : mem p !s <-> exists i. i >= 0 /\ mem p (s ^ i)`, of which
`power_in_star` and `star_in_power` are the two halves. Here the closure is computed instead, as the
port asked: one + x + x^2 + ... + x^n, the powers up to n, which is the same relation as in_star.
They agree because a walk of more than n edges passes the same vertex twice, and the cycle between
the two visits can be left out; odin-prover does not make that argument by itself, so the equations of
the source that need it are lemmas below.

The loop keeps `cur = s^(k-1)` and `res = one + ... + s^(k-1)`, so it ends with one + ... + s^n.
`mul(s, cur)` and not `mul(cur, s)`, because Why3's `(^)` puts the new edge at the front.
*/
/* @Verif
requires is_rel(s, n)
requires small(n)
ensures len(result) == n * n
ensures is_rel(result, n)
ensures forall i in 0..<n, j in 0..<n :: mem(result, n, i, j) == star_mem(s, n, i, j)
*/
star :: proc(s: []bool, n: int) -> []bool {
	cur := one(n)
	res := one(n)
	/* @Verif
	invariant is_rel(cur, n) && is_rel(res, n)
	invariant forall i in 0..<n, j in 0..<n :: mem(cur, n, i, j) == power_mem(s, n, k - 1, i, j)
	invariant forall i in 0..<n, j in 0..<n :: mem(res, n, i, j) == upto_mem(s, n, k - 1, i, j)
	*/
	for k in 1..=n {
		cur = mul(s, cur, n)
		res = add(res, cur, n)
	}
	return res
}

/*
The equations of module SemiRing, which its `clone export algebra.CommutativeMonoid` and its
`clone algebra.Monoid` ask of the instance, and its own axioms Mul_zero_l, Mul_zero_r, Mul_distr_l
and Mul_distr_r, with `unit_l`, `unit_r` and `assoc_mul` from module RelAlgebra's `clone Dioid`.
Its `clone int.Exponentiation` asks for the laws of the power, `x^(n+m) = x^n * x^m`,
`(x*y)^n = x^n * y^n` and `(x^n)^m = x^(n*m)`; each of those is an induction on an exponent, so
they are left out like the induction axioms of the closure below.

The source states each as an equation between two relations. A clause cannot say that two relations
are equal (a relation is a []bool here), so each of them is the same statement about one pair (i, j),
and the relations that take part in it are named: `xy` is the product `x * y` in `assoc_mul`, and
`yz` is the sum `y + z` in `mul_distr_l` and `mul_distr_r`.
*/
/* @Verif
// `unit_l : forall x. one * x = x`
unit_l :: lemma(e, x: []bool, n, i, j: Zahl) {
	requires is_rel(e, n) && is_rel(x, n) && small(n)
	requires is_one(e, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures mul_mem(e, x, n, i, j) == mem(x, n, i, j)
}

// `unit_r : forall x. x * one = x`
unit_r :: lemma(e, x: []bool, n, i, j: Zahl) {
	requires is_rel(e, n) && is_rel(x, n) && small(n)
	requires is_one(e, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures mul_mem(x, e, n, i, j) == mem(x, n, i, j)
}

// `assoc_mul : forall x y z. x * y * z = x * (y * z)`
assoc_mul :: lemma(x, y, z, xy, yz: []bool, n, i, j: Zahl) {
	requires is_rel(x, n) && is_rel(y, n) && is_rel(z, n)
	requires is_rel(xy, n) && is_rel(yz, n) && small(n)
	requires product_of(xy, x, y, n)
	requires product_of(yz, y, z, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures mul_mem(xy, z, n, i, j) ==> mul_mem(x, yz, n, i, j)
	ensures mul_mem(x, yz, n, i, j) ==> mul_mem(xy, z, n, i, j)
}

// `Idem : forall x. x + x = x`, the axiom of module Dioid
idem :: lemma(x: []bool, n, i, j: Zahl) {
	requires is_rel(x, n) && small(n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures union_mem(x, x, n, i, j) == mem(x, n, i, j)
}

// `Mul_zero_l : forall x. zero * x = zero`, an axiom of module SemiRing
mul_zero_l :: lemma(z, x: []bool, n, i, j: Zahl) {
	requires is_rel(z, n) && is_rel(x, n) && small(n)
	requires is_zero(z, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures !mul_mem(z, x, n, i, j)
}

// `Mul_zero_r : forall x. x * zero = zero`
mul_zero_r :: lemma(x, z: []bool, n, i, j: Zahl) {
	requires is_rel(x, n) && is_rel(z, n) && small(n)
	requires is_zero(z, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures !mul_mem(x, z, n, i, j)
}

// `Mul_distr_l : forall x y z. x * (y + z) = x * y + x * z`
mul_distr_l :: lemma(x, y, z, yz: []bool, n, i, j: Zahl) {
	requires is_rel(x, n) && is_rel(y, n) && is_rel(z, n) && is_rel(yz, n) && small(n)
	requires sum_of(yz, y, z, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures mul_mem(x, y, n, i, j) ==> mul_mem(x, yz, n, i, j)
	ensures mul_mem(x, z, n, i, j) ==> mul_mem(x, yz, n, i, j)
	ensures mul_mem(x, yz, n, i, j) ==> (mul_mem(x, y, n, i, j) || mul_mem(x, z, n, i, j))
}

// `Mul_distr_r : forall x y z. (y + z) * x = y * x + z * x`
mul_distr_r :: lemma(x, y, z, yz: []bool, n, i, j: Zahl) {
	requires is_rel(x, n) && is_rel(y, n) && is_rel(z, n) && is_rel(yz, n) && small(n)
	requires sum_of(yz, y, z, n)
	requires 0 <= i && i < n && 0 <= j && j < n
	ensures mul_mem(y, x, n, i, j) ==> mul_mem(yz, x, n, i, j)
	ensures mul_mem(z, x, n, i, j) ==> mul_mem(yz, x, n, i, j)
	ensures mul_mem(yz, x, n, i, j) ==> (mul_mem(y, x, n, i, j) || mul_mem(z, x, n, i, j))
}
*/

/*
Four of the lemmas of module Dioid, about its order: `le_refl`, `le_trans`, `zero_le` and `le_add`.

The other six of that module (`le_antisym`, `le_compat_add`, `le_add_le`, `add_le`,
`le_compat_add_left`, `le_compat_add_right`) say nothing about the closure this port is about and
need nothing these four do not, so they are left out. `le_antisym` is the one odin-prover could not say
at all, even if it were wanted: `x <= y -> y <= x -> x = y` is an equation between two relations,
and here two relations agree exactly when they agree on every pair, which is what `le` both ways
already says.
*/
/* @Verif
// `le_refl : forall x. x <= x`
le_refl :: lemma(x: []bool, n: Zahl) {
	requires is_rel(x, n) && small(n)
	ensures le(x, x, n)
}

// `le_trans : forall x y z. x <= y -> y <= z -> x <= z`
le_trans :: lemma(x, y, z: []bool, n: Zahl) {
	requires is_rel(x, n) && is_rel(y, n) && is_rel(z, n) && small(n)
	requires le(x, y, n) && le(y, z, n)
	ensures le(x, z, n)
}

// `zero_le : forall x. zero <= x`
zero_le :: lemma(z, x: []bool, n: Zahl) {
	requires is_rel(z, n) && is_rel(x, n) && small(n)
	requires is_zero(z, n)
	ensures le(z, x, n)
}

// `le_add : forall x y. x <= x + y`, with `r` the value of `x + y`
le_add :: lemma(x, y, r: []bool, n: Zahl) {
	requires is_rel(x, n) && is_rel(y, n) && is_rel(r, n) && small(n)
	requires sum_of(r, x, y, n)
	ensures le(x, r, n)
}
*/

/*
Module KleeneAlgebra: `function (!_) t : t`, and the axioms that fix it.

	axiom Star_unfold_left  : forall x. one + x * !x <= !x
	axiom Star_unfold_right : forall x. one + !x * x <= !x
	axiom Star_induct_left  : forall x y z. z + x * y <= y -> !x * z <= y
	axiom Star_induct_right : forall x y z. z + y * x <= y -> z * !x <= y

That is what the closure satisfies, and over the relations of this port all four of them are true.
A relation is a []bool here, so `... <= !x` becomes `le` of the two relations, and the product and
the closure that each of them mentions are named by `product_of` and `star_of`.

The two unfolding axioms are stated below, and the half of each that says `one <= !x` is proved.
The half that says `x * !x <= !x` is not: `x * !x` is `x^1 + ... + x^(n+1)`, the closure only has
the powers up to `x^n`, and what takes the last one back into it is exactly the pigeonhole argument
that `star` is built on, which odin-prover does not make by itself.

The two induction axioms are not stated: `z + x * y <= y -> !x * z <= y` is the least fixed point
of the closure, and a proof of it is an induction on the length of the walk that `star_mem` sums
over. odin-prover's induction works on a number that its goal counts down, not on the length hidden
inside an `exists` in a hypothesis. The module's other lemmas (`star_mul_star`, `star_star`,
`star_le`, `le_star_left_right`, `le_star_right_left`, `slide_left`, `slide_right`, and
`sum_pow_left`, `mul_sum_pow`, `sum_pow_le_star`, `Conway_equality` about `sum_pow`) are proofs of
the same shape and are left out for the same reason. `mul_var_le_star` and `var_mul_le_star` are
the two halves `x * !x <= !x` and `!x * x <= !x` that the two unfolding axioms below already say.
*/
/* @Verif
// `one_le_star : forall x. one <= !x`
one_le_star :: lemma(x, st, e: []bool, n: Zahl) {
	requires is_rel(x, n) && is_rel(st, n) && is_rel(e, n) && small(n)
	requires is_one(e, n)
	requires star_of(st, x, n)
	ensures le(e, st, n)
}

// `power_le_star : forall i x. i >= 0 -> x ^ i <= !x`, with the `k <= n` that a closure made of the
// powers up to n needs
power_le_star :: lemma(x, st, p: []bool, n, k: Zahl) {
	requires is_rel(x, n) && is_rel(st, n) && is_rel(p, n) && small(n)
	requires star_of(st, x, n)
	requires power_of(p, x, n, k)
	requires 0 <= k && k <= n
	ensures le(p, st, n)
}

// `Star_unfold_left : forall x. one + x * !x <= !x`, with `xs` the value of `x * !x`
star_unfold_left :: lemma(x, st, e, xs: []bool, n: Zahl) {
	requires is_rel(x, n) && is_rel(st, n) && is_rel(e, n) && is_rel(xs, n) && small(n)
	requires is_one(e, n)
	requires star_of(st, x, n)
	requires product_of(xs, x, st, n)
	ensures le(e, st, n)
	ensures le(xs, st, n)
}

// `Star_unfold_right : forall x. one + !x * x <= !x`, with `xs` the value of `!x * x`
star_unfold_right :: lemma(x, st, e, xs: []bool, n: Zahl) {
	requires is_rel(x, n) && is_rel(st, n) && is_rel(e, n) && is_rel(xs, n) && small(n)
	requires is_one(e, n)
	requires star_of(st, x, n)
	requires product_of(xs, st, x, n)
	ensures le(e, st, n)
	ensures le(xs, st, n)
}
*/
