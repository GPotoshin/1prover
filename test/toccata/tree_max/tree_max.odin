package tree_max

Tree :: struct { left: ^Tree, value: int, right: ^Tree }

/* @Verif
is_in :: pred(x: int, t: ^Tree) -> bool { t != nil && (x == t.value || is_in(x, t.left) || is_in(x, t.right)) }

requires t != nil
ensures is_in(result, t) && forall x: int :: is_in(x, t) ==> x <= result
*/
maximum :: proc(t: ^Tree) -> int {
	result := t.value
	if t.left != nil do result = max(result, maximum(t.left))
	if t.right != nil do result = max(result, maximum(t.right))
	return result
}
