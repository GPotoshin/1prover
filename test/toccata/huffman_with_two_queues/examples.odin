package huffman_with_two_queues

import "core:fmt"

// odin run test/toccata/huffman_with_two_queues
main :: proc() {
	one := [?]int{4}
	fmt.println(huffman_coding(one[:]))
	assert(huffman_coding(one[:]) == 4)

	two := [?]int{1, 3}
	assert(huffman_coding(two[:]) == 4)

	// Weights 1 2 3 4 5: the two queues merge them in some order, and what comes out is their sum.
	five := [?]int{1, 2, 3, 4, 5}
	fmt.println(huffman_coding(five[:]))
	assert(huffman_coding(five[:]) == 15)

	same := [?]int{2, 2, 2}
	assert(huffman_coding(same[:]) == 6)
}
