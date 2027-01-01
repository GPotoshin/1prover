package induction

// Various ways of proving an induction principle (Why3 gallery, examples/induction.mlw).
// The original starts from the theory Hyps, whose predicate `p` is only given by three axioms:
//     H0: p 0                      H1: p 1                      H2: forall n. 0 <= n -> p n -> p (n+2)
// and then shows `forall n. 0 <= n -> p n` three ways: by cloning int.SimpleInduction, by cloning int.Induction, and by
// three lemma functions (one recursive, two with a while loop). 1prover has no axiomatic predicates, so `p` is the
// recursion those axioms describe: an even-or-odd number. That makes H0, H1 and H2 provable lemmas, and the goal is the
// same one, still only reachable by induction.

/* @Verif
p :: pred(k: Zahl) -> bool { decreases k  k >= 0 && (k <= 1 || p(k - 2)) }
pr :: pred(k: Zahl) -> bool { p(k) && p(k + 1) }

H0 :: lemma() { ensures p(0) }
H1 :: lemma() { ensures p(1) }
H2 :: lemma(n: Zahl) { requires 0 <= n && p(n) ensures p(n + 2) }

// Induction1: clone int.SimpleInduction with predicate p = pr -- the step is p k && p (k+1) -> p (k+1) && p (k+2)
simple_induction_base :: lemma() { ensures pr(0) }
simple_induction_step :: lemma(k: Zahl) { requires 0 <= k && pr(k) ensures pr(k + 1) }

// Induction2: clone int.Induction with predicate p = p and constant bound = zero -- the base case is `p bound`, so `p 0`
induction_base :: lemma() { ensures p(0) }
induction_step :: lemma(k: Zahl) { requires 0 <= k && p(k) ensures p(k + 1) }

// LemmaFunction1: `let rec lemma ind (n:int) requires { 0 <= n } ensures { p n } variant { n }`
ind_rec :: lemma(n: Zahl) { requires 0 <= n ensures p(n) }

// LemmaFunction2 and LemmaFunction3 are the two while loops below; their invariants are the ones the original writes.
ind_up_from_zero :: lemma(n: Zahl) { requires 0 <= n ensures p(n) }
*/

// LemmaFunction2: count down from n by twos, carrying `p !k -> p n`.
// @Verif requires 0 <= n
// @Verif ensures p(n)
ind_down :: proc(n: int) {
	k := n
	/* @Verif
	invariant 0 <= k && (p(k) ==> p(n))
	decreases k
	*/
	for k >= 2 {
		k -= 2
	}
}

// LemmaFunction3: count up from 0 by twos, carrying `p !k && p (!k + 1)`, which is the SimpleInduction step.
// @Verif requires 0 <= n
// @Verif ensures p(n)
ind_up :: proc(n: int) {
	k := 0
	/* @Verif
	invariant 0 <= k && k <= n && p(k) && p(k + 1)
	decreases n - k
	*/
	for k <= n - 2 {
		k += 2
	}
}
