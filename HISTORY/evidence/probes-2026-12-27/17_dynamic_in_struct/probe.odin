package probe

Node :: struct {
	kids:  [dynamic]^Node,
	black: bool,
}

Marking :: struct {
	t: ^Node,
	p: ^Node,
}

/* @Verif
requires m != nil
ensures true
*/
body :: proc(m: ^Marking) {
	m.t = nil
}
