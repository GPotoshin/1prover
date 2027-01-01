package equality_up_to_spaces

/* @Verif
without_spaces :: func(s: string) -> string { "" if s == "" else without_spaces(s[1:]) if s[0] == ' ' else s[:1] + without_spaces(s[1:]) }
*/

// @Verif ensures result == (without_spaces(x) == without_spaces(y))
equal_up_to_spaces :: proc(x, y: string) -> bool {
	i, j := 0, 0
	for i < len(x) || j < len(y) {
		switch {
		case i < len(x) && x[i] == ' ': i += 1
		case j < len(y) && y[j] == ' ': j += 1
		case i == len(x) || j == len(y) || x[i] != y[j]: return false
		case:
			i += 1
			j += 1
		}
	}
	return true
}
