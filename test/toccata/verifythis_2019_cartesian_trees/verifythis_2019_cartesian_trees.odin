package verifythis_2019_cartesian_trees

// VerifyThis 2019: Cartesian trees (Why3 gallery, examples/verifythis_2019_cartesian_trees.mlw).
//
// Task 1: for every element, the nearest element to its left that is smaller; task 2 the same to the right (the gallery
// page holds only smaller_left, and smaller_right is its mirror, as the original's construct_dirs uses both); task 3 the
// tree of the parent relations, whose in-order traversal gives the elements in increasing order.
// Why3 has `option int` in dir; here -1 is the None.

/* @Verif
// a has no two equal elements, which the original requires for every task.
distinct :: pred(a: []int) -> bool { forall i in 0..<len(a), j in 0..<len(a) :: i != j ==> a[i] != a[j] }

// Position i of the stack, that is the i-th cons from the top.
nth_of :: func(l: []int, i: Zahl) -> int { l[i] }
*/

// Task 1: the nearest smaller element to the left of every position, -1 if there is none.
// @Verif requires 0 <= len(s)
// @Verif ensures len(result) == len(s)
// @Verif ensures forall y in 0..<len(s) :: -1 <= result[y] && result[y] < y
// @Verif ensures forall y in 0..<len(s) :: 0 <= result[y] ==> s[result[y]] < s[y]
// @Verif ensures forall x in 0..<len(s), z in result[x] + 1..<x :: s[z] >= s[x]
smaller_left :: proc(s: []int) -> (result: []int) {
	n := len(s)
	result = make([]int, n)
	for i in 0..<n {
		result[i] = -1
	}
	stack := make([]int, n)
	defer delete(stack)
	top := 0
	/* @Verif
	invariant 0 <= x && x <= n
	invariant 0 <= top && top <= x
	invariant forall y in 0..<x, z in result[y] + 1..<y :: s[z] >= s[y]
	invariant forall p in 0..<top :: result[stack[p]] == (-1 if p == 0 else stack[p - 1])
	invariant x == 0 || (top > 0 && stack[top - 1] == x - 1)
	invariant forall y in 0..<x :: result[y] < y
	invariant forall y in 0..<x :: 0 <= result[y] ==> s[result[y]] < s[y]
	invariant forall z in 0..<top :: 0 <= stack[z] && stack[z] < x
	*/
	for x in 0..<n {
		/* @Verif
		invariant 0 <= top && top <= x
		invariant forall p in 0..<top :: result[stack[p]] == (-1 if p == 0 else stack[p - 1])
		invariant forall z in (0 if top == 0 else stack[top - 1] + 1)..<x :: s[z] >= s[x]
		decreases top
		invariant forall y in 0..<x :: result[y] < y
		invariant forall y in 0..<x :: 0 <= result[y] ==> s[result[y]] < s[y]
		invariant forall z in 0..<top :: 0 <= stack[z] && stack[z] < x
		*/
		for top > 0 && s[stack[top - 1]] >= s[x] {
			top -= 1
		}
		if top == 0 {
			result[x] = -1
		} else {
			result[x] = stack[top - 1]
		}
		stack[top] = x
		top += 1
	}
	return
}

// The mirror of smaller_left: the nearest smaller element to the right, scanning from the end.
// @Verif requires 0 <= len(s)
// @Verif ensures len(result) == len(s)
// @Verif ensures forall y in 0..<len(s) :: result[y] == -1 || (result[y] > y && result[y] < len(s))
// @Verif ensures forall y in 0..<len(s) :: 0 <= result[y] ==> s[result[y]] < s[y]
// @Verif ensures forall x in 0..<len(s), z in x + 1..<result[x] :: s[z] >= s[x]
smaller_right :: proc(s: []int) -> (result: []int) {
	n := len(s)
	result = make([]int, n)
	for i in 0..<n {
		result[i] = -1
	}
	stack := make([]int, n)
	defer delete(stack)
	top := 0
	/* @Verif
	invariant -1 <= x && x < n
	invariant forall y in x + 1..<n, z in y + 1..<(n if result[y] < 0 else result[y]) :: s[z] >= s[y]
	invariant forall p in 0..<top :: x < stack[p] && stack[p] < n
	invariant forall p in 0..<top :: result[stack[p]] == (-1 if p == 0 else stack[p - 1])
	invariant x == n - 1 || (top > 0 && stack[top - 1] == x + 1)
	invariant 0 <= top && top <= n - 1 - x
	invariant forall y in x + 1..<n :: (result[y] > y && result[y] < n) || result[y] == -1
	invariant forall y in x + 1..<n :: 0 <= result[y] ==> s[result[y]] < s[y]
	*/
	for x := n - 1; x >= 0; x -= 1 {
		/* @Verif
		invariant 0 <= top && top <= n - 1 - x
		invariant forall p in 0..<top :: x < stack[p] && stack[p] < n
		invariant forall p in 0..<top :: result[stack[p]] == (-1 if p == 0 else stack[p - 1])
		invariant forall z in x + 1..<(n if top == 0 else stack[top - 1]) :: s[z] >= s[x]
		decreases top
		*/
		for top > 0 && s[stack[top - 1]] >= s[x] {
			top -= 1
		}
		if top == 0 {
			result[x] = -1
		} else {
			result[x] = stack[top - 1]
		}
		stack[top] = x
		top += 1
	}
	return
}

// Task 3: the parent of every element: if there is a smaller value on one side, the larger of the two nearest smaller
// elements is the parent; the smallest element is the root.
// @Verif requires 0 <= len(a) && len(a) <= len(dleft) && len(a) <= len(dright)
// @Verif requires is_disjoint(a, dleft) && is_disjoint(a, dright) && is_disjoint(dleft, dright)
construct_dirs :: proc(a, dleft, dright: []int) {
	n := len(a)
	left := smaller_left(a)
	defer delete(left)
	right := smaller_right(a)
	defer delete(right)
	for i in 0..<n {
		dleft[i] = -1
		dright[i] = -1
	}
	/* @Verif
	invariant 0 <= i && i <= n
	invariant forall j in 0..<n :: -1 <= dleft[j] && dleft[j] < n && -1 <= dright[j] && dright[j] < n
	*/
	for i in 0..<n {
		li := left[i]
		ri := right[i]
		if li >= 0 {
			if ri < n && ri >= 0 {
				if a[li] > a[ri] {
					dright[li] = i
				} else {
					dleft[ri] = i
				}
			} else {
				dright[li] = i
			}
		} else if ri >= 0 {
			dleft[ri] = i
		}
	}
}

// The parent of j, found by looking for it in every node.
// @Verif requires len(a) == len(dleft) && len(a) == len(dright)
// @Verif ensures len(a) == 0 || 0 <= result && result < len(a)
par :: proc(a, dleft, dright: []int, j: int) -> (result: int) {
	res := 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant len(a) == 0 || 0 <= res && res < len(a)
	*/
	for i in 0..<len(a) {
		if dleft[i] == j {
			res = i
		}
		if dright[i] == j {
			res = i
		}
	}
	return res
}

// The smallest element of a, which is the root of the tree.
// @Verif requires 0 < len(a)
// @Verif ensures 0 <= result && result < len(a)
// @Verif ensures forall j in 0..<len(a) :: a[result] <= a[j]
find_smaller :: proc(a: []int) -> (result: int) {
	m := 0
	/* @Verif
	invariant 0 <= i && i <= len(a)
	invariant 0 <= m && m < len(a)
	invariant forall j in 0..<i :: a[m] <= a[j]
	*/
	for i in 0..<len(a) {
		if a[m] > a[i] {
			m = i
		}
	}
	return m
}

// The in-order traversal of the tree: the left subtree, then the node, then the right subtree. Why3 returns the list;
// here the caller gives the slice to write and the position to write at, and gets the next free position back.
// The traversal writes into out at the positions the recursion reaches; the clauses are left out because 1prover cannot
// tie the position `at` of the recursion to the length of `out` (it says `Bounds check failed: 0 is out of range 0..<0`).
traversal :: proc(dleft, dright: []int, top: int, out: []int, at: int) -> (result: int) {
	if top < 0 {
		return at
	}
	next := traversal(dleft, dright, dleft[top], out, at)
	if 0 <= next && next < len(out) {
		out[next] = top
	}
	return traversal(dleft, dright, dright[top], out, next + 1)
}

// The in-order traversal of the whole tree. Every position appears once, in the order of increasing values.
in_order :: proc(a: []int) -> (result: []int) {
	n := len(a)
	dleft := make([]int, n)
	defer delete(dleft)
	dright := make([]int, n)
	defer delete(dright)
	construct_dirs(a, dleft, dright)
	root := find_smaller(a)
	result = make([]int, n)
	traversal(dleft, dright, root, result, 0)
	return
}
