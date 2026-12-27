package verifythis_fm2012_LRS

import "core:fmt"

// odin run test/toccata/verifythis_fm2012_LRS
main :: proc() {
	// The text of the Why3 file: [7, 8, 8, 6]. Its longest repeated substring is "8", of length one, at 1 and 2.
	a := []int{7, 8, 8, 6}
	suf := make([]int, len(a))
	defer delete(suf)
	create(a, suf)
	fmt.println("suffix array of [7,8,8,6]:", suf)
	assert(suf[0] == 3 && suf[1] == 0 && suf[2] == 2 && suf[3] == 1, "the suffix array of the source's bench")
	s, s2, l := lrs(a, suf)
	fmt.println("longest repeated substring at", s, "and", s2, "of length", l)
	assert(l == 1, "only one character repeats")

	// lcp and compare on the suffixes of the same text.
	assert(lcp(a, 1, 2) == 1, "8 8 6 and 8 6 agree on one character")
	assert(lcp(a, 1, 1) == 3, "a suffix agrees with itself to its end")
	assert(lcp(a, 0, 1) == 0, "7 and 8 differ at once")
	assert(compare(a, 1, 2) > 0, "8 8 6 comes after 8 6")
	assert(compare(a, 3, 0) < 0, "6 comes before 7")
	assert(compare(a, 2, 2) == 0, "a suffix equals itself")

	// A text with a longer repeat: [1, 2, 3, 1, 2, 3] repeats [1, 2, 3] of length three.
	b := []int{1, 2, 3, 1, 2, 3}
	sufb := make([]int, len(b))
	defer delete(sufb)
	create(b, sufb)
	s, s2, l = lrs(b, sufb)
	fmt.println("suffix array of [1,2,3,1,2,3]:", sufb, "-> at", s, "and", s2, "of length", l)
	assert(l == 3, "[1,2,3] repeats at 0 and 3")
	assert(s + l <= len(b) && s2 + l <= len(b))
	for i in 0..<l {
		assert(b[s + i] == b[s2 + i], "the repeated parts agree")
	}
	fmt.println("verifythis_fm2012_LRS: all assertions hold")
}
