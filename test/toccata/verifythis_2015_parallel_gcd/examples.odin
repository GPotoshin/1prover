package verifythis_2015_parallel_gcd

import "core:fmt"

// odin run test/toccata/verifythis_2015_parallel_gcd
main :: proc() {
	assert(parallel_gcd(12, 18) == 6)
	assert(parallel_gcd(101, 13) == 1)
	assert(parallel_gcd(21, 21) == 21)
	assert(parallel_gcd(1071, 462) == 21)
	fmt.println("gcd(1071, 462) =", parallel_gcd(1071, 462))

	// the loops stops exactly when the two numbers are equal, and that value divides both of the inputs
	for i in 2 ..= 40 do assert(parallel_gcd(i * 7, i * 3) == i)
}
