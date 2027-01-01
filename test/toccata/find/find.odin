package find

// Hoare's FIND (Why3 gallery, examples/find.mlw), from C. A. R. Hoare, "Proof of a program: Find", CACM 14, 1971.
//
// The array holds _N numbers in a[1 ..< _N + 1]; a[0] is not one of them, exactly as in the paper, so the indices in the
// proof can be kept as they are there. Hoare's constants N and f are the parameter f and len(a) - 1 here, and its five
// invariants (found, m_invariant, n_invariant, i_invariant, j_invariant and termination) are the preds below.
// The ghost variables p and q of the original are ordinary variables: they only appear in clauses.

/* @Verif
found :: pred(a: []int, f: Zahl) -> bool { forall p in 1..<f + 1, q in f..<len(a) :: a[p] <= a[f] && a[f] <= a[q] }

m_invariant :: pred(m, f: Zahl, a: []int) -> bool { m <= f && forall p in 1..<m, q in m..<len(a) :: a[p] <= a[q] }

n_invariant :: pred(n, f: Zahl, a: []int) -> bool { f <= n && forall p in 1..<n + 1, q in n + 1..<len(a) :: a[p] <= a[q] }

i_invariant :: pred(m, n, i, q: Zahl, r: int, a: []int) -> bool {
	m <= i && (forall p in 1..<i :: a[p] <= r) && (i <= n ==> i <= q && q <= n && r <= a[q])
}

j_invariant :: pred(m, n, j, p: Zahl, r: int, a: []int) -> bool {
	j <= n && (forall k in j + 1..<len(a) :: r <= a[k]) && (m <= j ==> m <= p && p <= j && a[p] <= r)
}

termination :: pred(i, j, i0, j0: Zahl, r: int, f: Zahl, a: []int) -> bool {
	(i > i0 && j < j0) || (i <= f && f <= j && a[f] == r)
}
*/

/* @Verif
requires len(a) >= 2 && 1 <= f && f < len(a)
ensures found(a, f) && is_permutation(old(a), a)
*/
find :: proc(a: []int, f: int) {
	n_max := len(a) - 1 // Hoare's _N
	m, n := 1, n_max
	/* @Verif
	invariant m_invariant(m, f, a) && n_invariant(n, f, a) && is_permutation(old(a), a) && 1 <= m && n <= n_max
	decreases n - m
	*/
	for m < n {
		r := a[f]
		i, j := m, n
		p, q := f, f // ghost in the original, new in every round: where the last exchange left r
		/* @Verif
		invariant i_invariant(m, n, i, q, r, a) && j_invariant(m, n, j, p, r, a)
		invariant m_invariant(m, f, a) && n_invariant(n, f, a) && 0 <= j && i <= n_max + 1
		invariant termination(i, j, m, n, r, f, a) && is_permutation(old(a), a)
		decreases n_max + 2 + j - i
		*/
		for i <= j {
			// @Verif label round

			/* @Verif
			invariant i_invariant(m, n, i, q, r, a) && at(i, round) <= i && i <= n
			invariant termination(i, j, m, n, r, f, a)
			decreases n_max + 1 - i
			*/
			for a[i] < r {
				i += 1
			}
			/* @Verif
			invariant j_invariant(m, n, j, p, r, a) && j <= at(j, round) && m <= j
			invariant termination(i, j, m, n, r, f, a)
			decreases j
			*/
			for r < a[j] {
				j -= 1
			}
			// Why3: assert { a[!j] <= r <= a[!i] }
			assert(a[j] <= r && r <= a[i])
			if i <= j {
				a[i], a[j] = a[j], a[i]
				if i < j {
					p = i
					q = j
				} else {
					p = j - 1
					q = i + 1
				}
				i += 1
				j -= 1
			}
		}
		if f <= j {
			n = j
		} else if i <= f {
			m = i
		} else {
			n = f
			m = f
		}
	}
}
