package foveoos11_challenge3

// FoVeOOS 2011 verification competition, challenge 3 (Why3 gallery, examples/foveoos11_challenge3.mlw): the two values
// that are in the array twice. The Why3 program keeps a boolean for every value below n ("seen before"), and remembers
// the first two values it sees again. Its invariant about deja_vu says a value is flagged exactly when it is in the
// part read so far, which is one count_equal here.

/* @Verif
appear_twice :: pred(a: []int, v: int, u: Zahl) -> bool { count_equal(a, v, 0, u) >= 2 }
*/

/* @Verif
requires len(a) == n + 2 && n >= 2
requires forall i in 0..<len(a) :: 0 <= a[i] && a[i] < n
requires exists x: int :: appear_twice(a, x, n + 2) && exists y: int :: appear_twice(a, y, n + 2) && y != x
ensures appear_twice(a, v1, n + 2) && appear_twice(a, v2, n + 2) && v1 != v2
*/
two_equal_elements :: proc(a: []int, n: int) -> (v1, v2: int) {
	deja_vu := make([]bool, n)
	defer delete(deja_vu)
	v1, v2 = -1, -1
	/* @Verif
	invariant forall v: int :: appear_twice(a, v, i) ==> 0 <= v && v < n
	invariant v1 == -1 ==> v2 == -1
	invariant v1 != -1 ==> appear_twice(a, v1, i)
	invariant v2 != -1 ==> appear_twice(a, v2, i) && v2 != v1
	invariant forall v in 0..<n :: deja_vu[v] == (count_equal(a, v, 0, i) >= 1)
	invariant v1 == -1 ==> forall v in 0..<n :: !appear_twice(a, v, i)
	invariant v2 == -1 ==> forall v in 0..<n :: v == v1 || !appear_twice(a, v, i)
	*/
	for i in 0..<n + 2 {
		v := a[i]
		if deja_vu[v] {
			if v1 == -1 {
				v1 = v
			} else if v2 == -1 && v != v1 {
				v2 = v
			}
		} else {
			deja_vu[v] = true
		}
	}
	return
}
