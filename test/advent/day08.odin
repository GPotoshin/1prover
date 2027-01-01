package advent

// How long is a text with quotes and escapes, and how long is it without, or with even more of them?

/* @Verif
step_at :: func(text: string, i: int) -> int { 1 if text[i] != '\\' else 4 if text[i + 1] == 'x' else 2 }

// from the i-th byte to the quote at the end
characters :: func(text: string, i: int) -> Nat { decreases len(text) - i 0 if i < 0 || i >= len(text) - 1 else 1 + characters(text, i + step_at(text, i)) }

encoded :: func(text: string, n: int) -> int { 0 if n <= 0 else encoded(text, n - 1) + (2 if text[n - 1] == '\\' || text[n - 1] == '"' else 1) }
*/

// @Verif ensures result == characters(text, 1)
length_in_memory :: proc(text: string) -> int {
	count := 0
	for i := 1; i < len(text) - 1; count += 1 {
		switch {
		case text[i] != '\\': i += 1
		case text[i + 1] == 'x': i += 4
		case: i += 2
		}
	}
	return count
}

// @Verif ensures result == encoded(text, len(text)) + 2
length_encoded :: proc(text: string) -> int {
	count := 2
	for c in transmute([]u8)text do count += 2 if c == '\\' || c == '"' else 1
	return count
}
