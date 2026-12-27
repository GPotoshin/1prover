package anagrammi

import "core:fmt"

// The Why3 example anagrammi, after a BASIC program for a home computer of the eighties: all the ways to write 1, 2, 3
// and 4 in a line, in order. The fourth digit is what is left over, 10 - (a + b + c).
// odin run test/toccata/anagrammi
main :: proc() {
	lines := anagrams()
	fmt.println(lines[0], lines[1], "...", lines[len(lines) - 1], ":", len(lines), "lines")

	assert(len(lines) == 24) // 4 * 3 * 2 orders, and the fourth digit follows
	assert(lines[0] == Line{1, 2, 3, 4}) // in counting order
	assert(lines[23] == Line{4, 3, 2, 1})
	for l in lines {
		for i in 0..<4 do assert(1 <= l[i] && l[i] <= 4) // only the four digits
		for i in 0..<4 do for j in 0..<i do assert(l[i] != l[j]) // each of them once
	}
	// They strictly increase, so no two are the same and none of the 24 is missing.
	for i in 0 ..< len(lines) - 1 {
		a, b := lines[i], lines[i + 1]
		assert(a[0] < b[0] || a[0] == b[0] && (a[1] < b[1] || a[1] == b[1] && (a[2] < b[2] || a[2] == b[2] && a[3] < b[3])))
	}
}
