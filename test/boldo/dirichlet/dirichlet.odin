package dirichlet

// dirichlet: a finite difference scheme for the one-dimensional acoustic wave equation (FOST project, Boldo).
// The original walks a 'double **p' array of size ni x (nk+1) and its contract is a page of axiomatics about the analytic
// solution, the Taylor remainders and a norm of the discretization error. 1prover does not have pointers to pointers, so this
// is the one-dimensional scheme over a slice, with the same update, and no clause: a bound for the error of every step can be written
// with @Real, but the norm of all of them together takes the axiomatics of the original.

// One step of the explicit scheme: p at time k+1 from p at times k and k-1, with c = a and dt the time step.
step :: proc(p: []f64, next: []f64, a, dt: f64, ni: int) {
	for i in 1..<ni - 1 {
		next[i] = 2*p[i] - next[i] + a*a*dt*dt*(p[i + 1] - 2*p[i] + p[i - 1])
	}
}
