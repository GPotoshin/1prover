package advent

// Brackets are an elevator: '(' goes one floor up and ')' one down.

/* @Verif
floor :: func(moves: string, n: int) -> int { 0 if n <= 0 else floor(moves, n - 1) + (1 if moves[n - 1] == '(' else -1) }
*/

// @Verif ensures result == floor(moves, len(moves))
last_floor :: proc(moves: string) -> int {
	at := 0
	for i in 0..<len(moves) do at += 1 if moves[i] == '(' else -1
	return at
}

// How many moves does it take to get to the cellar? 0 if it never does.
// @Verif ensures result == 0 ==> forall n in 1..=len(moves) :: floor(moves, n) >= 0
// @Verif ensures 0 <= result && result <= len(moves)
// @Verif ensures result != 0 ==> floor(moves, result) == -1 && forall n in 1..<result :: floor(moves, n) >= 0
first_in_cellar :: proc(moves: string) -> int {
	at := 0
	for i in 0..<len(moves) {
		at += 1 if moves[i] == '(' else -1
		if at < 0 do return i + 1
	}
	return 0
}
