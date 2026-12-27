package advent

// Replaces a piece of a molecule by another one.

/* @Verif
is_there :: pred(text, piece: []u8, start: int) { 0 <= start && start + len(piece) <= len(text) && forall i in 0..<len(piece) :: text[start + i] == piece[i] }
*/

// @Verif requires 0 <= start && start <= len(text)
// @Verif ensures result == is_there(text, piece, start)
has_piece :: proc(text, piece: []u8, start: int) -> bool {
	if start + len(piece) > len(text) do return false
	for c, i in piece do if text[start + i] != c do return false
	return true
}

// @Verif requires start <= len(text) && is_disjoint(text, piece, other, made) && is_there(text, piece, start) && len(made) == len(text) - len(piece) + len(other)
// @Verif ensures forall i in 0..<start :: made[i] == text[i]
// @Verif ensures is_there(made, other, start)
// @Verif ensures forall i in start + len(piece)..<len(text) :: made[i - len(piece) + len(other)] == text[i]
replace :: proc(text, piece, other: []u8, start: int, made: []u8) {
	for i in 0..<start do made[i] = text[i]
	for c, i in other do made[start + i] = c
	for i in start + len(piece)..<len(text) do made[i - len(piece) + len(other)] = text[i]
}
