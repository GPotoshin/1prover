package defunctionalization

/*
"Variations on the semantics of programming languages": one small language of constants and differences, written many
ways. Here are Why3's modules Expr, DirectSem and Defunctionalization -- the expressions, the evaluation function, and
the machine that reaches the same number with no recursive interpreter, by telling a continuation of its own what is
still to be done.

Why3 matches on an algebraic type and gets every number of the pattern into scope; Odin has a struct with a kind and
pointers, so the parts are read from the fields and passed around. Why3's logic function eval_0 is a pred here -- the
same name as every clause of the original -- and the `inductive eval_cont`, whose three rules say what a continuation
does, is the recursion that they describe.
*/

Kind :: enum { Cte, Sub }

// A program is an expression: a constant, or the difference of two expressions.
Expr :: struct {
	kind:   Kind,
	n:      int, // for .Cte
	e1, e2: ^Expr, // for .Sub
}

cte :: proc(n: int) -> ^Expr { return new_clone(Expr{kind = .Cte, n = n}) }

sub :: proc(e1, e2: ^Expr) -> ^Expr { return new_clone(Expr{kind = .Sub, e1 = e1, e2 = e2}) }

// The programs of the original: 0, 10 - 6, and three more.
p0 :: proc() -> ^Expr { return cte(0) }

p1 :: proc() -> ^Expr { return sub(cte(10), cte(6)) }

p2 :: proc() -> ^Expr { return sub(sub(cte(10), cte(6)), sub(cte(7), cte(2))) }

p3 :: proc() -> ^Expr { return sub(sub(cte(7), cte(2)), sub(cte(10), cte(6))) }

p4 :: proc() -> ^Expr { return sub(cte(10), sub(cte(2), cte(3))) }

/* @Verif
// The expressions that are really built: a difference needs both of its parts.
is_expr :: pred(e: ^Expr) -> bool {
	e != nil && (e.kind == .Cte || (e.kind == .Sub && is_expr(e.e1) && is_expr(e.e2)))
}

// How many nodes an expression has, from the two equations of size_e. Why3's cont and expr are built by a type and are
// therefore never nil; Odin's pointers can be, so nil has no node here and the sizes stay total.
size_e :: pred(e: ^Expr) -> Nat { 0 if e == nil else 1 if e.kind == .Cte else 3 + size_e(e.e1) + size_e(e.e2) }

// The direct semantics: a constant is its number, a difference is the difference of what the two parts give.
eval_0 :: pred(e: ^Expr) -> Zahl { e.n if e.kind == .Cte else eval_0(e.e1) - eval_0(e.e2) }

// Why3's int has no bounds and Odin's has, so every number of the expression, and every difference of two of them, has
// to stay inside -limit..limit: twice that is still an int, so no subtraction overflows. Nothing of the original
// belongs to this -- it is what a bounded int needs.
fits :: pred(e: ^Expr, limit: Zahl) -> bool {
	e != nil && -limit <= eval_0(e) && eval_0(e) <= limit && (e.kind == .Sub ==> fits(e.e1, limit) && fits(e.e2, limit))
}

// The lemma of the original says at least 1; with nil for the empty expression it is at least 0 here.
size_e_pos :: lemma(e: ^Expr) { ensures size_e(e) >= 0 }
*/

// The evaluation function itself, which Why3 leaves in the logic part of the language: Odin needs a procedure to run it,
// and eval_0 is already the name of the pred, so this one is called eval_direct.
// @Verif requires is_expr(e) && fits(e, max(int) / 4)
// @Verif ensures result == eval_0(e)
eval_direct :: proc(e: ^Expr) -> int {
	if e.kind == .Cte do return e.n
	return eval_direct(e.e1) - eval_direct(e.e2)
}

// @Verif requires is_expr(p) && fits(p, max(int) / 4)
// @Verif ensures result == eval_0(p)
interpret_0 :: proc(p: ^Expr) -> int { return eval_direct(p) }

Cont_Kind :: enum { A1, A2, I }

// The continuation as a value: A1 e2 k still has to evaluate e2, A2 v1 k has v1 and is waiting for the second number, I
// is the end of the program. `n` is the number that A2 keeps, `k` what is left to be done after it.
Cont :: struct {
	kind: Cont_Kind,
	e2:   ^Expr, // for .A1
	n:    int, // for .A2
	k:    ^Cont, // for .A1 and .A2
}

// @Verif ensures result == &Cont{.A1, e2, 0, k}
a1 :: proc(e2: ^Expr, k: ^Cont) -> ^Cont { return new_clone(Cont{kind = .A1, e2 = e2, k = k}) }

// @Verif ensures result == &Cont{.A2, nil, v, k}
a2 :: proc(v: int, k: ^Cont) -> ^Cont { return new_clone(Cont{kind = .A2, n = v, k = k}) }

/* @Verif
// How many nodes a continuation has, with size_e for the expression that it still has to evaluate: the variant that
// says the two functions of the machine go down.
size_c :: pred(c: ^Cont) -> Nat {
	0 if c == nil else 0 if c.kind == .I else 1 + size_c(c.k) if c.kind == .A2 else 2 + size_e(c.e2) + size_c(c.k)
}

// What a continuation does with the number that comes in, from the three rules of the inductive eval_cont. The rules a1
// and a2 of Why3 say that A1 evaluates its right part in an A2 that keeps the number that came in, and that an A2
// subtracts what it kept; one level later that is the subtraction below, which is what makes this recursion one on a
// field of the continuation.
eval_cont :: pred(c: ^Cont, v: int) -> Zahl {
	v if c.kind == .I else eval_cont(c.k, c.n - v) if c.kind == .A2 else eval_cont(c.k, v - eval_0(c.e2))
}

// A continuation that the machine built, with the number that has just come in: every number in it, every one that the
// expressions still to be evaluated give, and every one that comes after them, stays inside -limit..limit, so that a
// subtraction of two of them cannot overflow.
is_cont :: pred(c: ^Cont, v: int, limit: Zahl) -> bool {
	c != nil && -limit <= v && v <= limit && (c.kind == .I ||
		(c.kind == .A2 && -limit <= c.n && c.n <= limit && is_cont(c.k, c.n - v, limit)) ||
		(c.kind == .A1 && is_expr(c.e2) && fits(c.e2, limit) && is_cont(c.k, v - eval_0(c.e2), limit)))
}

size_c_pos :: lemma(c: ^Cont) { ensures size_c(c) >= 0 }
*/

// The machine: two functions that call each other, and the continuation is what a recursive interpreter would keep on
// its own stack. Both go down by size_c, as the variants of the original say.
// @Verif requires is_cont(c, v, max(int) / 4)
// @Verif ensures eval_cont(c, v) == result
// @Verif decreases size_c(c)
continue_2 :: proc(c: ^Cont, v: int) -> int {
	if c.kind == .A1 do return eval_2(c.e2, a2(v, c.k))
	if c.kind == .A2 do return continue_2(c.k, c.n - v)
	return v
}

// @Verif requires is_expr(e) && fits(e, max(int) / 4) && is_cont(c, eval_0(e), max(int) / 4)
// @Verif ensures eval_cont(c, eval_0(e)) == result
// @Verif decreases size_c(c) + size_e(e)
eval_2 :: proc(e: ^Expr, c: ^Cont) -> int {
	if e.kind == .Cte do return continue_2(c, e.n)
	return eval_2(e.e1, a1(e.e2, c))
}

// @Verif requires is_expr(p) && fits(p, max(int) / 4)
// @Verif ensures result == eval_0(p)
interpret_2 :: proc(p: ^Expr) -> int { return eval_2(p, new_clone(Cont{kind = .I})) }
