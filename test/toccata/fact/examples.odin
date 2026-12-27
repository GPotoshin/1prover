package fact

import "core:fmt"

// odin run test/toccata/fact
main :: proc() {
	assert(fact_rec(0) == 1)
	assert(fact_rec(7) == 5040)
	assert(fact_imp(0) == 1)
	assert(fact_imp(1) == 1)
	assert(fact_imp(7) == 5040)
	// the two programs agree, which is what makes the thirty-fourth test worth running
	for i in 0 ..= 12 do assert(fact_rec(i) == fact_imp(i))
	fmt.println("fact 7 =", fact_imp(7))
}
