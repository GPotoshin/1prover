package probe

Node :: struct {
	value: int,
	next:  ^Node,
}

/* @Verif
segment :: pred(p: ^Node, q: ^Node) -> bool { p == q || (p != nil && segment(p.next, q)) }

requires segment(p, nil)
ensures result >= 0
*/
walk :: proc(p: ^Node) -> (result: int) {
	result = 0
	return
}
