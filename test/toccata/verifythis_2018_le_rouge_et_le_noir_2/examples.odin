package verifythis_2018_le_rouge_et_le_noir_2

import "core:fmt"

// odin run test/toccata/verifythis_2018_le_rouge_et_le_noir_2
main :: proc() {
	count := make([]Cardinal, 51)
	defer delete(count)
	tilings(count, 50)

	fmt.println(count[0].card, count[1].card, count[2].card, count[3].card, count[4].card, count[5].card)
	assert(count[0].card == 1 && count[1].card == 1 && count[2].card == 1 && count[3].card == 2)
	assert(count[4].card == 4 && count[5].card == 7)

	// the same number as the first solution, and the property asked by the problem
	assert(count[50].card == 16475640049)
	assert(czero().card == 0 && cone().card == 1)
	assert(cadd(cone(), cone()).card == 2 && cmap(count[50]).card == count[50].card)
	fmt.println("cardinal of 50 =", count[50].card)
}
