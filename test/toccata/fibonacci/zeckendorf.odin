package fibonacci

// Every number is the sum of Fibonacci numbers that aren't next to each other, and there is only one way to do that.

// @Verif requires 0 <= x && 2 * Zahl(x) <= max(int)
// @Verif ensures exists k: Nat :: fib(k) <= x && x < result && result == fib(k + 1)
smallest_above :: proc(x: int) -> int {
	a, b := 0, 1
	// @Verif ghost k := 0
	// @Verif invariant a <= x && a == fib(k) && b == fib(k + 1)
	for b <= x {
		a, b = b, a + b
		// @Verif ghost k += 1
	}
	return b
}

// @Verif requires 0 < x && 2 * Zahl(x) <= max(int)
// @Verif ensures 2 <= k && 0 < number && number == fib(k) && number <= x && x < fib(k + 1)
greatest_below :: proc(x: int) -> (k, number: int) {
	a, b := 1, 1
	k = 1
	// @Verif invariant k <= b + 1 && a <= x && a == fib(k) && b == fib(k + 1)
	for b <= x {
		a, b = b, a + b
		k += 1
	}
	return k, a
}

/* @Verif
// Only numbers from 'from' on, without neighbours, and the smallest one is first.
is_sparse :: pred(from: Zahl, l: ^List) -> bool { l == nil || from <= l.n && is_sparse(l.n + 2, l.next) }
*/

// @Verif requires 0 <= n && 2 * Zahl(n) <= max(int)
// @Verif ensures is_sparse(2, result) && sum(result) == n
zeckendorf :: proc(n: int) -> ^List {
	x := n
	l: ^List
	// @Verif invariant (l == nil || x < fib(l.n - 1))
	for x > 0 {
		k, number := greatest_below(x)
		x -= number
		l = new_clone(List{k, l})
	}
	return l
}

// The same in one go: the numbers go up to n and then down again.
// @Verif requires 0 <= n && 2 * Zahl(n) <= max(int)
// @Verif ensures is_sparse(2, result) && sum(result) == n
zeckendorf_fast :: proc(n: int) -> ^List {
	if n == 0 do return nil
	k, a, b, x := 1, 1, 1, n
	// @Verif invariant k <= b + 1 && a == fib(k) && b == fib(k + 1)
	for b <= n {
		a, b = b, a + b
		k += 1
	}
	l: ^List
	// @Verif invariant 0 <= x && x < b && a == fib(k) && b == fib(k + 1) && is_sparse(2, l) && x + sum(l) == n
	// @Verif invariant l == nil || k < l.n && x < fib(l.n - 1)
	for x > 0 {
		if a <= x {
			x -= a
			l = new_clone(List{k, l})
		}
		k -= 1
		a, b = b - a, a
	}
	return l
}
