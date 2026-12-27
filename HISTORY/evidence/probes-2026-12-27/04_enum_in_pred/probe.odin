package probe

Kind :: enum {
	Cte,
	Var,
}

/* @Verif
is_cte :: pred(k: Kind) -> bool { k == .Cte }
is_var :: pred(k: Kind) -> bool { k == Kind.Var }

requires is_cte(k)
ensures result
*/
constant :: proc(k: Kind) -> (result: bool) {
	result = k == .Cte
	return
}
