package bfs

Edge :: struct { from, to: int }

/* @Verif
path :: pred(e: []Edge, a, b: int, n: Zahl) -> bool { a == b && n == 0 || n > 0 && exists x in e :: x.to == b && path(e, a, x.from, n - 1) }
is_graph :: pred(e: []Edge, n: int) -> bool { forall x in e :: 0 <= x.from && x.from < n && 0 <= x.to && x.to < n }

// If no edge leaves what is reached, then nothing else can be reached.
nothing_else :: lemma(e: []Edge, steps: []int, s, v: int, m: Zahl) {
	requires is_graph(e, len(steps)) && 0 <= s && s < len(steps) && steps[s] >= 0 && (forall x in e :: steps[x.from] >= 0 ==> steps[x.to] >= 0) && path(e, s, v, m)
	ensures steps[v] >= 0
}
*/

// How many steps are there from s to t, if as few as possible? In round r everything gets a number that is r + 1 steps away.
/* @Verif
requires is_graph(e, n) && 0 <= s && s < n && 0 <= t && t < n
ensures result >= 0 ==> path(e, s, t, result) && forall m: Zahl :: path(e, s, t, m) ==> result <= m
ensures result < 0 ==> forall m: Zahl :: !path(e, s, t, m)
*/
bfs :: proc(e: []Edge, n, s, t: int) -> int {
	steps := make([]int, n)
	for &x in steps do x = -1
	steps[s] = 0
	/* @Verif
	invariant steps[s] == 0 && forall v in 0..<n :: -1 <= steps[v] && steps[v] <= r && (steps[v] >= 0 ==> path(e, s, v, steps[v]))
	invariant forall v in 0..<n, m in 0..=r :: path(e, s, v, m) ==> 0 <= steps[v] && steps[v] <= m
	invariant forall x in e :: steps[x.from] >= 0 && steps[x.from] < r ==> steps[x.to] >= 0
	invariant r + count_equal(steps, -1, 0, n) < n
	decreases n - r
	*/
	for r := 0; steps[t] < 0; r += 1 {
		is_new := false
		/* @Verif
		invariant forall v in 0..<n :: -1 <= steps[v] && steps[v] <= r + 1 && (steps[v] >= 0 ==> path(e, s, v, steps[v]))
		invariant forall k in 0..<len(e) :: steps[e[k].from] >= 0 && steps[e[k].from] < (r + 1 if k < i else r) ==> steps[e[k].to] >= 0
		invariant is_new || steps[t] < 0 && forall v in 0..<n :: steps[v] <= r
		invariant r + count_equal(steps, -1, 0, n) < (n - 1 if is_new else n)
		*/
		for x, i in e do if steps[x.from] == r && steps[x.to] < 0 {
			steps[x.to] = r + 1
			is_new = true
		}
		if !is_new do return -1
	}
	return steps[t]
}
