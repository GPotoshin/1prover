package heap_graphs

import "core:fmt"
import sw "../../../../test/toccata/schorr_waite_via_recursion"

// Each node may have 0,1,2 or 3 edges to any of three nodes or nil.
main :: proc() {
	nodes: [3]sw.Node
	ptr := [4]^sw.Node{nil, &nodes[0], &nodes[1], &nodes[2]}
	for &node in nodes do node.kids = make([dynamic]^sw.Node, 0, 3)
	defer { for &node in nodes do delete(node.kids) }
	// A bijective base-four number describes an ordered child list.
	choices :: 1 + 4 + 16 + 64
	for cfg in 0..<choices * choices * choices {
		x := cfg
		original: [3][3]^sw.Node
		degrees: [3]int
		for &node, i in nodes {
			node.pos, node.black = -1, false
			edges := x % choices
			x /= choices
			clear(&node.kids)
			for j := 0; edges > 0; j += 1 {
				edges -= 1
				original[i][j] = ptr[edges % 4]
				append(&node.kids, original[i][j])
				edges /= 4
			}
			degrees[i] = len(node.kids)
		}
		reachable := [3]bool{true, false, false}
		// Any reachable vertex has a simple path of length at most two.
		for _ in 0..<2 {
			for node, i in nodes {
				if reachable[i] do for edge in node.kids {
					for &n, j in nodes do if edge == &n do reachable[j] = true
				}
			}
		}
		sw.schorr_waite(&nodes[0])
		for node, i in nodes {
			assert(node.black == reachable[i])
			assert(len(node.kids) == degrees[i])
			for edge, j in node.kids do assert(edge == original[i][j])
		}
	}
	fmt.println(choices * choices * choices, "graphs passed")
}
