package tower_of_hanoi

// Towers of Hanoi (Why3 gallery, examples/tower_of_hanoi.mlw). Two modules there: `Hanoi`, where the disks are the numbers
// 1..n, and `Tower_of_Hanoi`, where they are arbitrary integers and the top of a rod is compared with `rev_append` instead of
// `prepend`. A rod is a list, its head is the disk at the top of the pile.
//
// `prepend` is a Why3 `function prepend (n: int) (s: list int) : list int` that is *only* given by two axioms,
//     prepend_def_zero: n <= 0 -> prepend n s = s
//     prepend_def_succ: n >  0 -> prepend n s = prepend (n - 1) (Cons n s)
// so here it is the recursion those axioms describe -- the same move as `fib_sum_even` in euler002.

Disk :: struct {
	value: int,
	next:  ^Disk,
}

Tower :: struct {
	rod: ^Disk,
}

/* @Verif
cons :: pred(x: int, s: ^Disk) -> ^Disk { &Disk{x, s} }
length :: pred(l: ^Disk) -> Nat { 0 if l == nil else 1 + length(l.next) }
prepend :: pred(n: int, s: ^Disk) -> ^Disk { decreases n  s if n <= 0 else prepend(n - 1, cons(n, s)) }
rev_append :: pred(l, s: ^Disk) -> ^Disk { decreases l  s if l == nil else rev_append(l.next, cons(l.value, s)) }
// the original's type invariant `sorted rod` / `Incr.sorted rod`: the head is the smallest disk of the rod
sorted_rod :: pred(r: ^Disk) -> bool { r == nil || r.next == nil || (r.value < r.next.value && sorted_rod(r.next)) }
// compat p r: every disk of p is smaller than every disk of r -- `match r with Nil -> true | Cons y _ -> all p < y`
compat :: pred(p, r: ^Disk) -> bool { p == nil || r == nil || (p.value < r.value && compat(p.next, r)) }

stack_size :: lemma(n: int, s: ^Disk) {
	decreases n
	ensures length(prepend(n, s)) == max(0, Zahl(n)) + length(s)
}

ordered :: lemma(n: int, s: ^Disk) {
	requires 0 <= n && sorted_rod(s) && (s == nil || n < s.value)
	decreases n
	ensures sorted_rod(prepend(n, s))
}

suffix :: lemma(n: int, s: ^Disk) {
	requires 0 <= n && sorted_rod(prepend(n, s))
	decreases n
	ensures sorted_rod(s) && (n == 0 || s == nil || n < s.value)
}
*/

// Module Hanoi, `move`: the ghost arguments of the original are `n` and `s` with `a.rod = Cons n s`.
// @Verif requires a.rod != nil
// @Verif requires sorted_rod(a.rod) && sorted_rod(b.rod)
// @Verif requires b.rod == nil || b.rod.value > a.rod.value
// @Verif ensures a.rod == old(a.rod.next)
// @Verif ensures b.rod == cons(old(a.rod.value), old(b.rod))
move :: proc(a, b: ^Tower) {
	x := a.rod.value
	a.rod = a.rod.next
	b.rod = new_clone(Disk{x, b.rod})
}

// The original's `type tower = { mutable rod: list int } invariant { sorted rod }` holds for every tower, so the three
// rods are sorted here as well; that is what makes `c.rod.value > n` follow from `c.rod = old c.rod`.
// @Verif requires a.rod == prepend(n, s)
// @Verif requires sorted_rod(a.rod) && sorted_rod(b.rod) && sorted_rod(c.rod)
// @Verif requires b.rod == nil || b.rod.value > n
// @Verif requires c.rod == nil || c.rod.value > n
// @Verif requires 0 <= n
// @Verif ensures sorted_rod(a.rod) && sorted_rod(b.rod) && sorted_rod(c.rod)
// @Verif ensures a.rod == s
// @Verif ensures b.rod == prepend(n, old(b.rod))
// @Verif ensures c.rod == old(c.rod)
// @Verif decreases n
hanoi_rec :: proc(a, b, c: ^Tower, n: int, s: ^Disk) {
	if n <= 0 {
		return
	}
	// @Verif use suffix(n, s)
	// @Verif assert a.rod == prepend(n - 1, cons(n, s))
	t := c.rod
	hanoi_rec(a, c, b, n - 1, new_clone(Disk{n, s}))
	// @Verif assert a.rod == cons(n, s)
	move(a, b)
	// @Verif assert sorted_rod(b.rod)
	hanoi_rec(c, b, a, n - 1, t)
	// @Verif assert prepend(n, old(b.rod)) == prepend(n - 1, cons(n, old(b.rod)))
}

// The original writes `hanoi_rec a b c (length a.rod) Nil` with length a function of the library; here it is counted, and
// the count is what the first requires is about.
// @Verif requires a.rod == prepend(int(length(a.rod)), nil)
// @Verif requires b.rod == nil && c.rod == nil
// @Verif ensures b.rod == old(a.rod)
// @Verif ensures a.rod == nil && c.rod == nil
tower_of_hanoi :: proc(a, b, c: ^Tower) {
	// @Verif use stack_size(int(length(a.rod)), nil)
	// @Verif assert length(a.rod) <= max(int)
	n := 0
	d := a.rod
	/* @Verif
	invariant 0 <= n && n + length(d) == length(a.rod)
	invariant a.rod == prepend(int(length(a.rod)), nil)
	decreases length(d)
	*/
	for d != nil {
		n += 1
		d = d.next
	}
	// @Verif use ordered(n, nil)
	hanoi_rec(a, b, c, n, nil)
}
