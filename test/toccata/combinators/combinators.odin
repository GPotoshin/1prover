package combinators

/*
Problem 2 of the VSTTE 2012 competition: terms of S, K and applications, with

	K v1 v2     becomes v1
	S v1 v2 v3  becomes (v1 v3) (v2 v3)

where v1, v2 and v3 are values, and in an application the left side is calculated first.
*/

Kind :: enum { S, K, Apply }

Term :: struct {
	kind: Kind,
	f, x: ^Term,
}

apply :: proc(f, x: ^Term) -> ^Term { return new_clone(Term{.Apply, f, x}) }

/* @Verif
is_term :: pred(t: ^Term) -> bool { t != nil && (t.kind == .Apply ==> is_term(t.f) && is_term(t.x)) }

// S, K, S v, K v and S v1 v2
is_value :: pred(t: ^Term) -> bool {
	t != nil && (t.kind != .Apply || is_value(t.f) && is_value(t.x) && (t.f.kind != .Apply || t.f.f.kind == .S))
}
is_redex :: pred(t: ^Term) -> bool { t != nil && t.kind == .Apply && is_value(t.f) && is_value(t.x) && !is_value(t) }
contracted :: func(t: ^Term) -> ^Term {
	t.f.x if t.f.f.kind == .K else &Term{.Apply, &Term{.Apply, t.f.f.x, t.x}, &Term{.Apply, t.f.x, t.x}}
}

becomes :: pred(a, b: ^Term) -> bool {
	is_redex(a) && b == contracted(a) || a != nil && b != nil && a.kind == .Apply && b.kind == .Apply &&
		(a.x == b.x && becomes(a.f, b.f) || a.f == b.f && is_value(a.f) && becomes(a.x, b.x))
}
reaches :: pred(a, b: ^Term) -> bool { a == b || exists c: ^Term :: becomes(a, c) && reaches(c, b) }

reaches_over :: lemma(a, b, c, d: ^Term) { requires reaches(a, b) && becomes(b, c) && reaches(c, d) ensures reaches(a, d) }
reaches_on_the_left :: lemma(a, b, x: ^Term) { requires reaches(a, b) ensures reaches(&Term{.Apply, a, x}, &Term{.Apply, b, x}) }
reaches_on_the_right :: lemma(f, a, b: ^Term) { requires is_value(f) && reaches(a, b) ensures reaches(&Term{.Apply, f, a}, &Term{.Apply, f, b}) }
reaches_on_both_sides :: lemma(a, f, b, x: ^Term) { requires reaches(a, f) && is_value(f) && reaches(b, x) ensures reaches(&Term{.Apply, a, b}, &Term{.Apply, f, x}) }
values_stay :: lemma(t, next: ^Term) { requires becomes(t, next) ensures !is_value(t) }
*/

// Not every term has a value: S (S K K) (S K K) (S (S K K) (S K K)) becomes itself.
// @Verif requires is_term(t)
// @Verif ensures is_term(result) && is_value(result) && reaches(t, result)
value_of :: proc(t: ^Term) -> ^Term {
	if t.kind != .Apply do return t
	f := value_of(t.f)
	x := value_of(t.x)
	both := apply(f, x)
	// @Verif assert reaches(t, both) && (is_value(both) || becomes(both, contracted(both)))
	switch {
	case f.kind != .Apply || f.f.kind == .S: return both
	case f.f.kind == .K:                     return f.x
	}
	return value_of(apply(apply(f.f.x, x), apply(f.x, x)))
}

// @Verif requires is_term(t)
// @Verif ensures becomes(t, next) if ok else is_value(t)
one_step :: proc(t: ^Term) -> (next: ^Term, ok: bool) {
	if t.kind != .Apply do return nil, false
	if f, has_step := one_step(t.f); has_step do return apply(f, t.x), true
	if x, has_step := one_step(t.x); has_step do return apply(t.f, x), true
	if t.f.kind != .Apply || t.f.f.kind == .S do return nil, false
	if t.f.f.kind == .K do return t.f.x, true
	return apply(apply(t.f.f.x, t.x), apply(t.f.x, t.x)), true
}

// A term is a value if and only if nothing more can be done.
// @Verif requires is_term(t)
// @Verif ensures result == is_value(t) && result == !(exists next: ^Term :: becomes(t, next))
is_finished :: proc(t: ^Term) -> bool {
	_, has_step := one_step(t)
	return !has_step
}

// A term of nothing but K always has a value.
// @Verif only_K :: pred(t: ^Term) -> bool { t != nil && (only_K(t.f) && only_K(t.x) if t.kind == .Apply else t.kind == .K) }

// @Verif requires only_K(t)
// @Verif ensures only_K(result) && is_value(result) && reaches(t, result)
value_of_Ks :: proc(t: ^Term) -> ^Term {
	if t.kind != .Apply do return t
	f := value_of_Ks(t.f)
	x := value_of_Ks(t.x)
	both := apply(f, x)
	// @Verif assert reaches(t, both) && (is_value(both) || becomes(both, contracted(both)))
	return both if f.kind != .Apply else f.x
}

/* @Verif
// K, K K, K K K, ...
row :: func(n: Zahl) -> ^Term { &Term{.K, nil, nil} if n <= 0 else &Term{.Apply, row(n - 1), &Term{.K, nil, nil}} }
two_less :: lemma(n: Zahl) { requires n >= 2 ensures reaches(row(n), row(n - 2)) }
rows_become_K_or_K_K :: lemma(n: Nat) { ensures reaches(row(2 * n), row(0)) && reaches(row(2 * n + 1), row(1)) }
*/
