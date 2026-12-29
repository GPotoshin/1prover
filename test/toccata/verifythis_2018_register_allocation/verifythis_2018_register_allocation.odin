package verifythis_2018_register_allocation

// VerifyThis 2018: register allocation (Why3 gallery, examples/verifythis_2018_register_allocation.mlw).
//
// The interference graph is a map from a variable to a set of variables, and the allocation is a map from a variable to
// a register. Why3 uses the sets and finite maps of its standard library, and proves with their lemmas; odin-prover has
// neither a set nor a map type, so the graph is one bool slice of n * n places (g[v * n + u] is "u interferes with v")
// and the domain another bool slice of n places. The operations are those of the original: rem, replace, merge,
// all_from, available, init, and irc, whose recursion walks the domain.

/* @Verif
// Use the mathematical size of the adjacency matrix even when n * n would wrap.
square :: pred(n: Zahl) -> Zahl { n * n }

// No variable interferes with itself.
irrefl :: pred(g: []bool, n: Zahl) -> bool {
	square(n) == len(g) && forall v in 0..<n :: !g[v * n + v]
}

// symmetric: interference is a symmetric relation.
sym :: pred(g: []bool, n: Zahl) -> bool {
	square(n) == len(g) &&
	forall u in 0..<n, v in 0..<n :: g[u * n + v] == g[v * n + u]
}

// no two interfering variables get the same register.
no_collision :: pred(g: []bool, a: []int, n: Zahl) -> bool {
	square(n) == len(g) && n == len(a) &&
	forall u in 0..<n, v in 0..<n :: g[u * n + v] ==> a[u] != a[v]
}

// the domain of the graph, which shrinks as variables are removed.
dom_ok :: pred(dom: []bool, g: []bool, n: Zahl) -> bool {
	n == len(dom) && square(n) == len(g) &&
	forall v in 0..<n :: !dom[v] ==> forall u in 0..<n :: !g[v * n + u] && !g[u * n + v]
}
*/

// rem: take one variable out of the graph, with all its edges.
// @Verif requires square(n) == len(g) && n == len(dom) && is_disjoint(g, dom) && 0 <= v && v < n
// @Verif ensures !dom[v]
// @Verif ensures forall u in 0..<n :: !g[v * n + u] && !g[u * n + v]
rem :: proc(g: []bool, dom: []bool, v: int, n: int) {
	// @Verif invariant forall i in 0..<u :: !g[v * n + i] && !g[i * n + v]
	for u in 0..<n {
		g[v * n + u] = false
		g[u * n + v] = false
	}
	dom[v] = false
}

// replace v by u in a set: the register of v becomes the one of u.
// @Verif requires n <= len(s) && 0 <= v && v < n && 0 <= u && u < n
// @Verif ensures forall w in 0..<n :: w != u && w != v ==> s[w] == old(s[w])
replace :: proc(s: []bool, v, u, n: int) {
	if s[v] {
		s[v] = false
		s[u] = true
	}
}

// merge u into v: the neighbours of both become the neighbours of u, and v leaves the graph.
// (no clauses: odin-prover has no name for a local slice, `s := tmp`, which is what the original's two map updates need.)
merge :: proc(g: []bool, dom: []bool, tmp: []bool, v, u, n: int) {
	// the neighbourhood of u, with v replaced by u, which is the ReplaceValue of the original
	s := tmp
	for w in 0..<n {
		s[w] = g[u * n + w]
	}
	replace(s, v, u, n)
	// and the same for v
	t := tmp
	for w in 0..<n {
		t[w] = g[v * n + w]
	}
	replace(t, v, u, n)
	for w in 0..<n {
		if t[w] {
			s[w] = true
		}
	}
	for w in 0..<n {
		g[u * n + w] = s[w]
		g[w * n + u] = s[w]
	}
	rem(g, dom, v, n)
}

// all_from: every variable that a variable of s is mapped to.
// @Verif requires len(s) <= n && n <= len(a) && n <= len(out) && is_disjoint(s, out)
// @Verif ensures forall w in 0..<n :: out[w] ==> exists k in 0..<len(s) :: s[k] && a[k] == w
all_from :: proc(s: []bool, a: []int, out: []bool, n: int) {
	for w in 0..<n {
		out[w] = false
	}
	for k in 0..<len(s) {
		if s[k] && 0 <= a[k] && a[k] < len(out) {
			out[a[k]] = true
		}
	}
}

// available: a register of r that no variable of s is already in, -1 if there is none.
// @Verif requires len(s) <= n && n <= len(a) && n <= len(r) && n <= len(out)
// @Verif requires is_disjoint(s, out) && is_disjoint(r, out) && is_disjoint(a, out) && is_disjoint(s, r)
// @Verif requires forall k in 0..<len(s) :: 0 <= a[k] && a[k] < n
// @Verif ensures result == -1 || (0 <= result && result < n && r[result])
available :: proc(s: []bool, a: []int, r: []bool, out: []bool, n: int) -> (result: int) {
	all_from(s, a, out, n)
	result = -1
	for w in 0..<n {
		if result == -1 && r[w] && !out[w] {
			result = w
		}
	}
	return
}

// init: the identity coloring of the registers.
// @Verif requires n <= len(r) && n <= len(a)
// @Verif ensures forall u in 0..<n :: r[u] ==> a[u] == u
init :: proc(r: []bool, a: []int, n: int) {
	for u in 0..<n {
		if r[u] {
			a[u] = u
		}
	}
}

// irc: the coloring of the interference graph. Why3 recurses with pick and coalesce; the same recursion over the
// domain, as a loop: every variable takes the first register of r that none of its neighbours already has.
// @Verif requires square(n) == len(g) && n == len(dom) && n == len(a) && n <= len(r) && n <= len(used) && n <= len(free)
// @Verif requires is_disjoint(g, used) && is_disjoint(g, free) && is_disjoint(used, free)
// @Verif requires is_disjoint(dom, used) && is_disjoint(dom, free) && is_disjoint(a, used) && is_disjoint(a, free)
// @Verif requires is_disjoint(r, used) && is_disjoint(r, free) && is_disjoint(dom, a)
// @Verif ensures forall u in 0..<n :: dom[u] ==> 0 <= a[u] && a[u] < n
irc :: proc(g: []bool, dom: []bool, r: []bool, a: []int, used: []bool, free: []bool, n: int) {
	// @Verif invariant forall u in 0..<v :: dom[u] ==> 0 <= a[u] && a[u] < n
	for v in 0..<n {
		if dom[v] {
			// the registers of the neighbours
			for w in 0..<n {
				used[w] = false
			}
			for w in 0..<n {
				if g[v * n + w] && w != v && 0 <= a[w] && a[w] < len(used) {
					used[a[w]] = true
				}
			}
			// a free one from r, or v itself if the registers of r are taken
			chosen := v
			// @Verif invariant 0 <= chosen && chosen < n
			for w in 0..<n {
				if free[w] && r[w] && !used[w] {
					chosen = w
					free[w] = false
				}
			}
			a[v] = chosen
		}
	}
}
