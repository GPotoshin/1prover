package main

import "core:fmt"
import "core:strings"

/*
A tree is printed with every child below its parent, and the children next to each other:

	Rel(Eq:4)
	|
	Ident(0)--Int(5)
*/

// Every printed line, nodes are on the even ones and '|' on the odd ones.
Tree_Rows :: [dynamic]strings.Builder

print_ast :: proc(node: ^Ast_Node) {
	add_node :: proc(rows: ^Tree_Rows, node: ^Ast_Node, depth, column: int) -> (right: int) {
		text := fmt.tprintf("%v(%d)", node.type, node.pos) if node.id == .None else fmt.tprintf("%v(%v:%d)", node.type, node.id, node.pos)
		add_text(rows, 2*depth, column, text, ' ')
		right = column + len(text)
		child_right := column
		for child, i in node.children {
			if i == 0 do add_text(rows, 2*depth + 1, column, "|", ' ')
			start := column if i == 0 else child_right + 2
			if i > 0 do add_text(rows, 2*depth + 2, start, "", '-')
			child_right = add_node(rows, child, depth + 1, start)
		}
		return max(right, child_right)
	}
	add_text :: proc(rows: ^Tree_Rows, row, column: int, text: string, filler: byte) {
		for len(rows) <= row do append(rows, strings.builder_make(context.temp_allocator))
		for strings.builder_len(rows[row]) < column do strings.write_byte(&rows[row], filler)
		strings.write_string(&rows[row], text)
	}
	begin_scratch()
	rows := make(Tree_Rows, context.temp_allocator)
	if node != nil do add_node(&rows, node, 0, 0)
	for row in rows do log_line("%s", strings.to_string(row))
}
