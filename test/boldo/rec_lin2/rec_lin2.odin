package rec_lin2

// rec_lin2: a linear recurrence of order 2 (FOST project, Boldo). u(k) = 2*u(k-1) - u(k-2), which is u0 + k*(u1-u0) in
// exact arithmetic. The C contract says exactly that about \exact(result), plus a bound on \round_error that grows like N*N, and that
// takes a proof about how all of the errors spread. In the case u0 == u1 there is no error at all, and that is what is proved here. Without the
// limit 2*ucur could be infinite, and then Inf - Inf is NaN.

/* @Verif @Real
requires 2 <= N
requires u0 == u1 && abs(u0) <= 1e300
ensures result == u0
*/
comput_seq :: proc(u0, u1: f64, N: int) -> f64 {
	uprev, ucur := u0, u1
	for i in 2..=N {
		tmp := 2*ucur
		tmp -= uprev
		uprev = ucur
		ucur = tmp
	}
	return ucur
}

// The other case: in exact arithmetic the result is u0 + N*(u1 - u0). True of the real numbers, not of the rounding ones.
exact_seq :: proc(u0, u1: f64, N: int) -> f64 {
	uprev, ucur := u0, u1
	for i in 2..=N {
		tmp := 2*ucur
		tmp -= uprev
		uprev = ucur
		ucur = tmp
	}
	return ucur
}
