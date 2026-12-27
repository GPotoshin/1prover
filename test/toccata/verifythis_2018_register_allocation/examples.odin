package verifythis_2018_register_allocation

import "core:fmt"

// odin run test/toccata/verifythis_2018_register_allocation
main :: proc() {
	n := 5 // five variables, and five registers to choose from
	g := make([]bool, n * n)
	defer delete(g)
	dom := make([]bool, n)
	defer delete(dom)
	a := make([]int, n)
	defer delete(a)
	r := make([]bool, n)
	defer delete(r)
	used := make([]bool, n)
	defer delete(used)
	free := make([]bool, n)
	defer delete(free)
	tmp := make([]bool, n)
	defer delete(tmp)
	out := make([]bool, n)
	defer delete(out)

	for v in 0..<n {
		dom[v] = true
		r[v] = true
		free[v] = true
	}
	// 0 interferes with 1 and 2; 1 with 2; 3 with 4
	edge :: proc(g: []bool, u, v, n: int) {
		g[u * n + v] = true
		g[v * n + u] = true
	}
	edge(g, 0, 1, n)
	edge(g, 0, 2, n)
	edge(g, 1, 2, n)
	edge(g, 3, 4, n)

	// every variable needs a register, and no two neighbours get the same one
	irc(g, dom, r, a, used, free, n)
	fmt.println("coloring", a)
	assert(a[0] != a[1] && a[0] != a[2] && a[1] != a[2])
	assert(a[3] != a[4])

	// rem takes a variable out with all its edges, and replace moves a register onto another variable
	rem(g, dom, 4, n)
	assert(!dom[4] && !g[4 * n + 3] && !g[3 * n + 4])

	s := make([]bool, n)
	defer delete(s)
	s[0] = true
	replace(s, 0, 2, n)
	assert(!s[0] && s[2])

	// available finds a register nobody uses
	ids := make([]int, n)
	defer delete(ids)
	for i in 0..<n {
		ids[i] = i
	}
	idr := make([]bool, n)
	defer delete(idr)
	idr[1] = true
	ids[0] = 1
	s[0] = true // variable 0, which is in register 1
	f := available(s[:1], ids, idr, out, n)
	fmt.println("available", f)
	assert(f == -1) // register 1 is the only one in r, and variable 0 is in it
}
