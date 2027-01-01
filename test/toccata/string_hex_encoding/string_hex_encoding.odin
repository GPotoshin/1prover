package string_hex_encoding

/* @Verif
is_digit :: pred(c: u8) -> bool { '0' <= c && c <= '9' || 'A' <= c && c <= 'F' }
number   :: func(c: u8) -> Zahl { c - '0' if c <= '9' else c - 'A' + 10 }
is_valid :: pred(t: string) -> bool { len(t) % 2 == 0 && forall k in 0..<len(t) :: is_digit(t[k]) }
encoding :: pred(s, t: string) -> bool {
	len(t) == 2 * len(s) && is_valid(t) && forall i in 0..<len(s) :: s[i] == number(t[2 * i]) * 16 + number(t[2 * i + 1])
}
encoding_is_unique :: lemma(r, s, t: string) { requires encoding(r, t) && encoding(s, t) ensures r == s }
*/

// @Verif requires n < 16
// @Verif ensures is_digit(result) && number(result) == n
digit :: proc(n: u8) -> u8 { return n + '0' if n < 10 else n - 10 + 'A' }

// @Verif requires len(s) <= 1 << 60
// @Verif ensures encoding(s, result)
encode :: proc(s: string) -> string {
	t := make([]u8, 2 * len(s))
	for i in 0..<len(s) do t[2 * i], t[2 * i + 1] = digit(s[i] / 16), digit(s[i] % 16)
	return string(t)
}

// @Verif requires is_digit(c)
// @Verif ensures result == number(c)
value :: proc(c: u8) -> u8 { return c - '0' if c <= '9' else c - 'A' + 10 }

// @Verif requires is_valid(t)
// @Verif ensures encoding(result, t)
decode :: proc(t: string) -> string {
	s := make([]u8, len(t) / 2)
	for i in 0..<len(s) do s[i] = value(t[2 * i]) * 16 + value(t[2 * i + 1])
	return string(s)
}

// @Verif requires len(s) <= 1 << 60
decode_encode :: proc(s: string) { assert(decode(encode(s)) == s) }
