package arm

/*
Experiments related to ARM program verification, translated from WhyML:
https://github.com/kit-ty-kate/why3/blob/master/examples/arm.mlw
Gallery: https://toccata.gitlabpages.inria.fr/toccata/gallery/arm.en.html

Three parts, as in the original: insertion_sort with the counters of its two loops, the
instructions ldr/str/cmp of a machine whose memory maps addresses to values, and two paths of
the assembly-level proof of the same sort. The original also declares the registers r0 to r2
and pc and the accessors mem_ldr and mem_str, but nothing in the example uses them, so they
are left out here.

odin-prover does not support '^int' or '^bool', and it tries nil for parameters that point to a
plain record, which the original's refs never are. So memory is a '^map[int]int' (which odin-prover
never fills with nil) and the registers and the flag are plain values that the instructions
read and return, rather than refs that they write.
*/

// Module M: insertion sort on a[0..10]. a[0] = 0 is a sentinel and the other entries are
// positive, so the inner loop stops at j = 1 at the latest and never reads a[-1]. loop1 and
// loop2 count the rounds of the outer and the inner loop; in the original they are ghost refs
// of the module, here they are results, so that examples.odin can check them too. The original
// claims only the counters, not that the array is sorted; examples.odin checks that at runtime.
// @Verif requires len(a) == 11 && a[0] == 0 && forall k in 1..=10 :: a[k] > 0
// @Verif ensures loop1 == 9 && loop2 <= 45
insertion_sort :: proc(a: []int) -> (loop1, loop2: int) {
	i := 2
	// @Verif invariant i <= 11 && 2 * loop2 <= (i - 2) * (i - 1)
	for i <= 10 {
		loop1 += 1
		j := i
		// @Verif invariant 1 <= j
		for a[j] < a[j - 1] {
			loop2 += 1
			a[j], a[j - 1] = a[j - 1], a[j]
			j -= 1
		}
		i += 1
	}
	return
}

// Module ARM: the instructions of the machine. mem[k] is 0 when k is not in the map, as in Odin.

// ldr a: what is in memory at a. The original writes it into the register r, and its memory is always there.
// @Verif requires mem != nil
// @Verif ensures result == mem^[a]
ldr :: proc(mem: ^map[int]int, a: int) -> int {
	return mem[a]
}

// str a, v: memory at a gets v, and nothing else in memory changes.
// @Verif ensures mem^[a] == v
// @Verif ensures forall k: int :: k != a ==> mem^[k] == old(mem^[k])
str :: proc(mem: ^map[int]int, a, v: int) {
	mem[a] = v
}

// cmp r, v: whether r <= v. The original writes it into the flag le.
// @Verif ensures result == (r <= v)
cmp :: proc(r, v: int) -> bool {
	return r <= v
}

// Module InsertionSortExample: two paths of the assembly-level proof of the same sort. i lives
// at fp - 16, j at fp - 20 and temp at fp - 24; a is the base address of the array in the data
// segment (an uninterpreted function in the original, a parameter here). l4 and l7 count the
// rounds of the outer and the inner loop, like loop1 and loop2 above.

/* @Verif
// The stack and the data segment do not overlap.
separation :: pred(a, fp: Zahl) -> bool { a + 10 < fp - 24 }

// The data segment: a sentinel 0 at a and ten positive entries.
inv :: pred(mem: map[int]int, a: Zahl) -> bool { mem[a] == 0 && forall k in 1..=10 :: mem[a + k] > 0 }

// What holds at the label .L2: i is between 2 and 11, l4 is the number of outer rounds so far,
// and the data segment is as it was.
inv_l2 :: pred(mem: map[int]int, a, fp: Zahl, l4: int) -> bool {
	2 <= mem[fp - 16] && mem[fp - 16] <= 11 && Zahl(l4) == mem[fp - 16] - 2 && inv(mem, a)
}
*/

// The path from main to .L2: l4 and l7 start at 0, and i = 2 is written to the stack. The write
// does not touch the data segment, because the stack and the data segment do not overlap.
// @Verif requires separation(a, fp) && inv(mem^, a)
// @Verif ensures inv_l2(mem^, a, fp, l4)
path_init_l2 :: proc(mem: ^map[int]int, fp: int, a: int) -> (r3, l4, l7: int) {
	r3 = 2
	str(mem, fp - 16, r3)
	return r3, 0, 0
}

// The path that leaves the loop at .L2: i is read back, and the path is only taken when i > 10.
// With i <= 11 from inv_l2 this means i = 11, so l4 = 9.
// @Verif requires mem != nil
// @Verif requires separation(a, fp) && inv_l2(mem^, a, fp, l4)
// @Verif ensures l4 == 9
path_l2_exit :: proc(mem: ^map[int]int, fp: int, l4: int, a: int) -> (r3: int, le: bool) {
	r3 = ldr(mem, fp - 16)
	le = cmp(r3, 10)
	ensure(le == false) // assume { !le = False } in the original: the other case takes another path
	return
}
