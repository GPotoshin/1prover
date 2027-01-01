package z3

when ODIN_OS == .Windows do foreign import z3 "libz3.lib"
else do foreign import z3 "libz3.a"

Config :: distinct struct{}
Context :: distinct struct{}
Solver :: distinct struct{}
Ast :: distinct struct{}
Sort :: distinct struct{}
Symbol :: distinct struct{}
Model :: distinct struct{}
Func_Decl :: distinct struct{}
Pattern :: distinct struct{}
Constructor :: distinct struct{}
Constructor_List :: distinct struct{}
Params :: distinct struct{}
Ast_Vector :: distinct struct{}

Ast_Kind :: enum i32 { NUMERAL_AST, APP_AST, VAR_AST, QUANTIFIER_AST, SORT_AST, FUNC_DECL_AST, UNKNOWN_AST = 1000 }
LBool :: enum i32 { L_FALSE = -1, L_UNDEF, L_TRUE }

Sort_Kind :: enum i32 { UNINTERPRETED_SORT, BOOL_SORT, INT_SORT, REAL_SORT, BV_SORT, ARRAY_SORT, DATATYPE_SORT, SEQ_SORT = 11, CHAR_SORT = 13 }
Parameter_Kind :: enum i32 { INT, DOUBLE, RATIONAL, SYMBOL, SORT, AST, FUNC_DECL, INTERNAL, ZSTRING }

OP_EQ :: 0x102
OP_ITE :: 0x104
OP_AND :: 0x105
OP_OR :: 0x106
OP_IFF :: 0x107
OP_NOT :: 0x109
OP_IMPLIES :: 0x10a
OP_OEQ :: 0x10b
OP_ANUM :: 0x200
OP_LE :: 0x202
OP_GE :: 0x203
OP_LT :: 0x204
OP_GT :: 0x205
OP_ADD :: 0x206
OP_SUB :: 0x207
OP_UMINUS :: 0x208
OP_MUL :: 0x209
OP_IDIV :: 0x20b
OP_MOD :: 0x20d
OP_TO_REAL :: 0x20e
OP_STORE :: 0x300
OP_CONST_ARRAY :: 0x302
OP_SELECT :: 0x301
OP_BAND :: 0x419
OP_BOR :: 0x41a
OP_BNOT :: 0x41b
OP_BSHL :: 0x428
OP_BLSHR :: 0x429
OP_INT2BV :: 0x430
OP_SEQ_CONCAT :: 0x611
OP_DT_CONSTRUCTOR :: 0x800
OP_DT_ACCESSOR :: 0x803
OP_DT_UPDATE_FIELD :: 0x804
OP_RECURSIVE :: 0xc00e
OP_UNINTERPRETED :: 0xc00f

// The names in C begin with Z3_. Solvers, models, parameters and vectors have to be inc_ref'ed.
@(link_prefix = "Z3_", default_calling_convention = "c")
foreign z3 {
	mk_config :: proc() -> ^Config ---
	del_config :: proc(conf: ^Config) ---
	mk_context :: proc(conf: ^Config) -> ^Context ---
	del_context :: proc(ctx: ^Context) ---
	mk_solver :: proc(ctx: ^Context) -> ^Solver ---
	mk_simple_solver :: proc(ctx: ^Context) -> ^Solver --- // doesn't rewrite the formula with tactics first
	solver_dec_ref :: proc(ctx: ^Context, solv: ^Solver) ---
	mk_string_symbol :: proc(ctx: ^Context, s: cstring) -> ^Symbol ---
	mk_const :: proc(ctx: ^Context, s: ^Symbol, ty: ^Sort) -> ^Ast ---
	mk_int_sort :: proc(ctx: ^Context) -> ^Sort ---
	mk_string_sort :: proc(ctx: ^Context) -> ^Sort ---
	mk_u32string :: proc(ctx: ^Context, len: u32, chars: [^]u32) -> ^Ast ---
	is_string :: proc(ctx: ^Context, s: ^Ast) -> bool ---
	get_string_length :: proc(ctx: ^Context, s: ^Ast) -> u32 ---
	get_string_contents :: proc(ctx: ^Context, s: ^Ast, length: u32, contents: [^]u32) ---
	mk_seq_concat :: proc(ctx: ^Context, n: u32, args: [^]^Ast) -> ^Ast ---
	mk_not :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	solver_assert :: proc(ctx: ^Context, s: ^Solver, a: ^Ast) ---
	solver_check :: proc(ctx: ^Context, s: ^Solver) -> LBool ---
	set_param_value :: proc(conf: ^Config, id, value: cstring) --- // before mk_context
	solver_inc_ref :: proc(ctx: ^Context, s: ^Solver) ---
	solver_to_string :: proc(ctx: ^Context, s: ^Solver) -> cstring ---
	global_param_set :: proc(name, value: cstring) ---
	mk_bool_sort :: proc(ctx: ^Context) -> ^Sort ---
	mk_int64 :: proc(ctx: ^Context, v: i64, ty: ^Sort) -> ^Ast ---
	mk_true :: proc(ctx: ^Context) -> ^Ast ---
	mk_false :: proc(ctx: ^Context) -> ^Ast ---
	mk_eq :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast ---
	mk_ite :: proc(ctx: ^Context, cond, then, otherwise: ^Ast) -> ^Ast ---
	mk_real_sort :: proc(ctx: ^Context) -> ^Sort ---
	mk_int2real :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_sort :: proc(ctx: ^Context, ebits, sbits: u32) -> ^Sort ---
	mk_fpa_round_nearest_ties_to_even :: proc(ctx: ^Context) -> ^Ast ---
	mk_fpa_nan :: proc(ctx: ^Context, sort: ^Sort) -> ^Ast ---
	mk_fpa_abs :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_neg :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_is_zero :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_is_negative :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_is_nan :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_is_infinite :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_to_ieee_bv :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_to_fp_bv :: proc(ctx: ^Context, bits: ^Ast, sort: ^Sort) -> ^Ast ---
	mk_fpa_to_real :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_fpa_eq :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_fpa_lt :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_fpa_leq :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_fpa_add :: proc(ctx: ^Context, rm, a, b: ^Ast) -> ^Ast ---
	mk_fpa_sub :: proc(ctx: ^Context, rm, a, b: ^Ast) -> ^Ast ---
	mk_fpa_mul :: proc(ctx: ^Context, rm, a, b: ^Ast) -> ^Ast ---
	mk_fpa_div :: proc(ctx: ^Context, rm, a, b: ^Ast) -> ^Ast ---
	mk_fpa_sqrt :: proc(ctx: ^Context, rm, a: ^Ast) -> ^Ast ---
	mk_fpa_inf :: proc(ctx: ^Context, sort: ^Sort, negative: bool) -> ^Ast ---
	mk_fpa_to_fp_real :: proc(ctx: ^Context, rm, a: ^Ast, sort: ^Sort) -> ^Ast ---
	mk_fpa_to_fp_signed :: proc(ctx: ^Context, rm, a: ^Ast, sort: ^Sort) -> ^Ast ---
	mk_fpa_to_fp_unsigned :: proc(ctx: ^Context, rm, a: ^Ast, sort: ^Sort) -> ^Ast ---
	mk_fpa_to_fp_float :: proc(ctx: ^Context, rm, a: ^Ast, sort: ^Sort) -> ^Ast ---
	mk_real2int :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_unary_minus :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	get_numeral_double :: proc(ctx: ^Context, a: ^Ast) -> f64 ---
	get_numeral_decimal_string :: proc(ctx: ^Context, a: ^Ast, precision: u32) -> cstring ---
	get_ast_id :: proc(ctx: ^Context, a: ^Ast) -> u32 ---
	mk_iff :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_and :: proc(ctx: ^Context, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_or :: proc(ctx: ^Context, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_implies :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast ---
	mk_numeral :: proc(ctx: ^Context, numeral: cstring, ty: ^Sort) -> ^Ast ---
	mk_add :: proc(ctx: ^Context, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_sub :: proc(ctx: ^Context, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_mul :: proc(ctx: ^Context, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_div :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast --- // rounds so that mk_mod is never negative
	mk_mod :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast ---
	mk_lt :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast ---
	mk_le :: proc(ctx: ^Context, l, r: ^Ast) -> ^Ast ---
	mk_fresh_const :: proc(ctx: ^Context, prefix: cstring, ty: ^Sort) -> ^Ast ---
	mk_array_sort :: proc(ctx: ^Context, domain, range: ^Sort) -> ^Sort ---
	mk_select :: proc(ctx: ^Context, a, i: ^Ast) -> ^Ast ---
	mk_store :: proc(ctx: ^Context, a, i, v: ^Ast) -> ^Ast ---
	mk_func_decl :: proc(ctx: ^Context, s: ^Symbol, domain_size: u32, domain: [^]^Sort, range: ^Sort) -> ^Func_Decl ---
	mk_app :: proc(ctx: ^Context, d: ^Func_Decl, num_args: u32, args: [^]^Ast) -> ^Ast ---
	mk_pattern :: proc(ctx: ^Context, num_patterns: u32, terms: [^]^Ast) -> ^Pattern ---
	mk_forall_const :: proc(ctx: ^Context, weight: u32, num_bound: u32, bound: [^]^Ast, num_patterns: u32, patterns: [^]^Pattern, body: ^Ast) -> ^Ast ---
	solver_get_model :: proc(ctx: ^Context, s: ^Solver) -> ^Model ---
	model_inc_ref :: proc(ctx: ^Context, m: ^Model) ---
	model_dec_ref :: proc(ctx: ^Context, m: ^Model) ---
	model_eval :: proc(ctx: ^Context, m: ^Model, t: ^Ast, model_completion: bool, v: ^^Ast) -> bool --- // with model_completion the constants that the model doesn't mention get a value too
	get_bool_value :: proc(ctx: ^Context, a: ^Ast) -> LBool ---
	get_numeral_string :: proc(ctx: ^Context, a: ^Ast) -> cstring --- // this and the other strings are only valid until the next call
	mk_bound :: proc(ctx: ^Context, index: u32, ty: ^Sort) -> ^Ast --- // a variable that a quantifier or substitute_funs replaces
	update_term :: proc(ctx: ^Context, a: ^Ast, num_args: u32, args: [^]^Ast) -> ^Ast ---
	substitute_funs :: proc(ctx: ^Context, a: ^Ast, num_funs: u32, from: [^]^Func_Decl, to: [^]^Ast) -> ^Ast --- // every from[i](args) becomes to[i], where mk_bound(j) stands for its argument j
	get_sort_kind :: proc(ctx: ^Context, sort: ^Sort) -> Sort_Kind ---
	get_index_value :: proc(ctx: ^Context, a: ^Ast) -> u32 ---
	simplify_ex :: proc(ctx: ^Context, a: ^Ast, p: ^Params) -> ^Ast ---
	simplify :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	substitute :: proc(ctx: ^Context, a: ^Ast, num_exprs: u32, from, to: [^]^Ast) -> ^Ast ---
	get_ast_kind :: proc(ctx: ^Context, a: ^Ast) -> Ast_Kind ---
	get_domain_size :: proc(ctx: ^Context, d: ^Func_Decl) -> u32 ---
	get_domain :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> ^Sort ---
	get_numeral_int64 :: proc(ctx: ^Context, a: ^Ast, n: ^i64) -> bool ---
	mk_bvadd :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvmul :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvudiv :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvurem :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvand :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvor :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvxor :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvshl :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvlshr :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvult :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvnot :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	mk_concat :: proc(ctx: ^Context, high, low: ^Ast) -> ^Ast ---
	mk_extract :: proc(ctx: ^Context, high, low: u32, a: ^Ast) -> ^Ast ---
	get_bv_sort_size :: proc(ctx: ^Context, t: ^Sort) -> u32 ---
	mk_sign_ext :: proc(ctx: ^Context, more: u32, a: ^Ast) -> ^Ast ---
	mk_bvslt :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvsdiv :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvsrem :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvsmod :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_bvashr :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	mk_zero_ext :: proc(ctx: ^Context, more: u32, a: ^Ast) -> ^Ast ---
	mk_int2bv :: proc(ctx: ^Context, bits: u32, a: ^Ast) -> ^Ast ---
	mk_bv2int :: proc(ctx: ^Context, a: ^Ast, is_signed: bool) -> ^Ast ---
	mk_unsigned_int64 :: proc(ctx: ^Context, n: u64, sort: ^Sort) -> ^Ast ---
	get_numeral_uint64 :: proc(ctx: ^Context, a: ^Ast, n: ^u64) -> bool ---
	get_range :: proc(ctx: ^Context, d: ^Func_Decl) -> ^Sort ---
	get_sort :: proc(ctx: ^Context, a: ^Ast) -> ^Sort ---
	get_app_decl :: proc(ctx: ^Context, a: ^Ast) -> ^Func_Decl ---
	get_app_num_args :: proc(ctx: ^Context, a: ^Ast) -> u32 ---
	get_app_arg :: proc(ctx: ^Context, a: ^Ast, i: u32) -> ^Ast ---
	get_decl_kind :: proc(ctx: ^Context, d: ^Func_Decl) -> i32 ---
	ast_to_string :: proc(ctx: ^Context, a: ^Ast) -> cstring ---
	mk_const_array :: proc(ctx: ^Context, domain: ^Sort, v: ^Ast) -> ^Ast ---
	mk_constructor :: proc(ctx: ^Context, name, recognizer: ^Symbol, num_fields: u32, field_names: [^]^Symbol, sorts: [^]^Sort, sort_refs: [^]u32) -> ^Constructor ---
	mk_constructor_list :: proc(ctx: ^Context, num_constructors: u32, constructors: [^]^Constructor) -> ^Constructor_List ---
	del_constructor_list :: proc(ctx: ^Context, clist: ^Constructor_List) ---
	mk_datatypes :: proc(ctx: ^Context, num_sorts: u32, sort_names: [^]^Symbol, sorts: [^]^Sort, constructor_lists: [^]^Constructor_List) --- // a nil sort stands for the datatype whose position is in sort_refs
	mk_tuple_sort :: proc(ctx: ^Context, name: ^Symbol, num_fields: u32, field_names: [^]^Symbol, field_sorts: [^]^Sort, constructor: ^^Func_Decl, getters: [^]^Func_Decl) -> ^Sort ---
	mk_enumeration_sort :: proc(ctx: ^Context, name: ^Symbol, n: u32, enum_names: [^]^Symbol, enum_consts, enum_testers: [^]^Func_Decl) -> ^Sort ---
	mk_uninterpreted_sort :: proc(ctx: ^Context, s: ^Symbol) -> ^Sort ---
	query_constructor :: proc(ctx: ^Context, constr: ^Constructor, num_fields: u32, constructor, tester: ^^Func_Decl, accessors: [^]^Func_Decl) ---
	del_constructor :: proc(ctx: ^Context, constr: ^Constructor) ---
	mk_rec_func_decl :: proc(ctx: ^Context, s: ^Symbol, domain_size: u32, domain: [^]^Sort, range: ^Sort) -> ^Func_Decl ---
	add_rec_def :: proc(ctx: ^Context, f: ^Func_Decl, n: u32, args: [^]^Ast, body: ^Ast) ---
	parse_smtlib2_string :: proc(ctx: ^Context, str: cstring, num_sorts: u32, sort_names: [^]^Symbol, sorts: [^]^Sort, num_decls: u32, decl_names: [^]^Symbol, decls: [^]^Func_Decl) -> ^Ast_Vector ---
	solver_assert_and_track :: proc(ctx: ^Context, s: ^Solver, a, p: ^Ast) ---
	solver_get_unsat_core :: proc(ctx: ^Context, s: ^Solver) -> ^Ast_Vector ---
	ast_vector_inc_ref :: proc(ctx: ^Context, v: ^Ast_Vector) ---
	ast_vector_size :: proc(ctx: ^Context, v: ^Ast_Vector) -> u32 ---
	ast_vector_get :: proc(ctx: ^Context, v: ^Ast_Vector, i: u32) -> ^Ast ---
	mk_bv_sort :: proc(ctx: ^Context, bits: u32) -> ^Sort ---
	mk_bvsub :: proc(ctx: ^Context, a, b: ^Ast) -> ^Ast ---
	get_quantifier_num_patterns :: proc(ctx: ^Context, a: ^Ast) -> u32 ---
	get_quantifier_pattern_ast :: proc(ctx: ^Context, a: ^Ast, i: u32) -> ^Pattern ---
	get_pattern_num_terms :: proc(ctx: ^Context, p: ^Pattern) -> u32 ---
	get_pattern :: proc(ctx: ^Context, p: ^Pattern, idx: u32) -> ^Ast ---
	is_quantifier_forall :: proc(ctx: ^Context, a: ^Ast) -> bool ---
	get_quantifier_num_bound :: proc(ctx: ^Context, a: ^Ast) -> u32 ---
	get_quantifier_bound_sort :: proc(ctx: ^Context, a: ^Ast, i: u32) -> ^Sort ---
	substitute_vars :: proc(ctx: ^Context, a: ^Ast, count: u32, to: [^]^Ast) -> ^Ast ---
	get_quantifier_body :: proc(ctx: ^Context, a: ^Ast) -> ^Ast ---
	get_error_code :: proc(ctx: ^Context) -> i32 ---
	set_error_handler :: proc(ctx: ^Context, handler: proc "c" (ctx: ^Context, code: i32)) --- // without one it writes to stdout and exits
	get_error_msg :: proc(ctx: ^Context, err: i32) -> cstring ---
	interrupt :: proc(ctx: ^Context) ---
	solver_interrupt :: proc(ctx: ^Context, s: ^Solver) --- // can be called in a handler of a signal, and does nothing if this solver isn't running
	mk_params :: proc(ctx: ^Context) -> ^Params ---
	params_inc_ref :: proc(ctx: ^Context, p: ^Params) ---
	params_dec_ref :: proc(ctx: ^Context, p: ^Params) ---
	params_set_bool :: proc(ctx: ^Context, p: ^Params, k: ^Symbol, v: bool) ---
	solver_set_params :: proc(ctx: ^Context, s: ^Solver, p: ^Params) ---
	params_set_uint :: proc(ctx: ^Context, p: ^Params, k: ^Symbol, v: u32) ---
	params_set_symbol :: proc(ctx: ^Context, params: ^Params, name: ^Symbol, value: ^Symbol) ---
	get_decl_name :: proc(ctx: ^Context, d: ^Func_Decl) -> ^Symbol ---
	get_symbol_string :: proc(ctx: ^Context, s: ^Symbol) -> cstring ---
	get_decl_num_parameters :: proc(ctx: ^Context, d: ^Func_Decl) -> u32 ---
	get_decl_parameter_kind :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> Parameter_Kind ---
	get_decl_int_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> i32 ---
	get_decl_symbol_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> ^Symbol ---
	get_decl_sort_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> ^Sort ---
	get_decl_ast_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> ^Ast ---
	get_decl_func_decl_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> ^Func_Decl ---
	get_decl_rational_parameter :: proc(ctx: ^Context, d: ^Func_Decl, i: u32) -> cstring ---
	get_datatype_sort_num_constructors :: proc(ctx: ^Context, t: ^Sort) -> u32 ---
	get_datatype_sort_constructor :: proc(ctx: ^Context, t: ^Sort, i: u32) -> ^Func_Decl ---
	get_datatype_sort_recognizer :: proc(ctx: ^Context, t: ^Sort, i: u32) -> ^Func_Decl ---
	get_datatype_sort_constructor_accessor :: proc(ctx: ^Context, t: ^Sort, constructor, i: u32) -> ^Func_Decl ---
	get_array_arity :: proc(ctx: ^Context, t: ^Sort) -> u32 ---
	get_array_sort_domain_n :: proc(ctx: ^Context, t: ^Sort, i: u32) -> ^Sort ---
	get_array_sort_range :: proc(ctx: ^Context, t: ^Sort) -> ^Sort ---
	get_seq_sort_basis :: proc(ctx: ^Context, t: ^Sort) -> ^Sort ---
}
