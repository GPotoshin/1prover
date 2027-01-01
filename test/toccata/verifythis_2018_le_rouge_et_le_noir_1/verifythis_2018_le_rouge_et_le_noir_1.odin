package verifythis_2018_le_rouge_et_le_noir_1

// VerifyThis 2018: "le rouge et le noir", first solution (Why3 gallery, examples/verifythis_2018_le_rouge_et_le_noir_1.mlw).
// A tiling with black tiles of length 1 and red tiles of length 3 or more, no two red tiles touching: how many tilings
// are there of length n? count[n] = count[n-1] (a black tile in front) + sum over k = 3..n-1 of count[n-k-1]
// (a red tile of length k, then a black one) + 1 (all red).
//
// Why3 computes this with a finite set of colourings per length (`sets`), as a ghost array, and counts them with
// cardinal. The set of sequences is not something 1prover has, so the ghost sets are gone and the recurrence is what
// remains; the counts are the same numbers, and the loop below is the loop of the original.

/* @Verif
// The number of colourings of length n, by the recurrence the original proves with its sets.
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

// Two reference points of the gallery: lengths 0, 1, 2 have one colouring each, length 3 has two.
colorings_small :: lemma(n: int) {
	requires 0 <= n && n <= 3
	ensures n <= 2 ==> colorings(n) == 1
	ensures n == 3 ==> colorings(n) == 2
}
*/

// @Verif requires 4 <= n && n < len(count)
// @Verif ensures forall i in 0..=n :: count[i] == colorings(i)
tilings :: proc(count: []int, n: int) {
	count[0] = 1
	count[1] = 1
	count[2] = 1
	count[3] = 2
	/* @Verif
	invariant 4 <= i && i <= n + 1 && i <= len(count)
	invariant forall t in 0..<i :: count[t] == colorings(t)
	*/
	for i in 4..<n + 1 {
		// @Verif use total(i)
		count[i] = count[i - 1]
		/* @Verif
		invariant 0 <= j && j <= i - 3 && i <= n && i < len(count)
		invariant forall t in 0..<i :: count[t] == colorings(t)
		invariant count[i] == colorings(i - 1) + parts(j - 1)
		*/
		// Red lengths i-1 down to 3 leave j = 0 through i-4 free places.
		for j in 0..<i - 3 {
			// @Verif use step(j)
			count[i] += count[j]
		}
		count[i] += 1
	}
}
