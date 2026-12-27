package toy_compiler

// Toy compiler (Why3 gallery, examples/toy_compiler.mlw): compile an expression tree to code for a stack machine, and prove
// that the machine computes the same value.
//
// Why3's `type expr = Cte int | Plus expr expr | Minus expr expr | Mult expr expr` and `type asm = Push int | Add | Sub | Mul`
// are tagged values; odin-prover has no variant type, so each is a tag field plus the fields only that tag uses. `code` is a list,
// as in the original, and `compile` carries the code that runs *after* this expression, which is how `++` is avoided:
//     compile e ++ r   is   compile(e, r)
//
// The original's lemma
//     soundness_gen e s r: compute s (compile e ++ r) = compute (Cons (eval_expr e) s) r
// is `soundness_gen` below; `soundness` follows from it with r = Nil.

// odin-prover has no enum members inside a pred ("'Cte' isn't known here"), so the tags are plain numbers: 0 Cte, 1 Plus,
// 2 Minus, 3 Mult for an expression, and 0 Push, 1 Add, 2 Sub, 3 Mul for an instruction. The names are for the Odin code.
CTE, PLUS, MINUS, MULT :: 0, 1, 2, 3
PUSH, ADD, SUB, MUL :: 0, 1, 2, 3

Expr :: struct {
	op:    int,
	value: int, // the number of a Cte
	left:  ^Expr,
	right: ^Expr,
}

Asm :: struct {
	op:    int,
	value: int, // the number pushed by a Push
	next:  ^Asm,
}

Stack :: struct {
	value: int,
	next:  ^Stack,
}

/* @Verif
size_e :: pred(e: ^Expr) -> Nat { 0 if e == nil else (1 if e.op == 0 else 1 + size_e(e.left) + size_e(e.right)) }
size_c :: pred(c: ^Asm) -> Nat { 0 if c == nil else 1 + size_c(c.next) }

// `is_expr e`: a Cte leaf, or a binary node whose two children are expressions
is_expr :: pred(e: ^Expr) -> bool {
	e != nil && 0 <= e.op && e.op <= 3 &&
	((e.op == 0 && e.left == nil && e.right == nil) || (e.op != 0 && is_expr(e.left) && is_expr(e.right)))
}

// `eval_expr e`
eval_expr :: pred(e: ^Expr) -> int {
	decreases size_e(e)
	e.value if e.op == 0
	else eval_expr(e.left) + eval_expr(e.right) if e.op == 1
	else eval_expr(e.left) - eval_expr(e.right) if e.op == 2
	else eval_expr(e.left) * eval_expr(e.right)
}

cons_asm :: pred(op: int, v: int, r: ^Asm) -> ^Asm { &Asm{op, v, r} }
cons_stack :: pred(x: int, s: ^Stack) -> ^Stack { &Stack{x, s} }

// `compile e ++ r`, as a recursion on e that never builds the `++`
compile :: pred(e: ^Expr, r: ^Asm) -> ^Asm {
	decreases size_e(e)
	cons_asm(0, e.value, r) if e.op == 0
	else compile(e.left, compile(e.right, cons_asm(1, 0, r))) if e.op == 1
	else compile(e.left, compile(e.right, cons_asm(2, 0, r))) if e.op == 2
	else compile(e.left, compile(e.right, cons_asm(3, 0, r)))
}

// the two helpers the machine needs: the top of the stack, and the stack without it
top_of :: pred(s: ^Stack) -> int { s.value if s != nil else 0 }
tail_of :: pred(s: ^Stack) -> ^Stack { s.next if s != nil else nil }

// `compute s a`. Add, Sub and Mul take n1 on top and n2 below it and push n2 op n1, which is the original's
// `Cons (n2+n1) s`, `Cons (n2-n1) s`, `Cons (n2*n1) s`.
compute :: pred(s: ^Stack, a: ^Asm) -> ^Stack {
	decreases size_c(a)
	s if a == nil
	else compute(cons_stack(a.value, s), a.next) if a.op == 0
	else compute(cons_stack(top_of(tail_of(s)) + top_of(s), tail_of(tail_of(s))), a.next) if a.op == 1
	else compute(cons_stack(top_of(tail_of(s)) - top_of(s), tail_of(tail_of(s))), a.next) if a.op == 2
	else compute(cons_stack(top_of(tail_of(s)) * top_of(s), tail_of(tail_of(s))), a.next)
}

// the original's `let rec lemma soundness_gen (e) (s) (r) variant { e }`
soundness_gen :: lemma(e: ^Expr, s: ^Stack, r: ^Asm) {
	requires is_expr(e)
	ensures compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e), s), r)
}

// the original's `let lemma soundness (e) ensures { compute Nil (compile e) = Cons (eval_expr e) Nil }`
soundness :: lemma(e: ^Expr) {
	requires is_expr(e)
	ensures compute(nil, compile(e, nil)) == cons_stack(eval_expr(e), nil)
}
*/

// The same compiler as a writable procedure: `compile(e, r)` above is this with the tail code as an argument, which is
// why there is no list append and no address of a local in it (odin-prover: "'&' on this type isn't supported").
// @Verif requires is_expr(e)
// @Verif ensures result == compile(e, r)
compile_to :: proc(e: ^Expr, r: ^Asm) -> ^Asm {
	switch e.op {
	case CTE:
		return new_clone(Asm{PUSH, e.value, r})
	case PLUS, MINUS, MULT:
		op := ADD
		if e.op == MINUS do op = SUB
		if e.op == MULT do op = MUL
		return compile_to(e.left, compile_to(e.right, new_clone(Asm{op, 0, r})))
	}
	return r
}

// @Verif requires is_expr(e)
// @Verif ensures result == compile(e, nil)
compile_code :: proc(e: ^Expr) -> ^Asm {
	return compile_to(e, nil)
}

// @Verif requires is_expr(e)
// @Verif ensures result == compute(nil, compile(e, nil))
run :: proc(e: ^Expr) -> ^Stack {
	s: ^Stack = nil
	a := compile_code(e)
	// the machine has consumed the code up to `a`, so the work left with `a` and what the whole code would have done agree
	/* @Verif
	invariant compute(s, a) == compute(nil, compile(e, nil))
	decreases size_c(a)
	*/
	for a != nil {
		if a.op == PUSH {
			s = new_clone(Stack{a.value, s})
		} else {
			n1, n2 := s.value, s.next.value
			v := n2 + n1
			if a.op == SUB do v = n2 - n1
			if a.op == MUL do v = n2 * n1
			s = new_clone(Stack{v, s.next.next})
		}
		a = a.next
	}
	return s
}

// the value of the expression, which is what `eval_expr` is
// @Verif requires is_expr(e)
// @Verif ensures result == eval_expr(e)
evaluate :: proc(e: ^Expr) -> int {
	switch e.op {
	case CTE:
		return e.value
	case PLUS:
		return evaluate(e.left) + evaluate(e.right)
	case MINUS:
		return evaluate(e.left) - evaluate(e.right)
	case MULT:
		return evaluate(e.left) * evaluate(e.right)
	}
	return 0
}
