package generate_all_trees

Tree :: struct { left, right: ^Tree }
List :: struct { tree: ^Tree, next: ^List }

/* @Verif
size :: func(t: ^Tree) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
is_in :: pred(t: ^Tree, l: ^List) -> bool { l != nil && (t == l.tree || is_in(t, l.next)) }
is_distinct :: pred(l: ^List) -> bool { l == nil || !is_in(l.tree, l.next) && is_distinct(l.next) }
has_all :: pred(l: ^List, n: Zahl) -> bool { is_distinct(l) && forall t: ^Tree :: is_in(t, l) == (size(t) == n) }
*/

// Every tree with 'left' and one of 'rights', and then the others
// @Verif requires is_distinct(rights) && is_distinct(others) && forall t: ^Tree :: is_in(t, others) && t != nil && t.left == left ==> !is_in(t.right, rights)
// @Verif ensures is_distinct(result) && forall t: ^Tree :: is_in(t, result) == (is_in(t, others) || t != nil && t.left == left && is_in(t.right, rights))
with_left :: proc(left: ^Tree, rights, others: ^List) -> ^List {
	if rights == nil do return others
	return new_clone(List{new_clone(Tree{left, rights.tree}), with_left(left, rights.next, others)})
}

// Every tree with one of 'lefts' and one of 'rights', and then the others
// @Verif requires is_distinct(lefts) && is_distinct(rights) && is_distinct(others) && forall t: ^Tree :: is_in(t, others) && t != nil ==> !is_in(t.left, lefts)
// @Verif ensures is_distinct(result) && forall t: ^Tree :: is_in(t, result) == (is_in(t, others) || t != nil && is_in(t.left, lefts) && is_in(t.right, rights))
combine :: proc(lefts, rights, others: ^List) -> ^List {
	if lefts == nil do return others
	return with_left(lefts.tree, rights, combine(lefts.next, rights, others))
}

// All binary trees with n nodes are in result[n].
// @Verif requires n >= 0 && n < max(int)
// @Verif ensures len(result) == n + 1 && forall k in 0..=n :: has_all(result[k], k)
generate_all_trees :: proc(n: int) -> []^List {
	all := make([]^List, n + 1)
	all[0] = new_clone(List{})
	for i in 1..=n {
		// @Verif invariant is_distinct(all[i]) && forall t: ^Tree :: is_in(t, all[i]) == (size(t) == i && size(t.left) < j)
		for j in 0..<i do all[i] = combine(all[j], all[i - 1 - j], all[i])
	}
	return all
}
