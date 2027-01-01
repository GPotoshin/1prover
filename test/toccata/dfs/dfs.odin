package dfs

/*
Marks every cell that can be reached from the root. The cells are numbers, left[c] and right[c] are the neighbours of c, and -1 is no cell.
*/

/* @Verif
is_graph :: pred(left, right: []int) -> bool {
	len(left) == len(right) && forall c in 0..<len(left) :: -1 <= left[c] && left[c] < len(left) && -1 <= right[c] && right[c] < len(left)
}
is_path :: pred(left, right: []int, x, y: int) -> bool { 0 <= x && x < len(left) && (x == y || is_path(left, right, left[x], y) || is_path(left, right, right[x], y)) }
is_marked :: pred(marked: []bool, c: int) -> bool { c == -1 || marked[c] }
// Whatever is marked now and wasn't before, its neighbours are marked too.
is_done :: pred(left, right: []int, before, now: []bool) -> bool {
	forall x in 0..<len(left) :: now[x] && !before[x] ==> is_marked(now, left[x]) && is_marked(now, right[x])
}
unmarked :: func(marked: []bool, n: Zahl) -> Nat { 0 if n <= 0 else unmarked(marked, n - 1) + (0 if marked[n - 1] else 1) }
fewer_are_unmarked :: lemma(before, now: []bool, n: Zahl) {
	requires 0 <= n && n <= len(before) && len(now) == len(before) && forall k in 0..<n :: before[k] ==> now[k]
	ensures unmarked(now, n) <= unmarked(before, n) && forall k in 0..<n :: now[k] && !before[k] ==> unmarked(now, n) < unmarked(before, n)
}

paths_are_marked :: lemma(left, right: []int, marked: []bool, x, y: int) {
	requires is_graph(left, right) && len(marked) == len(left) && is_path(left, right, x, y) && marked[x]
	requires forall x in 0..<len(left) :: marked[x] ==> is_marked(marked, left[x]) && is_marked(marked, right[x])
	ensures marked[y]
}
*/

// @Verif requires is_graph(left, right) && len(marked) == len(left) && -1 <= c && c < len(left)
// @Verif ensures forall x in 0..<len(left) :: old(marked)[x] ==> marked[x]
// @Verif ensures forall x in 0..<len(left) :: marked[x] ==> old(marked)[x] || is_path(left, right, c, x)
// @Verif ensures is_done(left, right, old(marked), marked) && is_marked(marked, c)
// @Verif decreases unmarked(marked, len(marked))
dfs :: proc(left, right: []int, marked: []bool, c: int) {
	if c == -1 || marked[c] do return
	marked[c] = true
	dfs(left, right, marked, left[c])
	dfs(left, right, marked, right[c])
}

// @Verif requires is_graph(left, right) && -1 <= root && root < len(left)
// @Verif ensures len(result) == len(left) && forall x in 0..<len(left) :: result[x] == is_path(left, right, root, x)
reachable :: proc(left, right: []int, root: int) -> []bool {
	marked := make([]bool, len(left))
	dfs(left, right, marked, root)
	return marked
}
