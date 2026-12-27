package advent

// A circuit of gates with 16 bits. Each one only uses wires from before it.

Operation :: enum { Signal, And, Or, Left, Right, Not }

Gate :: struct {
	operation: Operation,
	a, b: int, // wires, or how far to shift
	signal: u16,
}

/* @Verif
output :: pred(g: Gate, wires: map[int]u16) -> u16 {
	switch g.operation {
	case .Signal: g.signal
	case .And: wires[g.a] & wires[g.b]
	case .Or: wires[g.a] | wires[g.b]
	case .Left: wires[g.a] << g.b
	case .Right: wires[g.a] >> g.b
	case .Not: ~wires[g.a]
	}
}
is_sorted :: pred(gates: []Gate) {
	forall i in 0..<len(gates) :: 0 <= gates[i].a && 0 <= gates[i].b && (gates[i].operation == .Signal || gates[i].a < i && (gates[i].b < i || gates[i].operation != .And && gates[i].operation != .Or))
}
*/

// @Verif requires len(wires) == len(gates) && is_sorted(gates)
// @Verif ensures forall i in 0..<len(gates) :: wires[i] == output(gates[i], wires)
run_circuit :: proc(gates: []Gate, wires: []u16) {
	for g, i in gates {
		switch g.operation {
		case .Signal: wires[i] = g.signal
		case .And:    wires[i] = wires[g.a] & wires[g.b]
		case .Or:     wires[i] = wires[g.a] | wires[g.b]
		case .Left:   wires[i] = wires[g.a] << uint(g.b)
		case .Right:  wires[i] = wires[g.a] >> uint(g.b)
		case .Not:    wires[i] = ~wires[g.a]
		}
	}
}
