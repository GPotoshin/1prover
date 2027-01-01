package toy_compiler

// Toy compiler (Why3 gallery, examples/toy_compiler.mlw): compile an expression tree to code for a stack machine, and prove
// that the machine computes the same value.
//
// Why3's `type expr = Cte int | Plus expr expr | Minus expr expr | Mult expr expr` and `type asm = Push int | Add | Sub | Mul`
// are tagged values; 1prover has no variant type, so each is a tag field plus the fields only that tag uses. `code` is a list,
// as in the original, and `compile` carries the code that runs *after* this expression, which is how `++` is avoided:
//     compile e ++ r   is   compile(e, r)
//
// The original's lemma
//     soundness_gen e s r: compute s (compile e ++ r) = compute (Cons (eval_expr e) s) r
// is `soundness_gen` below; `soundness` follows from it with r = Nil.

// 1prover has no enum members inside a pred ("'Cte' isn't known here"), so the tags are plain numbers: 0 Cte, 1 Plus,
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
size_e :: func(e: ^Expr) -> Nat { 0 if e == nil else (1 if e.op == 0 else 1 + size_e(e.left) + size_e(e.right)) }
size_c :: func(c: ^Asm) -> Nat { 0 if c == nil else 1 + size_c(c.next) }

// `is_expr e`: a Cte leaf, or a binary node whose two children are expressions
is_expr :: pred(e: ^Expr) -> bool {
	e != nil && 0 <= e.op && e.op <= 3 &&
	((e.op == 0 && e.left == nil && e.right == nil) || (e.op != 0 && is_expr(e.left) && is_expr(e.right)))
}

// `eval_expr e`
apply_op :: func(op, x, y: int) -> int {
	x + y if op == 1 else x - y if op == 2 else x * y
}

eval_expr :: func(e: ^Expr) -> int {
	decreases size_e(e)
	0 if e == nil else e.value if e.op == 0 else apply_op(e.op, eval_expr(e.left), eval_expr(e.right))
}

cons_asm :: func(op: int, v: int, r: ^Asm) -> ^Asm { &Asm{op, v, r} }
cons_stack :: func(x: int, s: ^Stack) -> ^Stack { &Stack{x, s} }

// `compile e ++ r`, as a recursion on e that never builds the `++`
compile :: func(e: ^Expr, r: ^Asm) -> ^Asm {
	decreases size_e(e)
	r if e == nil else cons_asm(0, e.value, r) if e.op == 0
	else compile(e.left, compile(e.right, cons_asm(e.op, 0, r)))
}

// the two helpers the machine needs: the top of the stack, and the stack without it
top_of :: func(s: ^Stack) -> int { s.value if s != nil else 0 }
tail_of :: func(s: ^Stack) -> ^Stack { s.next if s != nil else nil }

// `compute s a`. Add, Sub and Mul take n1 on top and n2 below it and push n2 op n1, which is the original's
// `Cons (n2+n1) s`, `Cons (n2-n1) s`, `Cons (n2*n1) s`.
compute :: func(s: ^Stack, a: ^Asm) -> ^Stack {
	decreases size_c(a)
	s if a == nil
	else compute(cons_stack(a.value, s), a.next) if a.op == 0
	else compute(cons_stack(apply_op(a.op, top_of(tail_of(s)), top_of(s)), tail_of(tail_of(s))), a.next)
}

// Every binary instruction must find two operands on the stack.
safe :: pred(s: ^Stack, a: ^Asm) -> bool {
	decreases size_c(a)
	a == nil || (safe(cons_stack(a.value, s), a.next) if a.op == 0 else
		s != nil && s.next != nil && 1 <= a.op && a.op <= 3 &&
		safe(cons_stack(apply_op(a.op, s.next.value, s.value), s.next.next), a.next))
}

bounded :: lemma(e: ^Expr) {
	requires is_expr(e)
	decreases size_e(e)
	ensures min(int) <= eval_expr(e) && eval_expr(e) <= max(int)
}

binary :: lemma(op, x, y: int, s: ^Stack, r: ^Asm) {
	requires 1 <= op && op <= 3
	ensures compute(cons_stack(y, cons_stack(x, s)), cons_asm(op, 0, r)) == compute(cons_stack(apply_op(op, x, y), s), r)
	ensures safe(cons_stack(apply_op(op, x, y), s), r) ==> safe(cons_stack(y, cons_stack(x, s)), cons_asm(op, 0, r))
}

// the original's `let rec lemma soundness_gen (e) (s) (r) variant { e }`
constant :: lemma(e: ^Expr, s: ^Stack, r: ^Asm) {
	requires is_expr(e) && e.op == 0
	ensures safe(cons_stack(eval_expr(e), s), r) ==> safe(s, compile(e, r))
	ensures compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e), s), r)
}

expression :: lemma(e: ^Expr, s: ^Stack, r: ^Asm) {
	requires is_expr(e) && e.op != 0
	ensures 1 <= e.op && e.op <= 3
	ensures eval_expr(e) == apply_op(e.op, eval_expr(e.left), eval_expr(e.right))
	ensures compile(e,r) == compile(e.left, compile(e.right, cons_asm(e.op, 0, r)))
}

soundness_gen :: lemma(e: ^Expr, s: ^Stack, r: ^Asm) {
	requires is_expr(e)
	decreases size_e(e)
	assert e.op != 0 ==> is_expr(e.left) && is_expr(e.right) && size_e(e.left) < size_e(e) && size_e(e.right) < size_e(e)
	use constant(e, s, r)
	use expression(e, s, r)
	use soundness_gen(e.left, s, compile(e.right, cons_asm(e.op, 0, r)))
	use soundness_gen(e.right, cons_stack(eval_expr(e.left), s), cons_asm(e.op, 0, r))
	use bounded(e.left)
	use bounded(e.right)
	assert e.op != 0 ==> 1 <= e.op && e.op <= 3
	assert e.op != 0 ==> eval_expr(e) == apply_op(e.op, eval_expr(e.left), eval_expr(e.right))
	use binary(e.op, eval_expr(e.left), eval_expr(e.right), s, r)
	assert e.op != 0 ==> compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e.left), s), compile(e.right, cons_asm(e.op, 0, r)))
	assert e.op != 0 ==> compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e.right), cons_stack(eval_expr(e.left), s)), cons_asm(e.op, 0, r))
	assert e.op != 0 && safe(cons_stack(eval_expr(e), s), r) ==> safe(cons_stack(eval_expr(e.right), cons_stack(eval_expr(e.left), s)), cons_asm(e.op, 0, r))
	assert e.op != 0 && safe(cons_stack(eval_expr(e), s), r) ==> safe(cons_stack(eval_expr(e.left), s), compile(e.right, cons_asm(e.op, 0, r)))
	ensures safe(cons_stack(eval_expr(e), s), r) ==> safe(s, compile(e, r))
	ensures compute(s, compile(e, r)) == compute(cons_stack(eval_expr(e), s), r)
}

// the original's `let lemma soundness (e) ensures { compute Nil (compile e) = Cons (eval_expr e) Nil }`
soundness :: lemma(e: ^Expr) {
	requires is_expr(e)
	use soundness_gen(e, nil, nil)
	ensures safe(nil, compile(e, nil))
	ensures compute(nil, compile(e, nil)) == cons_stack(eval_expr(e), nil)
}
*/

// The same compiler as a writable procedure: `compile(e, r)` above is this with the tail code as an argument, which is
// why there is no list append and no address of a local in it (1prover: "'&' on this type isn't supported").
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
	// @Verif use soundness(e)
	// the machine has consumed the code up to `a`, so the work left with `a` and what the whole code would have done agree
	/* @Verif
	invariant safe(s, a)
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
