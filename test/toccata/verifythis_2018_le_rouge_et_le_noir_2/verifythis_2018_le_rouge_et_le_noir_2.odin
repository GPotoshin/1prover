package verifythis_2018_le_rouge_et_le_noir_2

// VerifyThis 2018: "le rouge et le noir", second solution (Why3 gallery, examples/verifythis_2018_le_rouge_et_le_noir_2.mlw).
// The same count of tilings with black tiles of length 1 and red tiles of length 3 or more, no two red ones touching,
// computed through an abstraction of cardinals: `cardinal 'a = { card: int; ghost cset: fset 'a }`, where czero, cone,
// cmap (a bijection between two sets) and cadd (a disjoint union) are the only operations.
//
// The finite sets of sequences are ghost data, and 1prover has none, so `cset` is gone and a cardinal is its number; cmap
// is the identity on the card, as it is after ghost erasure in the original, and cadd is addition. The loop structure and
// the numbers are those of the original.

/* @Verif
// The number of colourings of length n (the recurrence the original proves with bijections).
// A red tile of length k leaves j = n - k - 1 places after the black separator.
parts :: func(j: Zahl) -> int {
	decreases 2 * j + 1
	0 if j < 0 else parts(j - 1) + colorings(j)
}

colorings :: func(n: Zahl) -> int {
	decreases 2 * n
	1 if n <= 2 else colorings(n - 1) + parts(n - 4) + 1
}

step :: lemma(j: Zahl) {
	requires j >= 0
	ensures parts(j) == parts(j - 1) + colorings(j)
}

total :: lemma(n: Zahl) {
	requires n >= 3
	ensures colorings(n) == colorings(n - 1) + parts(n - 4) + 1
}

*/

// cardinal 'a, without the ghost set.
Cardinal :: struct {
	card: int,
}

// @Verif ensures result.card == 0
czero :: proc() -> (result: Cardinal) {
	return {0}
}

// @Verif ensures result.card == 1
cone :: proc() -> (result: Cardinal) {
	return {1}
}

// cmap q f g i: a bijection does not change the number of elements.
// @Verif ensures result.card == i.card
cmap :: proc(i: Cardinal) -> (result: Cardinal) {
	return {i.card}
}

// cadd, on disjoint sets: the numbers add.
// @Verif ensures result.card == i1.card + i2.card
cadd :: proc(i1, i2: Cardinal) -> (result: Cardinal) {
	return {i1.card + i2.card}
}

// @Verif requires 4 <= n && n < len(count)
// @Verif ensures forall i in 0..=n :: count[i].card == colorings(i)
tilings :: proc(count: []Cardinal, n: int) {
	count[0] = cone()
	count[1] = cone()
	count[2] = cone()
	count[3] = {2}
	/* @Verif
	invariant 4 <= i && i <= n + 1 && i <= len(count)
	invariant forall t in 0..<i :: count[t].card == colorings(t)
	*/
	for i in 4..<n + 1 {
		// @Verif use total(i)
		count[i] = cmap(count[i - 1])
		/* @Verif
		invariant 0 <= j && j <= i - 3 && i <= n && i < len(count)
		invariant forall t in 0..<i :: count[t].card == colorings(t)
		invariant count[i].card == colorings(i - 1) + parts(j - 1)
		*/
		// Red lengths i-1 down to 3 leave j = 0 through i-4 free places.
		for j in 0..<i - 3 {
			// @Verif use step(j)
			count[i] = cadd(count[i], cmap(count[j]))
		}
		count[i] = cadd(count[i], cone())
	}
}
