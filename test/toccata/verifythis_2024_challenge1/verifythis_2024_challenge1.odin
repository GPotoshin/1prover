package verifythis_2024_challenge1

/*
VerifyThis 2024, challenge 1: copy an array in blocks, in a permuted order. From the Toccata gallery (Why3), the
modules Syntax/SmartArrayCopy after the Why3 source.

https://toccata.gitlabpages.inria.fr/toccata/gallery/verifythis_2024_challenge1.en.html

The array of `n = q * (k * l) + r` elements is cut into `q` chunks of `k * l` elements, and each chunk into `l`
subsegments of `k`. Every subsegment is copied to another place inside its own chunk, chosen by a permutation, and the
last `r` elements are copied where they are. The point of the challenge is the contract of `smart_array_copy_0`: the
destination ends up equal to the source, even though no copy moves an element to its own place.

Why3's `type elt` is abstract and its `permute` and `identity` are `val`s with a contract. Odin has no abstract type, so
`elt` is `int`, and the two `val`s are real code here: `identity` gives `0, 1, ..., l - 1` and `permute` gives a cyclic
shift with its inverse, which is a permutation and is what the contract asks for.
*/

/* @Verif
product :: pred(x, y: Zahl) -> Zahl { x * y }

// p is a permutation of 0, ..., l - 1, read in its first l places.
permutation :: pred(l: Zahl, p: []int) -> bool {
	0 <= l && l <= len(p) &&
	(forall i in 0..<l :: 0 <= p[i] && p[i] < l) &&
	(forall i in 0..<l, j in 0..<i :: p[i] != p[j])
}

// p and invp are permutations of 0, ..., l - 1 and each one undoes the other.
permutation_pair :: pred(l: Zahl, p: []int, invp: []int) -> bool {
	permutation(l, p) && permutation(l, invp) &&
	(forall i in 0..<l :: p[invp[i]] == i) &&
	(forall i in 0..<l :: invp[p[i]] == i)
}

// The len elements from ofs are inside a.
valid_chunk :: pred(a: []int, ofs, size: Zahl) -> bool { 0 <= ofs && ofs <= ofs + size && ofs + size <= len(a) }

// dst and src are the same on the len elements from ofs, and the arrays have the same length.
copy :: pred(src, dst: []int, ofs, size: Zahl) -> bool {
	valid_chunk(src, ofs, size) && len(src) == len(dst) &&
	forall i in ofs..<ofs + size :: dst[i] == src[i]
}

// dst[ofsd + i] = src[ofss + i] for the len elements, and nothing else in dst changes.
copy_to :: pred(src, dst: []int, ofss, ofsd, size: Zahl) -> bool {
	valid_chunk(src, ofss, size) && valid_chunk(dst, ofsd, size) && len(src) == len(dst) &&
	(forall i in 0..<size :: dst[ofsd + i] == src[ofss + i]) &&
	(forall i in ofsd..<ofsd + size :: dst[i] == src[i + (ofss - ofsd)])
}

// Consecutive subsegments form a prefix, by induction on the number of segments.
prefix_copied :: lemma(start, k, l: Zahl, src, dst: []int) {
	requires k > 0 && l >= 0
	requires valid_chunk(src, start, k * l) && len(src) == len(dst)
	requires forall j in 0..<l :: copy(src, dst, start + j * k, k)
	decreases l
	assert l > 0 ==> copy(src, dst, start + (l - 1) * k, k)
	ensures copy(src, dst, start, k * l)
}

one_block :: lemma(start, k, l, j: Zahl, src, dst, sigma, invsigma: []int) {
	requires k > 0 && l > 0 && 0 <= j && j < l
	requires forall i in 0..<l :: copy(src, dst, start + sigma[i] * k, k)
	requires permutation_pair(l, sigma, invsigma)
	assert sigma[invsigma[j]] == j
	assert copy(src, dst, start + sigma[invsigma[j]] * k, k)
	ensures copy(src, dst, start + j * k, k)
}

inside :: lemma(size, index, count: Zahl) {
	requires 0 <= index && index < count && size > 0
	ensures 0 <= index * size && index * size + size <= count * size
}

all_subsegments :: lemma(start, k, l: Zahl, src, dst: []int, sigma, invsigma: []int) {
	requires k > 0 && l > 0
	requires valid_chunk(src, start, k * l)
	requires len(dst) == len(src)
	requires forall j in 0..<l :: copy(src, dst, start + sigma[j] * k, k)
	requires permutation_pair(l, sigma, invsigma)
	use forall j in 0..<l :: one_block(start, k, l, j, src, dst, sigma, invsigma)
	assert forall j in 0..<l :: copy(src, dst, start + j * k, k)
	use prefix_copied(start, k, l, src, dst)
	ensures copy(src, dst, start, k * l)
}
*/

/* @Verif
// Why3's `val function identity (l: int) : array int`.
requires l > 0
ensures len(result) == l
ensures forall i in 0..<l :: result[i] == i
ensures permutation_pair(l, result, result)
*/
identity :: proc(l: int) -> []int {
	r := make([]int, l)
	for i in 0..<l {
		r[i] = i
	}
	return r
}

/* @Verif
// Why3's `val permute (l: int) : (p: array int, ghost invp: array int)`, as the cyclic shift i -> i + 1 and its
// inverse. Why3 leaves it unimplemented. Why3 hands the two arrays back as results; odin-prover cannot take two slices back
// from one call ("a different number of names and results isn't supported"), so they are written into given arrays.
requires l > 0
requires len(p) == l && len(invp) == l
requires is_disjoint(p, invp)
ensures permutation_pair(l, p, invp)
*/
permute :: proc(p, invp: []int, l: int) {
	/* @Verif
	invariant forall k in 0..<i :: p[k] == (0 if k == l - 1 else k + 1) && invp[k] == (l - 1 if k == 0 else k - 1)
	*/
	for i in 0..<l {
		p[i] = 0 if i == l - 1 else i + 1
		invp[i] = l - 1 if i == 0 else i - 1
	}
}

/* @Verif
requires len(src) == len(dst)
requires valid_chunk(src, ofss, size)
requires valid_chunk(dst, ofsd, size)
requires is_disjoint(src, dst)
ensures copy_to(src, dst, ofss, ofsd, size)
ensures forall i in 0..<ofsd :: dst[i] == old(dst[i])
ensures forall i in ofsd + size..<len(dst) :: dst[i] == old(dst[i])
*/
copy_chunk :: proc(src, dst: []int, ofss, ofsd, size: int) {
	/* @Verif
	invariant copy_to(src, dst, ofss, ofsd, i)
	invariant forall k in 0..<ofsd :: dst[k] == old(dst[k])
	invariant forall k in ofsd + size..<len(dst) :: dst[k] == old(dst[k])
	*/
	for i in 0..<size {
		dst[ofsd + i] = src[ofss + i]
	}
}

/* @Verif
requires len(src) == len(dst) && 0 < n && n == len(src)
requires 0 < k && k <= n && 0 < l && l <= n && q >= 0 && 0 <= r && r < product(k, l)
requires product(k, l) <= n && n == product(q, product(k, l)) + r
requires is_disjoint(src, dst)
ensures copy(src, dst, 0, n)
*/
smart_array_copy_0 :: proc(n, k, l, q, r: int, src, dst: []int) {
	m := k * l
	/* @Verif
	invariant copy(src, dst, 0, s * m)
	invariant 0 <= s && s <= q
	*/
	for s in 0..<q {
		start := s * m
		// @Verif use inside(m, s, q)
		// @Verif assert 0 <= start && start + m <= n
		sig := make([]int, l)
		invsig := make([]int, l)
		permute(sig, invsig, l)
		/* @Verif
		invariant copy(src, dst, 0, s * m)
		invariant 0 <= j && j <= l
		invariant forall jp in 0..<j :: copy(src, dst, start + sig[jp] * k, k)
		*/
		for j in 0..<l {
			startj := start + sig[j] * k
			// @Verif assert 0 <= sig[j] && sig[j] < l
			// @Verif use inside(k, sig[j], l)
			// @Verif assert start <= startj && startj + k <= start + m
			// @Verif assert forall p in 0..<j :: sig[p] != sig[j]
			/* @Verif
			invariant copy(src, dst, 0, s * m)
			invariant forall jp in 0..<j :: copy(src, dst, start + sig[jp] * k, k)
			invariant copy(src, dst, startj, i)
			*/
			for i in 0..<k {
				dst[startj + i] = src[startj + i]
			}
		}
		/* @Verif
		use all_subsegments(start, k, l, src, dst, sig, invsig)
		*/
	}
	last := q * m
	/* @Verif
	invariant copy(src, dst, 0, q * m)
	invariant copy(src, dst, last, i)
	*/
	for i in 0..<r {
		dst[last + i] = src[last + i]
	}
}

/* @Verif
requires len(src) == len(dst) && 0 < n && n == len(src)
requires 0 < k && k <= n && 0 < l && l <= n && q >= 0 && 0 <= r && r < product(k, l)
requires product(k, l) <= n && n == product(q, product(k, l)) + r
requires is_disjoint(src, dst)
ensures copy(src, dst, 0, n)
*/
smart_array_copy_0b :: proc(n, k, l, q, r: int, src, dst: []int) {
	m := k * l
	/* @Verif
	invariant copy(src, dst, 0, s * m)
	invariant 0 <= s && s <= q
	*/
	for s in 0..<q {
		start := s * m
		// @Verif use inside(m, s, q)
		// @Verif assert 0 <= start && start + m <= n
		sig := make([]int, l)
		invsig := make([]int, l)
		permute(sig, invsig, l)
		/* @Verif
		invariant copy(src, dst, 0, s * m)
		invariant 0 <= j && j <= l
		invariant forall jp in 0..<j :: copy(src, dst, start + sig[jp] * k, k)
		*/
		for j in 0..<l {
			startj := start + sig[j] * k
			// @Verif assert 0 <= sig[j] && sig[j] < l
			// @Verif use inside(k, sig[j], l)
			// @Verif assert start <= startj && startj + k <= start + m
			// @Verif assert forall p in 0..<j :: sig[p] != sig[j]
			copy_chunk(src, dst, startj, startj, k)
		}
		/* @Verif
		use all_subsegments(start, k, l, src, dst, sig, invsig)
		*/
	}
	last := q * m
	copy_chunk(src, dst, last, last, r)
}
