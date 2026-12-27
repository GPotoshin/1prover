package verifythis_2018_le_rouge_et_le_noir_1

// VerifyThis 2018: "le rouge et le noir", first solution (Why3 gallery, examples/verifythis_2018_le_rouge_et_le_noir_1.mlw).
// A tiling with black tiles of length 1 and red tiles of length 3 or more, no two red tiles touching: how many tilings
// are there of length n? count[n] = count[n-1] (a black tile in front) + sum over k = 3..n-1 of count[n-k-1]
// (a red tile of length k, then a black one) + 1 (all red).
//
// Why3 computes this with a finite set of colourings per length (`sets`), as a ghost array, and counts them with
// cardinal. The set of sequences is not something odin-prover has, so the ghost sets are gone and the recurrence is what
// remains; the counts are the same numbers, and the loop below is the loop of the original.

/* @Verif
// The number of colourings of length n, by the recurrence the original proves with its sets.
parts :: pred(n: int, k: Zahl) -> int { decreases k
	0 if k < 3 else parts(n, k - 1) + colorings(n - k - 1)
}

colorings :: pred(n: int) -> int { decreases n
	1 if n <= 2 else (2 if n == 3 else colorings(n - 1) + parts(n, n - 1) + 1)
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
	invariant forall j in 0..<i :: count[j] == colorings(j)
	*/
	for i in 4..<n + 1 {
		count[i] = count[i - 1]
		/* @Verif
		invariant 3 <= k && k <= i && i <= n + 1 && i <= len(count)
		invariant forall j in 0..<i :: count[j] == colorings(j)
		invariant count[i] == colorings(i - 1) + parts(i, k - 1)
		*/
		for k in 3..<i {
			count[i] += count[i - k - 1]
		}
		count[i] += 1
	}
}
