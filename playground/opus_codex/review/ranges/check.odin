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
	assert(!low() && low(.Fast) && !distinct_wrong() && next_number() == 2)
	assert(pair_sum(8, 3) == 11 && loop_sum({8, 3}) == 11 && loop_wrong({8, 3}) != 8)
	assert(runes("") == 0 && runes("Aπ🦀") == 3 && runes("\xffa") == 2)
	assert(bytes_wrong("€") == 1)
	a := Thing{[]int{1}, 2}
	b := Thing{[]int{3}, 2}
	assert(kind(&a) == 2 && kind_wrong(a) != 0 && same_wrong(a, b))
}

// Aliases compare by their underlying value. Allocation order is irrelevant.
Level :: enum i32 { High = 9, Low = 1, Fast = Low, Next, Best = High }

// @Verif ensures result == (level == .Low || level == .Next)
low :: proc(level := Level.Best) -> bool { return level < .High }

// @Verif ensures result
distinct_wrong :: proc() -> bool { return Level.Low != Level.Fast }

// @Verif ensures result == 2
next_number :: proc() -> int { return int(Level.Next) }

// @Verif requires len(a) == 2
// @Verif ensures result == a[0] + a[1]
sum :: proc(a: []int) -> int {
	assert(len(a) == 2)
	return a[0] + a[1]
}

// @Verif ensures result == x + y
pair_sum :: proc(x, y: int) -> int {
	a := [2]int{x, y}
	return sum(a[:])
}

// @Verif ensures result == item
pair :: proc(item: [2]int) -> [2]int { return item }

// @Verif ensures result == a[0] + a[1]
loop_sum :: proc(a: [2]int) -> int {
	s := 0
	for x in pair(a) do s += x
	return s
}

// @Verif ensures result == a[0]
loop_wrong :: proc(a: [2]int) -> int {
	s := 0
	for x in pair(a) do s += x
	return s
}
