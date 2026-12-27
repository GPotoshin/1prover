package dirichlet

import "core:fmt"

// odin run test/boldo/dirichlet
main :: proc() {
	ni := 5
	p := make([]f64, ni)
	next := make([]f64, ni)
	defer delete(p)
	defer delete(next)
	p[2] = 1
	step(p, next, 1, 0.1, ni)
	fmt.println("one step of the scheme:", next)
	// 2*p[2] - next[2] + a*a*dt*dt*(p[3] - 2*p[2] + p[1]) = 2 - 0 + 0.01*(0 - 2 + 0) = 1.98, and the neighbours see half of it
	assert(abs(next[2] - 1.98) < 1e-12 && abs(next[1] - 0.01) < 1e-12 && abs(next[3] - 0.01) < 1e-12)
}
