package probe

Disk :: struct {
	size: int,
	next: ^Disk,
}

Bay :: struct {
	rod: ^Disk,
}

/* @Verif
requires b != nil
ensures b.rod != nil
*/
add :: proc(b: ^Bay) {
	b.rod = &Disk{3, b.rod}
}
