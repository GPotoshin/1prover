package advent

// Which texts are nice?

// @Verif ensures result == exists i in 0..<5 :: "aeiou"[i] == c
is_vowel :: proc(c: u8) -> bool { return c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u' }

/* @Verif
vowels :: func(text: string, n: int) -> int { 0 if n <= 0 else vowels(text, n - 1) + (1 if is_vowel(text[n - 1]) else 0) }

is_bad_pair :: pred(a, b: u8) { a == 'a' && b == 'b' || a == 'c' && b == 'd' || a == 'p' && b == 'q' || a == 'x' && b == 'y' }
*/

// @Verif ensures result == (vowels(text, len(text)) >= 3 && (exists i in 1..<len(text) :: text[i - 1] == text[i]) && !exists i in 1..<len(text) :: is_bad_pair(text[i - 1], text[i]))
is_nice :: proc(text: string) -> bool {
	count := 0
	has_double := false
	for c, i in transmute([]u8)text {
		if is_vowel(c) do count += 1
		if i == 0 do continue
		before := text[i - 1]
		if before == c do has_double = true
		switch before {
		case 'a', 'c', 'p', 'x': if c == before + 1 do return false
		}
	}
	return count >= 3 && has_double
}

// The new rules: a pair that is there twice without overlapping, and a letter that repeats with one between
// @Verif ensures result == ((exists i in 0..<len(text) - 1, j in i + 2..<len(text) - 1 :: text[i] == text[j] && text[i + 1] == text[j + 1]) && exists i in 2..<len(text) :: text[i - 2] == text[i])
is_really_nice :: proc(text: string) -> bool {
	has_pair, has_repeat := false, false
	for i in 0..<len(text) {
		if i >= 2 && text[i - 2] == text[i] do has_repeat = true
		for j := i + 2; j + 1 < len(text); j += 1 {
			if text[i] == text[j] && text[i + 1] == text[j + 1] do has_pair = true
		}
	}
	return has_pair && has_repeat
}
