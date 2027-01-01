package base64

DIGITS :: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

/* @Verif
is_digit :: pred(c: u8) -> bool { number(c) < 64 }
byte_at  :: func(s: string, i: Zahl) -> u8 { s[i] if i < len(s) else 0 }

// The text t is s in base 64: three bytes are four digits, and '=' stands for what comes after the end.
encoding :: pred(s, t: string) -> bool {
	len(t) == (len(s) + 2) / 3 * 4 && forall i in 0..<len(t) / 4 :: is_group(s, t, i)
}
is_group :: pred(s, t: string, i: Zahl) -> bool {
	number(t[4 * i]) == s[3 * i] / 4 && number(t[4 * i + 1]) == s[3 * i] % 4 * 16 + byte_at(s, 3 * i + 1) / 16 &&
	(number(t[4 * i + 2]) == byte_at(s, 3 * i + 1) % 16 * 4 + byte_at(s, 3 * i + 2) / 64 if 3 * i + 1 < len(s) else t[4 * i + 2] == '=') &&
	(number(t[4 * i + 3]) == byte_at(s, 3 * i + 2) % 64 if 3 * i + 2 < len(s) else t[4 * i + 3] == '=')
}
*/

// @Verif requires n < 64
// @Verif ensures result == DIGITS[n] && number(result) == n
digit :: proc(n: u8) -> u8 {
	switch n {
	case 0..=25:  return 'A' + n
	case 26..=51: return 'a' + (n - 26)
	case 52..=61: return '0' + (n - 52)
	case 62:      return '+'
	}
	return '/'
}

// @Verif ensures (result < 64 ==> DIGITS[result] == c) && (c == '=' ==> result == 64)
number :: proc(c: u8) -> u8 {
	switch c {
	case 'A'..='Z': return c - 'A'
	case 'a'..='z': return c - 'a' + 26
	case '0'..='9': return c - '0' + 52
	case '+':       return 62
	case '/':       return 63
	}
	return 64
}

// @Verif ensures encoding(s, result)
encode :: proc(s: string) -> string {
	t := make([]u8, (len(s) + 2) / 3 * 4)
	for i in 0..<len(t) / 4 {
		a := s[3 * i]
		b := s[3 * i + 1] if 3 * i + 1 < len(s) else 0
		c := s[3 * i + 2] if 3 * i + 2 < len(s) else 0
		t[4 * i] = digit(a / 4)
		t[4 * i + 1] = digit(a % 4 * 16 + b / 16)
		t[4 * i + 2] = digit(b % 16 * 4 + c / 64) if 3 * i + 1 < len(s) else '='
		t[4 * i + 3] = digit(c % 64) if 3 * i + 2 < len(s) else '='
	}
	return string(t)
}

/* @Verif
padding :: func(t: string) -> int { 0 if len(t) == 0 || t[len(t) - 1] != '=' else 1 if t[len(t) - 2] != '=' else 2 }

// A text that is the encoding of something. After the last byte there are only zeros.
is_valid :: pred(t: string) -> bool {
	len(t) % 4 == 0 && (forall i in 0..<len(t) - padding(t) :: is_digit(t[i])) &&
	(padding(t) == 1 ==> number(t[len(t) - 2]) % 4 == 0) &&
	(padding(t) == 2 ==> number(t[len(t) - 3]) % 16 == 0)
}

digits_in_group :: lemma(t: string, i, n: Zahl) {
	requires is_valid(t) && 0 <= i && i < len(t) / 4 && n == len(t) / 4 * 3 - padding(t)
	ensures number(t[4*i]) < 64 && number(t[4*i+1]) < 64
	ensures 3*i+1 < n ==> number(t[4*i+2]) < 64
	ensures 3*i+2 < n ==> number(t[4*i+3]) < 64
	ensures 3*i+1 >= n ==> t[4*i+2] == '=' && number(t[4*i+1]) % 16 == 0
	ensures 3*i+2 >= n ==> t[4*i+3] == '='
	ensures 3*i+2 == n ==> number(t[4*i+2]) % 4 == 0
}
*/

// @Verif requires is_valid(t)
// @Verif ensures encoding(result, t)
decode :: proc(t: string) -> string {
	missing := 0
	if len(t) > 0 && t[len(t) - 1] == '=' do missing = 2 if t[len(t) - 2] == '=' else 1
	// @Verif assert missing == padding(t)
	s := make([]u8, len(t) / 4 * 3 - missing)
	// @Verif invariant forall j in 0..<i :: is_group(string(s), t, j)
	for i in 0..<len(t) / 4 {
		// @Verif use digits_in_group(t, i, len(s))
		a, b, c, d := number(t[4 * i]), number(t[4 * i + 1]), number(t[4 * i + 2]), number(t[4 * i + 3])
		s[3 * i] = a * 4 + b / 16
		if 3 * i + 1 < len(s) do s[3 * i + 1] = b % 16 * 16 + c / 4
		if 3 * i + 2 < len(s) do s[3 * i + 2] = c % 4 * 64 + d
	}
	return string(s)
}

/* @Verif
encoding_is_valid :: lemma(s, t: string) {
	requires encoding(s, t)
	ensures is_valid(t)
}

decode_is_unique :: lemma(s, r, t: string) {
	requires encoding(s, t) && encoding(r, t)
	ensures s == r
}

encode_is_unique :: lemma(s, t, u: string) {
	requires encoding(s, t) && encoding(s, u)
	ensures t == u
}
*/

// @Verif ensures result == s
decode_encode :: proc(s: string) -> string { return decode(encode(s)) }
