package lc020

/* @Verif
matches :: pred(open: u8, close: u8) -> bool {
	(open == '(' && close == ')') || (open == '[' && close == ']') || (open == '{' && close == '}')
}

is_valid_range :: pred(s: []u8, l: int, r: int) -> bool {
	l == r || (
		l < r && (
			(matches(s[l], s[r - 1]) && is_valid_range(s, l + 1, r - 1)) ||
			(exists k in (l + 1)..<r :: is_valid_range(s, l, k) && is_valid_range(s, k, r))
		)
	)
}
*/

/* @Verif
requires forall k in 0..<len(s) :: s[k] == '(' || s[k] == ')' || s[k] == '[' || s[k] == ']' || s[k] == '{' || s[k] == '}'
ensures result == is_valid_range(s, 0, len(s))
*/
is_valid_parens :: proc(s: []u8) -> bool {
	stack: [dynamic]u8
	for ch in s {
		if ch == '(' || ch == '[' || ch == '{' {
			append(&stack, ch)
		} else {
			if len(stack) == 0 {
				return false
			}
			top := stack[len(stack) - 1]
			pop(&stack)
			if !((top == '(' && ch == ')') || (top == '[' && ch == ']') || (top == '{' && ch == '}')) {
				return false
			}
		}
	}
	return len(stack) == 0
}
