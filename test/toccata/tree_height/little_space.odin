package tree_height

// Here the recursion is never deeper than the logarithm of the size: it only goes into a side that has at most half of the leaves that are
// allowed. If there are more leaves than that then it finds out, and begins again with twice as many.

// @Verif leaves :: func(t: ^Tree($T)) -> Nat { 1 + size(t) }

// @Verif requires 0 < limit && 0 <= best && 0 <= depth && depth + height(t) <= max(int)
// @Verif ensures ok == (leaves(t) <= limit)
// @Verif ensures ok ==> result == max(best, depth + height(t)) && left == limit - leaves(t)
// @Verif decreases limit, 0
height_within :: proc(best, depth, limit: int, t: ^Tree($T)) -> (result, left: int, ok: bool) {
	if t == nil do return max(best, depth), limit - 1, true
	h, used, other, found := smaller_side(t, limit / 2)
	if !found do return
	return height_within(max(best, depth + h + 1), depth + 1, limit - used, other)
}

// A side with at most so many leaves, its height and its leaves, and the other side
// @Verif requires t != nil && 0 <= limit && height(t) <= max(int)
// @Verif ensures !found ==> leaves(t.left) > limit && leaves(t.right) > limit
// @Verif ensures found ==> height(t) == 1 + max(h, height(other)) && leaves(t) == used + leaves(other) && 0 < used && used <= limit && h >= 0
// @Verif decreases limit, 1
smaller_side :: proc(t: ^Tree($T), limit: int) -> (h, used: int, other: ^Tree(T), found: bool) {
	if limit == 0 do return
	h, used, other, found = smaller_side(t, limit / 2)
	if found do return
	left: int
	h, left, found = height_within(0, 0, limit, t.left)
	if found do return h, limit - left, t.right, true
	h, left, found = height_within(0, 0, limit, t.right)
	return h, limit - left, t.left, found
}

// @Verif requires height(t) <= max(int) && leaves(t) <= max(int) / 2
// @Verif ensures result == height(t)
height_in_little_space :: proc(t: ^Tree($T)) -> int {
	// @Verif decreases 2 * leaves(t) - limit
	for limit := 1; ; limit *= 2 {
		if h, _, ok := height_within(0, 0, limit, t); ok do return h
	}
}
