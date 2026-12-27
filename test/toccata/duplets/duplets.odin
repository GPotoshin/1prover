package duplets

// There are n + 2 numbers less than n, and at least two of them are there twice. Which ones?
/* @Verif
is_twice :: pred(a: []int, x: int, n: Zahl) -> bool { exists i in 0..<n, j in 0..<i :: a[i] == x && a[j] == x }

requires len(a) == Zahl(n) + 2 && forall k in 0..<len(a) :: 0 <= a[k] && a[k] < n
requires exists x, y: int :: x != y && is_twice(a, x, len(a)) && is_twice(a, y, len(a))
ensures x != y && is_twice(a, x, len(a)) && is_twice(a, y, len(a))
*/
duplets :: proc(a: []int, n: int) -> (x, y: int) {
	x, y = -1, -1
	seen := make([]bool, n)
	// @Verif invariant forall v in 0..<n :: seen[v] == exists k in 0..<i :: a[k] == v
	// @Verif invariant forall v: int :: is_twice(a, v, i) ==> v == x || y != -1
	// @Verif invariant (x != -1 ==> is_twice(a, x, i)) && (y != -1 ==> x != y && x != -1 && is_twice(a, y, i))
	for v, i in a {
		if !seen[v] do seen[v] = true
		else if x == -1 do x = v
		else if v != x do y = v
	}
	return
}
