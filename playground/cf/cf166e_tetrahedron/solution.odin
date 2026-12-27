package cf166e

MOD :: 1_000_000_007

/* @Verif
paths_d :: pred(n: int) -> int {
	decreases n
	1 if n <= 0 else (3 * paths_abc(n - 1)) % 1_000_000_007
}

paths_abc :: pred(n: int) -> int {
	decreases n
	0 if n <= 0 else (paths_d(n - 1) + 2 * paths_abc(n - 1)) % 1_000_000_007
}
*/

/* @Verif
requires 0 <= n && n <= 10_000_000
ensures result == paths_d(n)
ensures 0 <= result && result < 1_000_000_007
*/
tetrahedron :: proc(n: int) -> int {
	d := 1
	abc := 0
	/* @Verif
	invariant 0 <= i && i <= n
	invariant d == paths_d(i)
	invariant abc == paths_abc(i)
	invariant 0 <= d && d < 1_000_000_007
	invariant 0 <= abc && abc < 1_000_000_007
	decreases n - i
	*/
	for i in 0..<n {
		next_d := (3 * abc) % MOD
		next_abc := (d + 2 * abc) % MOD
		d = next_d
		abc = next_abc
	}
	return d
}
