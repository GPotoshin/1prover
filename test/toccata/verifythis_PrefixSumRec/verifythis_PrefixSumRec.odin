package verifythis_PrefixSumRec

// VerifyThis parallel prefix sum, Toccata PrefixSumRec. The exclusive scan uses
// the same two tree traversals as Why3. Keep the input immutable until the last
// copy so both phases can refer to the same sequence, even during recursion.

/* @Verif
prefix :: pred(a: []int, hi: Zahl) -> Zahl {
	decreases hi
	0 if hi <= 0 else prefix(a, hi - 1) + a[hi - 1]
}

sum_range :: pred(a: []int, lo, hi: Zahl) -> Zahl {
	0 if hi <= lo else prefix(a, hi) - prefix(a, lo)
}

is_power_of_2 :: pred(n: Zahl) -> bool {
	decreases n
	n == 1 || (n > 1 && n % 2 == 0 && is_power_of_2(n / 2))
}

fits :: pred(x: Zahl) -> bool { min(int) <= x && x <= max(int) }

// Each internal node combines two blocks of width w. These are precisely
// the two values written by its additions in the up and down passes.
fits_tree :: pred(a: []int, lo, w: Zahl) -> bool {
	decreases w
	fits(sum_range(a, lo, lo + 2 * w)) && fits(prefix(a, lo + w)) &&
	(w <= 1 || (fits_tree(a, lo, w / 2) && fits_tree(a, lo + w, w / 2)))
}

// The last cell is reserved for the parent. Every other cell is the
// root of a left child and still holds that child's original sum.
phase1 :: pred(a0, a: []int, lo, w: Zahl) -> bool {
	decreases w
	a[lo + w - 1] == sum_range(a0, lo, lo + w) &&
	(w <= 1 || (phase1(a0, a, lo, w / 2) && phase1(a0, a, lo + w, w / 2)))
}

phase_kept :: lemma(a0, before, after: []int, lo, w: Zahl) {
	requires 0 <= lo && 0 < w && lo + 2 * w <= len(before) && len(before) == len(after)
	requires phase1(a0, before, lo, w)
	requires forall i in lo..<lo + 2 * w - 1 :: after[i] == before[i]
	ensures phase1(a0, after, lo, w)
	decreases w
}
*/

/* @Verif
requires len(a0) == len(a) && is_disjoint(a0, a)
requires 0 <= lo && 0 < w && lo + 2 * Zahl(w) <= len(a)
requires is_power_of_2(w) && fits_tree(a0, lo, w)
decreases w
ensures a[lo + 2 * w - 1] == sum_range(a0, lo, lo + 2 * w)
ensures phase1(a0, a, lo, w)
ensures forall i in 0..<lo :: a[i] == old(a[i])
ensures forall i in lo + 2 * w..<len(a) :: a[i] == old(a[i])
*/
upsweep :: proc(a0, a: []int, lo, w: int) {
	mid := lo + w
	end := mid + w
	if w == 1 {
		a[lo] = a0[lo]
		a[mid] = a0[lo] + a0[mid]
		return
	}
	upsweep(a0, a, lo, w / 2)
	// @Verif label left_done
	upsweep(a0, a, mid, w / 2)
	// @Verif label right_done
	a[end - 1] += a[mid - 1]
	// @Verif use phase_kept(a0, at(a, left_done), a, lo, w / 2)
	// @Verif use phase_kept(a0, at(a, right_done), a, mid, w / 2)
}

/* @Verif
requires len(a0) == len(a) && is_disjoint(a0, a)
requires 0 <= lo && 0 < w && lo + 2 * Zahl(w) <= len(a)
requires is_power_of_2(w) && fits_tree(a0, lo, w)
requires phase1(a0, a, lo, w) && a[lo + 2 * w - 1] == prefix(a0, lo)
decreases w
ensures forall i in lo..<lo + 2 * w :: a[i] == sum_range(a0, 0, i)
ensures forall i in 0..<lo :: a[i] == old(a[i])
ensures forall i in lo + 2 * w..<len(a) :: a[i] == old(a[i])
*/
downsweep :: proc(a0, a: []int, lo, w: int) {
	mid := lo + w
	end := mid + w
	tmp := a[end - 1]
	a[end - 1] += a[mid - 1]
	a[mid - 1] = tmp
	if w > 1 {
		// @Verif use phase_kept(a0, old(a), a, lo, w / 2)
		downsweep(a0, a, lo, w / 2)
		// @Verif use phase_kept(a0, old(a), a, mid, w / 2)
		downsweep(a0, a, mid, w / 2)
	}
}

/* @Verif
requires len(a) >= 2 && is_power_of_2(len(a))
requires fits_tree(a, 0, len(a) / 2)
ensures forall i in 0..<len(a) :: a[i] == sum_range(old(a), 0, i)
*/
compute_sums :: proc(a: []int) {
	work := make([]int, len(a))
	defer delete(work)
	half := len(a) / 2
	upsweep(a, work, 0, half)
	// @Verif label summed
	work[len(a) - 1] = 0
	// @Verif use phase_kept(a, at(work, summed), work, 0, half)
	downsweep(a, work, 0, half)
	copy(a, work)
}
