package flexible_arrays

// An array that can grow and shrink at both ends, as a Braun tree: element 0 is at the top, the odd ones are on the left and the others on
// the right. Nothing is ever changed, so the old array is still there after an operation.
Tree :: struct($T: typeid) {
	left: ^Tree(T),
	value: T,
	right: ^Tree(T),
}

/* @Verif
size :: func(t: ^Tree($T)) -> Nat { 0 if t == nil else size(t.left) + 1 + size(t.right) }
is_braun :: pred(t: ^Tree($T)) -> bool { t == nil || (size(t.left) == size(t.right) || size(t.left) == size(t.right) + 1) && is_braun(t.left) && is_braun(t.right) }
// Two trees can share a part, so there could be more elements than an int can count.
is_array :: pred(t: ^Tree($T)) -> bool { is_braun(t) && size(t) <= max(int) }
*/

// @Verif requires is_array(t) && 0 <= i && i < size(t)
get :: proc(t: ^Tree($T), i: int) -> T {
	if i == 0 do return t.value
	return get(t.left, i / 2) if i % 2 == 1 else get(t.right, i / 2 - 1)
}

// @Verif requires is_array(t) && 0 <= i && i < size(t)
// @Verif ensures is_array(result) && size(result) == size(t) && forall k in 0..<size(t) :: get(result, k) == (v if k == i else get(t, k))
set :: proc(t: ^Tree($T), i: int, v: T) -> ^Tree(T) {
	switch {
	case i == 0:     return new_clone(Tree(T){t.left, v, t.right})
	case i % 2 == 1: return new_clone(Tree(T){set(t.left, i / 2, v), t.value, t.right})
	}
	return new_clone(Tree(T){t.left, t.value, set(t.right, i / 2 - 1, v)})
}

// One with n + 1 elements, and one with n
// @Verif requires n >= 0 && n < max(int)
// @Verif ensures is_array(a) && is_array(b) && size(a) == n + 1 && size(b) == n
// @Verif ensures (forall k in 0..<size(a) :: get(a, k) == v) && forall k in 0..<size(b) :: get(b, k) == v
make_both :: proc(n: int, v: $T) -> (a, b: ^Tree(T)) {
	if n == 0 do return new_clone(Tree(T){value = v}), nil
	a, b = make_both((n - 1) / 2, v)
	if n % 2 == 1 do return new_clone(Tree(T){a, v, b}), new_clone(Tree(T){b, v, b})
	return new_clone(Tree(T){a, v, a}), new_clone(Tree(T){a, v, b})
}

// @Verif requires is_array(t) && size(t) < max(int)
// @Verif ensures is_array(result) && size(result) == size(t) + 1 && get(result, 0) == v && forall k in 0..<size(t) :: get(result, k + 1) == get(t, k)
push_front :: proc(v: $T, t: ^Tree(T)) -> ^Tree(T) {
	if t == nil do return new_clone(Tree(T){value = v})
	return new_clone(Tree(T){push_front(t.value, t.right), v, t.left})
}

// @Verif requires is_array(t) && t != nil
// @Verif ensures is_array(result) && size(result) == size(t) - 1 && forall k in 0..<size(result) :: get(result, k) == get(t, k + 1)
pop_front :: proc(t: ^Tree($T)) -> ^Tree(T) {
	if t.left == nil do return nil
	return new_clone(Tree(T){t.right, t.left.value, pop_front(t.left)})
}

// @Verif requires is_array(t) && n == size(t) && n < max(int)
// @Verif ensures is_array(result) && size(result) == size(t) + 1 && get(result, n) == v && forall k in 0..<n :: get(result, k) == get(t, k)
push_back :: proc(t: ^Tree($T), n: int, v: T) -> ^Tree(T) {
	if t == nil do return new_clone(Tree(T){value = v})
	if n % 2 == 1 do return new_clone(Tree(T){push_back(t.left, n / 2, v), t.value, t.right})
	return new_clone(Tree(T){t.left, t.value, push_back(t.right, n / 2 - 1, v)})
}

// @Verif requires is_array(t) && t != nil && n == size(t)
// @Verif ensures is_array(result) && size(result) == n - 1 && forall k in 0..<size(result) :: get(result, k) == get(t, k)
pop_back :: proc(t: ^Tree($T), n: int) -> ^Tree(T) {
	if t.left == nil do return nil
	if n % 2 == 0 do return new_clone(Tree(T){pop_back(t.left, n / 2), t.value, t.right})
	return new_clone(Tree(T){t.left, t.value, pop_back(t.right, n / 2)})
}
