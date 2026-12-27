package fibonacci

/* @Verif
fib :: pred(n: Zahl) -> Nat { 0 if n <= 0 else 1 if n == 1 else fib(n - 1) + fib(n - 2) }
grows :: lemma(k, n: Zahl) { requires k <= n ensures fib(k) <= fib(n) }
*/

// @Verif requires 0 <= n && fib(Zahl(n) + 1) <= max(int)
// @Verif ensures result == fib(n)
by_loop :: proc(n: int) -> int {
	x, y := 0, 1
	for _ in 0..<n do x, y = y, x + y
	return x
}

// a and b are the numbers at some place, and these are the ones k places later.
// @Verif ghost at: Nat
// @Verif requires 0 <= k && a == fib(at) && b == fib(at + 1) && fib(at + Zahl(k) + 1) <= max(int)
// @Verif ensures result == fib(old(at) + k)
continue_from :: proc(a, b, k: int) -> int {
	if k == 0 do return a
	// @Verif ghost at += 1
	return continue_from(b, a + b, k - 1)
}

// @Verif requires 0 <= n && fib(Zahl(n) + 1) <= max(int)
// @Verif ensures result == fib(n)
by_recursion :: proc(n: int) -> int {
	// @Verif ghost at = 0
	return continue_from(0, 1, n)
}

// With a list of what is still to add
List :: struct {
	n: int,
	next: ^List,
}

/* @Verif
sum :: pred(l: ^List) -> Nat { 0 if l == nil else fib(l.n) + sum(l.next) }
work :: pred(l: ^List) -> Nat { 0 if l == nil else power_of_3(l.n) + work(l.next) }
power_of_3 :: pred(n: Zahl) -> Nat { 1 if n <= 0 else 3 * power_of_3(n - 1) }
*/

// @Verif requires acc >= 0 && acc + sum(l) <= max(int)
// @Verif ensures result == acc + sum(l)
// @Verif decreases work(l)
sum_of_list :: proc(acc: int, l: ^List) -> int {
	if l == nil do return acc
	if l.n <= 1 do return sum_of_list(acc + max(l.n, 0), l.next)
	return sum_of_list(acc, new_clone(List{l.n - 1, new_clone(List{l.n - 2, l.next})}))
}

// @Verif requires 0 <= n && fib(n) <= max(int)
// @Verif ensures result == fib(n)
by_list :: proc(n: int) -> int { return sum_of_list(0, new_clone(List{n, nil})) }
