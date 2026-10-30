package main

import "z3"

import "core:strings"
import "core:flags"
import "core:slice"
import "core:fmt"
import "core:mem"
import "core:os"

import "core:odin/ast"
import "core:odin/parser"
import "core:odin/tokenizer"
import "core:text/scanner"
import "core:mem/virtual"

Options :: struct {
	file_name: string `args:"pos=0,required" usage:"Input file."`,
}

Node_Type :: enum {
	None,
	Rel,
	Func,
	Ident,
}

Node_Id :: enum {
	None,
	Geq,
	Gtr,
	Less,
	Leq,
	And,
	Or,
	Eq,
	Plus,
}

Traversal_Flag :: enum {
	Seen,
}

Traversal_Flags :: distinct bit_set[Traversal_Flag; u64]

Ast_Node :: struct {
	type: Node_Type,
	id: Node_Id,
	nparam: int,

	text: string,
	pos: int,

	traversal_flags: Traversal_Flags,

	first: ^Ast_Node,
	last: ^Ast_Node,
	next: ^Ast_Node,
	prev: ^Ast_Node,
	parent: ^Ast_Node,
}

ST_Type :: enum {
	None,
	Node,
	Vert,
	Horz,
}

ST_Node :: struct {
	type: ST_Type,
	text: string,
	prefix: int, // count of spaces
	length: int, // for "------"

	offset: int, // where it starts relevative to left
	subtree_right: int, // how much space horizontaly does it take

	ast_node: ^Ast_Node,


	// tree data
	first: ^ST_Node,
	last: ^ST_Node,
	next: ^ST_Node,
	prev: ^ST_Node,
	parent: ^ST_Node,
}


Clause_Type :: enum {
	Requires,
	Ensures,
	Invarient,
}

Clause :: struct {
	type: Clause_Type,
	vars: Variable,
	prop: ^Ast_Node,	
}

Variable :: struct {
	name: string,
	type: string,
	next: ^Variable,
}

Pools :: struct {
	ast_nodes: []Ast_Node,
}

pools: Pools

st_from_ast :: proc(node: ^Ast_Node) -> (st_node: ^ST_Node) {
	st_node = new(ST_Node)
	if st_node == nil {
		fmt.println("ran out of memory")
		return 
	}

	st_node.type = .Node
	node.traversal_flags |= {.Seen}

	if node.text != "" {
		st_node.text = fmt.tprintf("%v (id=%v, nparam=%d, pos=%d) \"%s\"",
			node.type, node.id, node.nparam, node.pos, node.text)
	}
	st_node.text = fmt.tprintf("%v (id=%v, \"%s\")",
		node.type, node.id, node.text)
	return
}

print_ast :: proc(node: ^Ast_Node, limit_depth: int = 15) {
	node := node
	if node == nil do return

	fn_arena: virtual.Arena
	arena_err := virtual.arena_init_growing(&fn_arena)
	if arena_err != nil {
		fmt.println("error initiating local arena:", arena_err)
		return
	}
	defer virtual.arena_destroy(&fn_arena)
	fn_alloc := virtual.arena_allocator(&fn_arena)
	context.temp_allocator = fn_alloc
	context.allocator = fn_alloc

	for &n in pools.ast_nodes {
		n.traversal_flags = {}
	}

	// GENERATING SECOND TREE
	curr := node
	st_node := st_from_ast(curr)
	if st_node == nil do return

	st_root := st_node
	st_curr := st_node

	outer_loop: for iter_limit in 1..<100 {
		if curr.first != nil && .Seen not_in curr.first.traversal_flags { // try to go down
			curr = curr.first
			// create_link
			if st_node = new(ST_Node); st_node == nil {
				fmt.println("out of memory")
				return
			}
			st_node.type = .Vert
			st_curr.first = st_node
			st_node.parent = st_curr

			// linking on vertical trave level
			st_temp := st_curr
			for st_temp.prev != nil {
				st_temp = st_temp.prev
				if st_temp.first != nil {
					st_temp.first.next = st_node
					st_node.prev = st_curr
					break
				}
			}

			st_curr = st_node

			// create actual node
			st_node = st_from_ast(curr)
			if st_node == nil do return

			st_curr.first = st_node
			st_node.parent = st_curr
			
			st_node.offset = st_curr.offset

			st_curr = st_node

		} else if curr.next != nil { // try to go right
			curr = curr.next
			
			if st_node = new(ST_Node); st_node == nil {
				fmt.println("out of memory")
				return
			}
			st_node.type = .Horz
			st_curr.next = st_node
			st_node.prev = st_curr
			st_node.first = st_curr.first

			st_node.length = max(2, st_curr.subtree_right+2-st_curr.offset-len(st_curr.text))
			st_node.parent = st_curr.parent
			st_node.subtree_right = st_curr.subtree_right + st_node.length
			st_node.offset = st_curr.offset + len(st_curr.text)

			st_curr = st_node

			// create actual node
			st_node = st_from_ast(curr)
			if st_node == nil do return

			st_curr.next = st_node
			st_node.prev = st_curr
			st_node.parent = st_curr.parent
			st_node.first = st_curr.first

			st_node.offset = st_curr.offset + st_curr.length
			st_node.subtree_right = st_node.offset + len(st_node.text)

			st_curr = st_node
		} else { // go up
			if curr.parent == nil do break
			curr = curr.parent

			st_curr.parent.subtree_right = max(st_curr.subtree_right, st_curr.parent.subtree_right)
			st_curr = st_curr.parent
			st_curr.parent.subtree_right = max(st_curr.subtree_right, st_curr.parent.subtree_right)
			st_curr = st_curr.parent
		}
	}

	// PRINTING THE TREE
	
	st_curr = st_root
	white_spaces := "                                                             "
	dashes := "-------------------------------------------------------------------"
	vert := "|"
	none := "none"

	for st_curr != nil {
		if st_curr.type == .Vert {
			os.write(os.stdout, transmute([]u8)vert)
		} else {
			os.write(os.stdout, transmute([]u8)st_curr.text)
		}
		for st_curr.next != nil {
			st_curr = st_curr.next
			os.write(os.stdout, transmute([]u8)white_spaces[:st_curr.prefix])
			switch st_curr.type {
			case .Node:
				os.write(os.stdout, transmute([]u8)st_curr.text)
			case .Horz:
				os.write(os.stdout, transmute([]u8)dashes[:st_curr.length])
			case .Vert:
				os.write(os.stdout, transmute([]u8)vert)
			case .None:
				os.write(os.stdout, transmute([]u8)none)
			}
		}
		os.write(os.stdout, []u8{'\n'})
		st_curr = st_curr.first
	}
	os.flush(os.stdout)
}

main :: proc() {
	ast_nodes_arena: virtual.Arena
	arena_err := virtual.arena_init_static(&ast_nodes_arena, reserved = mem.Gigabyte)
	if arena_err != nil {
		fmt.println("error initiating local arena:", arena_err)
		return
	}
	defer virtual.arena_destroy(&ast_nodes_arena)
	ast_nodes_alloc := virtual.arena_allocator(&ast_nodes_arena)
	context.allocator = ast_nodes_alloc


	// a + b = c
	root := new(Ast_Node)
	root.type = .Rel
	root.id   = .Eq
	root.text = "="

	plus_node := new(Ast_Node)
	plus_node.type = .Func
	plus_node.id   = .Plus
	plus_node.text = "+"

	a_node := new(Ast_Node)
	a_node.type = .Ident
	a_node.text = "a"

	b_node := new(Ast_Node)
	b_node.type = .Ident
	b_node.text = "b"

	c_node := new(Ast_Node)
	c_node.type = .Ident
	c_node.text = "c"

	root.first = plus_node
	plus_node.parent = root

	plus_node.next = c_node
	c_node.prev = plus_node

	c_node.parent = root
	root.last = c_node

	plus_node.first = a_node
	plus_node.last = b_node
	a_node.parent = plus_node
	b_node.parent = plus_node
	a_node.next = b_node
	b_node.prev = a_node


	pools.ast_nodes = slice.from_ptr(cast(^Ast_Node)ast_nodes_arena.curr_block.base, cast(int)ast_nodes_arena.curr_block.used/size_of(Ast_Node))
	print_ast(root)

	// opts: Options
	// flags.parse_or_exit(&opts, os.args, .Odin)
	//
	// file_content, os_err := os.read_entire_file(opts.file_name, context.allocator)
	// if os_err != nil {
	// 	fmt.println("failed reading odin file")
	// 	return
	// }
	// p: parser.Parser
	//
	// NO_POS :: tokenizer.Pos{}
	// file := ast.new(ast.File, NO_POS, NO_POS)
	// file.src = string(file_content)
	// ok := parser.parse_file(&p, file)
	// if !ok {
	// 	fmt.println("failed parsing")
	// 	return
	// }
	//
	// comment_loop: for comment in file.comments {
	//
	// 	src := strings.trim_space(comment.list[0].text)
	// 	src = src[2:len(src)-2]
	// 	src = strings.trim_space(src)
	// 	fmt.println(src)
	//
	// 	s: scanner.Scanner
	// 	scanner.init(&s, src, opts.file_name)
	//
	// 	tok := scanner.scan(&s)
	// 	if tok != '@' do continue
	// 	tok = scanner.scan(&s)
	// 	text := scanner.token_text(&s)
	// 	if tok != scanner.Ident && text != "Verif" do continue
	//
	//
	// 	tok = scanner.scan(&s)
	// 	text = scanner.token_text(&s)
	//
	// 	if tok != scanner.Ident {
	// 		fmt.printf("unexpexted token '%s'\n", text)
	// 		continue
	// 	}
	//
	// 	clause: Clause
	//
	// 	if text == "ensures" do clause.type = .Ensures
	// 	else if text == "requires" do clause.type = .Requires
	// 	else if text == "invarient" do clause.type = .Invarient
	// 	else {
	// 		fmt.printf("unkown clause type '%s'\n", text)
	// 		continue
	// 	}
	//
	// 	root := new(Ast_Node, context.temp_allocator)
	// 	cur := root
	// 	for {
	// 		tok := scanner.scan(&s)
	// 		if tok == scanner.EOF do break
	// 		text := scanner.token_text(&s)
	//
	// 		fmt.println(tok, text)
	// 		print_ast(cur)
	//
	// 		switch tok {	
	// 		case '(':
	// 			cur.first = new(Ast_Node, context.temp_allocator)
	// 			cur.first.parent = cur
	// 			cur = cur.first
	// 		case ')':
	// 			cur = cur.parent
	// 		case scanner.Ident:
	// 			if cur.type == .None do cur.type = .Ident
	// 			cur.text = text
	// 		case ',':
	// 			cur.next = new(Ast_Node, context.temp_allocator)
	// 			cur.next.parent = cur.parent
	// 			cur.next.prev = cur
	// 		case '>', '<':
	// 			rel_name: string 
	// 			rel_id: Node_Id
	// 			if scanner.peek(&s, 1) == '=' {
	// 				rel_name = fmt.tprint("%c=", tok)	
	// 				_ = scanner.scan(&s)
	// 				if tok == '>' {
	// 					rel_id = .Geq
	// 				} else {
	// 					rel_id = .Leq
	// 				}
	// 			} else {
	// 				rel_name = fmt.tprint("%c", tok)
	// 				if tok == '>' {
	// 					rel_id = .Gtr
	// 				} else {
	// 					rel_id = .Less
	// 				}
	// 			}
	//
	// 			rel_node: ^Ast_Node
	//
	// 			if cur.parent.type == .None {
	// 				rel_node = cur.parent
	// 			}
	//
	// 			rel_node.type = .Rel
	// 			rel_node.text = rel_name
	// 		case:
	// 			fmt.printf("Unkown token '%s'", text)
	// 		}
	//
	// 	}
	//
	// 	print_ast(tree)
	//
	// }


	// lalalala provin'
	// config := z3.mk_config()
	// defer z3.del_config(config)
	//
	// ctx := z3.mk_context(config)
	// defer z3.del_context(ctx)
	//
	// solver := z3.mk_solver(ctx)
	// defer z3.solver_dec_ref(ctx, solver)
	//
	// int_type := z3.mk_int_sort(ctx)
	// var_name := z3.mk_string_symbol(ctx, "x")
	// x :=  z3.mk_const(ctx, var_name, int_type)
	//
	// two := z3.mk_int(ctx, 2, int_type)
	// four := z3.mk_int(ctx, 4, int_type)
	//
	// two_divides_x := z3.mk_divides(ctx, two, x)
	// four_divides_x := z3.mk_divides(ctx, four, x)
	//
	// // proving four_divides_x implies two_divides_x
	// z3.solver_assert(ctx, solver, four_divides_x)
	//
	// {
	// 	z3.solver_push(ctx, solver)
	// 	defer z3.solver_pop(ctx, solver, 1)
	//
	// 	two_does_not_divide_x := z3.mk_not(ctx, two_divides_x)
	// 	z3.solver_assert(ctx, solver, two_does_not_divide_x)
	//
	// 	result := z3.solver_check(ctx, solver)
	// 	switch result {
	// 	case .L_FALSE:
	// 		fmt.println("implication is correct")
	// 	case .L_TRUE:
	// 		fmt.println("implication isn't correct")
	// 	case .L_UNDEF:
	// 		fmt.println("failed to check")
	// 	}
	//
	// }
}
