package symbolic

import "core:fmt"
import "../../../z3"

// Can the constraint have a solution? With 64-bit numbers, because that is what the programs calculate with.
// It says true if Z3 doesn't know.
has_solution :: proc(c: ^Constraint) -> bool {
	config := z3.mk_config()
	z3.set_param_value(config, "timeout", "1000")
	ctx := z3.mk_context(config)
	z3.del_config(config)
	defer z3.del_context(ctx)
	solver := z3.mk_solver(ctx)
	z3.solver_inc_ref(ctx, solver)
	defer z3.solver_dec_ref(ctx, solver)
	z3.solver_assert(ctx, solver, formula_of(ctx, c))
	return z3.solver_check(ctx, solver) != .L_FALSE
}

formula_of :: proc(ctx: ^z3.Context, c: ^Constraint) -> ^z3.Ast {
	if c == nil do return z3.mk_false(ctx)
	switch c.kind {
	case .True:      return z3.mk_true(ctx)
	case .False:     return z3.mk_false(ctx)
	case .Equal:     return z3.mk_eq(ctx, number_of(ctx, c.a), number_of(ctx, c.b))
	case .Not_Equal: return z3.mk_not(ctx, z3.mk_eq(ctx, number_of(ctx, c.a), number_of(ctx, c.b)))
	case .And:
		parts := [2]^z3.Ast{formula_of(ctx, c.left), formula_of(ctx, c.right)}
		return z3.mk_and(ctx, 2, &parts[0])
	case .Exists:    return formula_of(ctx, c.left)
	}
	return z3.mk_true(ctx)
}

number_of :: proc(ctx: ^z3.Context, e: ^Symbolic) -> ^z3.Ast {
	sort := z3.mk_bv_sort(ctx, 64)
	if e == nil do return z3.mk_int64(ctx, 0, sort)
	switch e.kind {
	case .Literal:  return z3.mk_int64(ctx, i64(e.value), sort)
	case .Variable: return z3.mk_const(ctx, z3.mk_string_symbol(ctx, fmt.ctprintf("v%d", e.variable)), sort)
	case .Minus:    return z3.mk_bvsub(ctx, number_of(ctx, e.left), number_of(ctx, e.right))
	}
	return nil
}
