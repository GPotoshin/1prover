package s5_boundaries

// Isolating examples for the walls behind is_polymorphic (clause_parser.odin),
// asked for in C-041. Each procedure isolates one construct, so the verdict
// names the construct and not a mixture.

// A record whose slice field contains the record itself: recursive slice
// elements, with no other unsupported field, so this isolates the recursion.
Node :: struct {
	value: int,
	children: []Node,
}

// One iteration over a slice whose elements are the record itself.
// @Verif ensures len(n.children) == 0 ==> result == 0
sum_children :: proc(n: Node) -> (result: int) {
	for child in n.children do result += child.value
	return
}

// Recursion over the slice elements: the shape of is_polymorphic's arguments walk.
// @Verif ensures result >= 1
count_all :: proc(n: Node) -> (result: int) {
	result = 1
	for child in n.children do result += count_all(child)
	return
}

// A recursive pointer: the shape of is_polymorphic's inside walk.
Link :: struct {
	value: int,
	inside: ^Link,
}

// @Verif requires l != nil
// @Verif ensures result >= 1
depth :: proc(l: ^Link) -> (result: int) {
	result = 1
	if l.inside != nil do result += depth(l.inside)
	return
}

// The poison field of Type_Name: a pointer whose pointee cannot load.
// Poison carries a map with string keys, which cannot be in a struct (F13).
Poison :: struct {
	table: map[string]int,
}

// The full is_polymorphic shape in one record: recursive slice elements, a
// recursive pointer and a poison field.
Named :: struct {
	flag: bool,
	arguments: []Named,
	inside: ^Named,
	length: ^Poison,
}

// The same shape without the poison field, to say which field kills the load.
NamedNoPoison :: struct {
	flag: bool,
	arguments: []NamedNoPoison,
	inside: ^NamedNoPoison,
}

// @Verif ensures n.flag ==> result
is_poly_like :: proc(n: Named) -> (result: bool) {
	for argument in n.arguments do if is_poly_like(argument) do return true
	return n.flag || n.inside != nil && is_poly_like(n.inside^)
}

// @Verif ensures n.flag ==> result
is_poly_no_poison :: proc(n: NamedNoPoison) -> (result: bool) {
	for argument in n.arguments do if is_poly_no_poison(argument) do return true
	return n.flag || n.inside != nil && is_poly_no_poison(n.inside^)
}
