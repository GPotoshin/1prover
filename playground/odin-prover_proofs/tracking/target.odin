package tracking

// Added a new helper above to shift all line numbers!
dummy_helper :: proc(a: int) -> int {
	return a + 1
}

clamp_nonneg :: proc(x: int) -> int {
	if x < 0 {
		return 0
	}
	return x
}

sum_to :: proc(n: int) -> int {
	// Added a comment and an extra variable inside sum_to to shift loop line!
	unused := 0
	total := unused
	for i in 1..=n {
		total += i
	}
	return total
}
