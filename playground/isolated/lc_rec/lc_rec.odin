package lc_rec

Node :: struct {
	val: int,
	left: ^Node,
	right: ^Node,
}

/* @Verif
fib_spec :: pred(n: int) -> Zahl {
	0 if n <= 0 else (1 if n == 1 else fib_spec(n - 1) + fib_spec(n - 2))
}

tree_depth :: pred(t: ^Node) -> int {
	0 if t == nil else (1 + (tree_depth(t.left) if tree_depth(t.left) >= tree_depth(t.right) else tree_depth(t.right)))
}

tree_size :: pred(t: ^Node) -> Zahl {
	0 if t == nil else 1 + tree_size(t.left) + tree_size(t.right)
}
*/

/* @Verif
requires 0 <= n && n <= 80
ensures Zahl(result) == fib_spec(n)
*/
climb_stairs_fib :: proc(n: int) -> int {
	if n <= 1 {
		return n
	}
	a := 0
	b := 1
	/* @Verif
	invariant 2 <= i && i <= n + 1
	invariant Zahl(a) == fib_spec(i - 2)
	invariant Zahl(b) == fib_spec(i - 1)
	invariant 0 <= a && a <= b
	*/
	for i in 2..=n {
		a, b = b, a + b
	}
	return b
}

/* @Verif
requires 0 <= n && n <= 30
ensures Zahl(result) == fib_spec(n)
*/
fib_rec :: proc(n: int) -> int {
	if n <= 1 {
		return n
	}
	return fib_rec(n - 1) + fib_rec(n - 2)
}

/* @Verif
ensures result == tree_depth(t)
ensures Zahl(result) <= tree_size(t)
*/
max_depth :: proc(t: ^Node) -> int {
	if t == nil {
		return 0
	}
	l := max_depth(t.left)
	r := max_depth(t.right)
	return 1 + (l if l >= r else r)
}
