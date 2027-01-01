package contracts

no_such_loop_wrong :: proc(a: []int) -> int {
	n := 0
	for x in a do n += 1
	return n
}

no_such_label_wrong :: proc(a: []int) -> int {
	n := 0
	inner: for x in a do n += 1
	return n
}

two_places_wrong :: proc(x: int) -> int {
	y := x
	y = 1
	y = 1
	return y
}

no_place_wrong :: proc(x: int) -> int { return x }

// The hash is the one of another body.
other_code_wrong :: proc(x: int) -> int { return x + 1 }

false_wrong :: proc(x: int) -> int { return x }

in_a_comment_wrong :: proc(x: int) -> int {
	// y = 2
	return x
}

inside_wrong :: proc(x: int) -> int {
	same_wrong :: proc(y: int) -> int { return y }
	return same_wrong(x)
}
