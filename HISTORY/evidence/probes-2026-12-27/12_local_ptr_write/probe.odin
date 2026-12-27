package probe

Node :: struct {
	value: int,
	next:  ^Node,
}

/* @Verif
requires p != nil && q != nil
ensures p.next == q
*/
link_local :: proc(p, q: ^Node) {
	prev := p
	prev.next = q
}

/* @Verif
requires p != nil && q != nil
ensures p.next.next == q
*/
link_chained :: proc(p, q: ^Node) {
	p.next.next = q
}
