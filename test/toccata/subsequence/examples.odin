package subsequence

import "core:fmt"

// odin run test/toccata/subsequence
main :: proc() {
	assert(is_subsequence("abc", "aXbYcZ") == true)
	assert(is_subsequence("abc", "acb") == false)
	assert(is_subsequence("", "anything") == true)
	assert(is_subsequence("abc", "") == false)
	assert(is_subsequence("aaa", "aa") == false)
	assert(is_subsequence("abc", "abc") == true)
	fmt.println("is_subsequence(\"abc\", \"aXbYcZ\") =", is_subsequence("abc", "aXbYcZ"))
	fmt.println("is_subsequence(\"abc\", \"acb\") =", is_subsequence("abc", "acb"))
}
