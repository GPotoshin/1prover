package hoare

import "core:math/rand"

/*
Three algorithms by C. A. R. Hoare from the Communications of the ACM, July 1961, after the proofs in Why3 by Jean-Christophe Filliâtre:
https://toccata.gitlabpages.inria.fr/toccata/gallery/algo63.en.html, algo64 and algo65
*/

// Algorithm 63. After it, nothing before i is greater than anything after j. So what is between them is all the same.
/* @Verif
requires 0 <= m && m < n && n < len(a)
ensures m <= j && j < i && i <= n
ensures is_permutation(old(a), a, m, n + 1)
ensures forall r in m..<i, s in j + 1..=n :: a[r] <= a[s]
*/
partition :: proc(a: []int, m, n: int) -> (i, j: int) {
	f := rand.int_range(m, n + 1)
	x := a[f]
	i, j = m, n
	for {
		for i < n && a[i] <= x do i += 1
		for m < j && a[j] >= x do j -= 1
		if i >= j do break
		a[i], a[j] = a[j], a[i]
		i += 1
		j -= 1
	}
	if i < f {
		a[i], a[f] = a[f], a[i]
		i += 1
	} else if f < j {
		a[f], a[j] = a[j], a[f]
		j -= 1
	}
	return
}

// Algorithm 64
/* @Verif
requires 0 <= m && n < len(a)
ensures is_sorted(a, m, n + 1) && is_permutation(old(a), a, m, n + 1)
*/
quicksort :: proc(a: []int, m, n: int) {
	if m >= n do return
	i, j := partition(a, m, n)
	quicksort(a, m, j)
	quicksort(a, i, n)
}

// Algorithm 65: the element that would be at k if it was sorted
/* @Verif
requires 0 <= m && m <= k && k <= n && n < len(a)
ensures is_permutation(old(a), a, m, n + 1)
ensures forall r in m..=k :: a[r] <= a[k]
ensures forall r in k..=n :: a[k] <= a[r]
*/
find :: proc(a: []int, m, n, k: int) {
	if m >= n do return
	i, j := partition(a, m, n)
	if k <= j do find(a, m, j, k)
	if i <= k do find(a, i, n, k)
}
