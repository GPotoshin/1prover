package probe

Node :: struct {
	value: int,
	next:  ^Node,
}

/* @Verif
requires p != nil
ensures p.value == 1
*/
set_value :: proc(p: ^Node) {
	p.value = 1
}

/* @Verif
requires p != nil && q != nil
ensures p.next == q
*/
link :: proc(p, q: ^Node) {
	p.next = q
}
