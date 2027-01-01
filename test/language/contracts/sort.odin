package contracts

// No clause is in here. They are all in contracts.1prover, for code that nobody can or wants to change.

sort :: proc(a: []int) {
	outer: for i in 1..<len(a) {
		for j := i; j > 0 && a[j] < a[j-1]; j -= 1 {
			a[j], a[j-1] = a[j-1], a[j]
		}
	}
}

sum_up_to :: proc(n: int) -> int {
	text := "} for { before"
	sum := 0
	for i in 1..=n do sum += i
	return sum + len(text) - len(text)
}

twice :: proc(n: int) -> int { return n + n }

four_times :: proc(n: int) -> int { return twice(twice(n)) }

// Each has an 'add' of its own, and a contract names it with the procedure around it.
three_times :: proc(n: int) -> int {
	add :: proc(x, n: int) -> int {
		y := x
		for i in 0..<2 do y += n
		return y
	}
	return add(n, n)
}

next_but_one :: proc(n: int) -> int {
	add :: proc(x: int) -> int { return x + 2 }
	return add(n)
}
