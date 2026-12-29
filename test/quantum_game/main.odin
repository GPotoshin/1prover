package quantum_game

import "core:fmt"

Game_State :: struct {
	board: [14]u8,
	turn: u8,
}

who_wins :: proc(gs: Game_State) -> u8 {
	return 0
}

Position :: struct { pos: [2]u8,
	spin: u8,
}

encode :: proc(p: Position) -> u8 {
	return p.pos.x + p.pos.y*6 + p.spin*36
}

decode :: proc(c: u8) -> Position {
	return {{c%6, (c/6)%6}, c/36}
}

/* @Verif
inverse :: lemma(p: Position, c: u8) {
	requires p.spin in 0..<1 && p.pos.x in 0..<6 && p.pos.y in 0..<6 && c in 0..<(6*6*6)
	ensures decode(encode(p)) == p && encode(decode(c)) == c
}
*/


main :: proc() {

}
