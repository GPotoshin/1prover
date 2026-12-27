package fib_memo

/* @Verif
fib :: pred(n: Zahl) -> Nat { 0 if n <= 0 else 1 if n == 1 else fib(n - 1) + fib(n - 2) }
is_right :: pred(memo: map[int]int) -> bool { forall n in memo :: memo[n] == fib(n) }
*/

// @Verif requires is_right(memo^) && 0 <= n && forall k in 0..=n :: fib(k) <= max(int)
// @Verif ensures is_right(memo^) && result == fib(n)
fibonacci :: proc(memo: ^map[int]int, n: int) -> int {
	if n <= 1 do return n
	if known, found := memo[n]; found do return known
	x := fibonacci(memo, n - 1)
	y := fibonacci(memo, n - 2)
	memo[n] = x + y
	return x + y
}
