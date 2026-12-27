package ranges

// @Verif ensures 0 <= result && result <= len(text)
runes :: proc(text: string) -> int {
	count := 0
	// @Verif invariant 0 <= count && count <= offset
	for c, offset in text {
		assert(0 <= offset && offset < len(text))
		assert(0 <= c && c <= 0x10ffff)
		count += 1
	}
	return count
}

// A byte-indexed runner would miss this one.
// @Verif ensures result == len(text)
bytes_wrong :: proc(text: string) -> int {
	count := 0
	// @Verif invariant 0 <= count && count <= offset
	for _, offset in text do count += 1
	return count
}

// A parameter can have the same name as a package procedure.
start :: proc() {}

Thing :: struct {
	items: []int,
	kind: int,
}

// @Verif requires start != nil
// @Verif ensures result == start.kind
kind :: proc(start: ^Thing) -> int { return start.kind }

// @Verif ensures result == 0
kind_wrong :: proc(t: Thing) -> int { return t.kind }

// Equal scalar fields don't establish equality of hidden data.
// @Verif ensures result ==> a == b
same_wrong :: proc(a: Thing, b: Thing) -> bool { return a.kind == b.kind }

main :: proc() {
	assert(runes("") == 0 && runes("Aπ🦀") == 3 && runes("\xffa") == 2)
	assert(bytes_wrong("€") == 1)
	a := Thing{[]int{1}, 2}
	b := Thing{[]int{3}, 2}
	assert(kind(&a) == 2 && kind_wrong(a) != 0 && same_wrong(a, b))
}
