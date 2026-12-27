package advent

// The next password that follows the rules. A password has 8 letters, here 0 to 25, and counts like a number with 8 digits.

Password :: [8]int

// i, l and o look like digits
// @Verif ensures result == exists i in 0..<3 :: int("ilo"[i]) == letter + 'a'
is_confusing :: proc(letter: int) -> bool { return letter == 'i' - 'a' || letter == 'l' - 'a' || letter == 'o' - 'a' }

/* @Verif
number :: pred(p: Password) -> Zahl { ((((((Zahl(p[0]) * 26 + p[1]) * 26 + p[2]) * 26 + p[3]) * 26 + p[4]) * 26 + p[5]) * 26 + p[6]) * 26 + p[7] }
has_letters :: pred(p: Password) { forall i in 0..<8 :: 0 <= p[i] && p[i] < 26 }
is_good :: pred(p: Password) {
	(forall i in 0..<8 :: !is_confusing(p[i])) &&
	(exists i in 0..<6 :: p[i + 1] == p[i] + 1 && p[i + 2] == p[i] + 2) &&
	(exists i in 0..<7, j in 0..<7 :: p[i] == p[i + 1] && p[j] == p[j + 1] && p[i] != p[j])
}
*/

// @Verif requires has_letters(p) && number(p) < 26 * 26 * 26 * 26 * 26 * 26 * 26 * 26 - 1
// @Verif ensures has_letters(result) && number(result) == number(p) + 1
following :: proc(p: Password) -> Password {
	p := p
	for i := 7; i >= 0; i -= 1 {
		if p[i] < 25 {
			p[i] += 1
			return p
		}
		p[i] = 0
	}
	return p
}

// @Verif requires has_letters(p)
// @Verif ensures result == is_good(p)
is_good_password :: proc(p: Password) -> bool {
	for letter in p do if is_confusing(letter) do return false
	straight, pairs, last := false, 0, -1
	for i in 0..<6 do if p[i] + 1 == p[i + 1] && p[i] + 2 == p[i + 2] do straight = true
	for i in 0..<7 do if p[i] == p[i + 1] {
		if last == -1 do last = p[i]
		else if p[i] != last do pairs = 1
	}
	return straight && pairs > 0
}
