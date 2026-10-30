package z3

import "core:c"

foreign import z3 {
    "libz3.a",
}

Config	:: distinct struct{}
Context :: distinct struct{}
Solver	:: distinct struct{}
Ast		:: distinct struct{}
Sort	:: distinct struct{}
Symbol	:: distinct struct{}


/**
   \brief Lifted Boolean type: \c false, \c undefined, \c true.
*/
LBool :: enum c.int {
    L_FALSE = -1,
    L_UNDEF,
    L_TRUE
}


foreign z3 {
	@(link_name="Z3_mk_config") mk_config :: proc "c" () -> ^Config ---
	@(link_name="Z3_del_config") del_config :: proc "c" (conf: ^Config) ---

	@(link_name="Z3_mk_context") mk_context :: proc "c" (conf: ^Config) -> ^Context ---
	@(link_name="Z3_del_context") del_context :: proc "c" (ctx: ^Context) ---

	/**
		\brief Create a new solver. This solver is a "combined solver" (see
		combined_solver module) that internally uses a non-incremental (solver1) and an
		incremental solver (solver2). This combined solver changes its behaviour based
		on how it is used and how its parameters are set.

		If the solver is used in a non incremental way (i.e. no calls to
		#Z3_solver_push() or #Z3_solver_pop(), and no calls to
		#Z3_solver_assert() or #Z3_solver_assert_and_track() after checking
		satisfiability without an intervening #Z3_solver_reset()) then solver1
		will be used. This solver will apply Z3's "default" tactic.

		The "default" tactic will attempt to probe the logic used by the
		assertions and will apply a specialized tactic if one is supported.
		Otherwise the general `(and-then simplify smt)` tactic will be used.

		If the solver is used in an incremental way then the combined solver
		will switch to using solver2 (which behaves similarly to the general
		"smt" tactic).

		Note however it is possible to set the `solver2_timeout`,
		`solver2_unknown`, and `ignore_solver1` parameters of the combined
		solver to change its behaviour.

		The function #Z3_solver_get_model retrieves a model if the
		assertions is satisfiable (i.e., the result is \c
		Z3_L_TRUE) and model construction is enabled.
		The function #Z3_solver_get_model can also be used even
		if the result is \c Z3_L_UNDEF, but the returned model
		is not guaranteed to satisfy quantified assertions.

		\remark User must use #Z3_solver_inc_ref and #Z3_solver_dec_ref to manage solver objects.
		Even if the context was created using #Z3_mk_context instead of #Z3_mk_context_rc.

		\sa Z3_mk_simple_solver
		\sa Z3_mk_solver_for_logic
		\sa Z3_mk_solver_from_tactic
	*/

	@(link_name="Z3_mk_solver") mk_solver :: proc "c" (ctx: ^Context) -> ^Solver ---
	@(link_name="Z3_solver_dec_ref") solver_dec_ref :: proc "c" (ctx: ^Context, solv: ^Solver) ---

    /**
       \brief Create a Z3 symbol using a C string.

       Symbols are used to name several term and type constructors.

       \sa Z3_get_symbol_string
       \sa Z3_mk_int_symbol
    */
    @(link_name="Z3_mk_string_symbol") mk_string_symbol :: proc "c" (ctx: ^Context, s: cstring) -> ^Symbol ---

	/**
       \brief Declare and create a constant.

       This function is a shorthand for:
       \code
       Z3_func_decl d = Z3_mk_func_decl(c, s, 0, 0, ty);
       Z3_ast n            = Z3_mk_app(c, d, 0, 0);
       \endcode

       \sa Z3_mk_app
       \sa Z3_mk_fresh_const
       \sa Z3_mk_func_decl
    */
    @(link_name="Z3_mk_const") mk_const :: proc "c" (ctx: ^Context, s: ^Symbol, ty: ^Sort) -> ^Ast ---

	/**
       \brief Create a numeral of an int, bit-vector, or finite-domain sort.

       This function can be used to create numerals that fit in a machine integer.
       It is slightly faster than #Z3_mk_numeral since it is not necessary to parse a string.

       \sa Z3_mk_numeral
    */
    @(link_name="Z3_mk_int") mk_int :: proc "c" (ctx: ^Context, v: c.int, ty: ^Sort) -> ^Ast ---

	/**
		Create the integer type.

		This type is not the int type found in programming languages.
		A machine integer can be represented using bit-vectors. The function
		#Z3_mk_bv_sort creates a bit-vector type.
	*/
	@(link_name="Z3_mk_int_sort") mk_int_sort :: proc "c" (ctx: ^Context) -> ^Sort ---

	/**
        \brief Create an AST node representing \ccode{not(a)}.

        The node \c a must have Boolean sort.
    */
    @(link_name="Z3_mk_not") mk_not :: proc "c" (ctx: ^Context, a: ^Ast) -> ^Ast ---

	/**
        \brief Create division predicate.

        The nodes \c t1 and \c t2 must be of integer sort.
        The predicate is true when \c t1 divides \c t2. For the predicate to be part of 
        linear integer arithmetic, the first argument \c t1 must be a non-zero integer.
	*/
	@(link_name="Z3_mk_divides") mk_divides :: proc "c" (ctx: ^Context, t1: ^Ast, t2: ^Ast) -> ^Ast ---


	/**
	   \brief Assert a constraint into the solver.

       The functions #Z3_solver_check and #Z3_solver_check_assumptions should be
       used to check whether the logical context is consistent or not.

       \sa Z3_solver_assert_and_track
       \sa Z3_solver_reset
	*/
	@(link_name="Z3_solver_assert") solver_assert :: proc "c" (ctx: ^Context, s: ^Solver, a: ^Ast) ---

	/**
       \brief Create a backtracking point.

       The solver contains a stack of assertions.

       \sa Z3_solver_get_num_scopes
       \sa Z3_solver_pop

       def_API('Z3_solver_push', VOID, (_in(CONTEXT), _in(SOLVER)))
    */
    @(link_name="Z3_solver_push") solver_push :: proc "c" (ctx: ^Context, s: ^Solver) ---


	/**
       \brief Backtrack \c n backtracking points.

       \sa Z3_solver_get_num_scopes
       \sa Z3_solver_push

       \pre n <= Z3_solver_get_num_scopes(c, s)

       def_API('Z3_solver_pop', VOID, (_in(CONTEXT), _in(SOLVER), _in(UINT)))
    */
    @(link_name="Z3_solver_pop") solver_pop :: proc "c" (ctx: ^Context, s: ^Solver, n: c.uint) ---

	    /**
       \brief Check whether the assertions in a given solver are consistent or not.

       The function #Z3_solver_get_model retrieves a model if the
       assertions is satisfiable (i.e., the result is \c
       Z3_L_TRUE) and model construction is enabled.
       Note that if the call returns \c Z3_L_UNDEF, Z3 does not
       ensure that calls to #Z3_solver_get_model succeed and any models
       produced in this case are not guaranteed to satisfy the assertions.

       The function #Z3_solver_get_proof retrieves a proof if proof
       generation was enabled when the context was created, and the
       assertions are unsatisfiable (i.e., the result is \c Z3_L_FALSE).

       \sa Z3_solver_check_assumptions

       def_API('Z3_solver_check', LBOOL, (_in(CONTEXT), _in(SOLVER)))
    */
    @(link_name="Z3_solver_check") solver_check :: proc "c" (ctx: ^Context, s: ^Solver) -> LBool ---

}
