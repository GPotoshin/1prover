package word_common_factor

import "core:fmt"
import "core:strings"

// odin run test/toccata/word_common_factor
main :: proc() {
	w, n, m := common_factor("ababab", "abab") // they commute: ababab abab == abab ababab
	fmt.println(w, n, m)
	assert(strings.repeat(w, n) == "ababab" && strings.repeat(w, m) == "abab")
}
