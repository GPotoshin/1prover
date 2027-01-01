package overview

import "core:fmt"

// What the Odin overview shows and what isn't in the other directories: every kind of statement, literal and constant once.

// @Verif ensures result == (3 if n == 1 else 2 if n == 2 else 0)
falls_through :: proc(n: int) -> (r: int) {
	switch n {
	case 1: r += 1; fallthrough
	case 2: r += 2
	case 3: r = 0
	}
	return
}

// @Verif ensures result == 12
last_defer_first :: proc() -> int {
	x := 0
	{
		defer x = x * 10 + 2
		defer x = x * 10 + 1
	}
	return x
}

// The result is there before the defer runs.
// @Verif ensures result == n
defer_after_return :: proc(n: int) -> int {
	x := n
	defer x = 5
	return x
}

// @Verif ensures result == 3
defer_in_a_loop :: proc() -> int {
	x := 0
	for i in 0..<3 {
		defer x += 1
		if i == 1 do continue
	}
	return x
}

// @Verif ensures result == (1 if n > 5 else 2)
out_of_an_if :: proc(n: int) -> int {
	r := 2
	outer: if n > 0 {
		if n <= 5 do break outer
		r = 1
	}
	return r
}

// @Verif ensures result == 1
out_of_a_block :: proc() -> int {
	r := 1
	exit: {
		if r == 1 do break exit
		r = 2
	}
	return r
}

// @Verif ensures result == 0
break_at_once :: proc() -> (n: int) {
	for _ in 0..<3 { break }
	return
}

// @Verif ensures result == 5 + 210
unrolled_and_reversed :: proc() -> (n: int) {
	a := [3]int{0, 1, 2}
	#unroll for x, i in a do n += x * i
	m := 0
	#reverse for x in ([3]int{0, 1, 2}) do m = m * 10 + x
	return n + m
}

// @Verif ensures n == 7 && is_right
results_that_start_as_something :: proc() -> (n := 7, is_right: bool = true) { return }

// @Verif ensures result == 4 + 1 + 5
array_literals :: proc() -> int {
	a := [?]int{0..=2 = 1, 3 = 7}
	b := [6]int{0..=3 = 1, 5 = 5}
	return len(a) + b[3] + b[5] + b[4]
}

Point :: struct { x, y: int }
HERO :: Point{x = 3, y = 4}
DAYS :: [?]int{31, 28, 31}
GREETING :: "Hellope!"
#assert(GREETING[0] == 'H' && len(DAYS) == 3)

// @Verif requires 0 <= month && month < 3
// @Verif ensures result == DAYS[month] + HERO.y
constants :: proc(month: int) -> int {
	days := DAYS
	return days[month] + HERO.x + 1
}

Direction :: enum { North, East, South, West }

// @Verif ensures result == {.East, .North}
by_direction :: proc() -> [2]Direction {
	turned := [Direction]Direction{.North = .East, .East = .South, .South = .West, .West = .North}
	return {turned[.North], turned[.West]}
}

// @Verif ensures result == {2 * v.z + 1, 2 * v.y + 1, 2 * v.x + 1}
// @Verif requires forall i in 0..<3 :: -1000 < v[i] && v[i] < 1000
vectors :: proc(v: [3]int) -> [3]int { return v.zyx * 2 + 1 }

// @Verif ensures result == 0x3f800000
bits_of_a_float :: proc() -> u32 {
	x: f32 = 1
	return transmute(u32)x
}

// @Verif ensures result == u8(x & 0xff)
// @Verif requires 0 <= x
narrow :: proc(x: int) -> u8 {
	y: u8 = auto_cast x
	return y
}

// @Verif ensures result == (`C:\Windows` if is_windows else "/")
root :: proc(is_windows: bool) -> string { return is_windows ? `C:\Windows` : "/" }

// @Verif ensures result == size_of(Point)
size :: proc() -> int { return 16 }

// @Verif ensures result == (f == nil)
no_procedure :: proc(f: proc(x: int) -> int) -> bool { return f == nil }

// Printing changes nothing, but what is printed still has to be there.
// @Verif requires len(a) > 0
// @Verif ensures result == a[0]
print_it :: proc(a: []int) -> int {
	defer fmt.println("done")
	fmt.printfln("the first one is %d", a[0])
	return a[0]
}

// Declarations can depend on constants, and clauses can be in there too.
WAY :: Direction.East
when WAY == .East { STEPS :: 42 } else { STEPS :: 7 }
when size_of(int) == 8 {
	// @Verif ensures result == STEPS + 1
	of_this_build :: proc() -> int { return 43 }
}

// It can be anything until it is written.
// @Verif requires 0 <= n && n < 100
// @Verif ensures result == {n, n + 1, n + 2}
unwritten :: proc(n: int) -> [3]int {
	a: [3]int = ---
	for i in 0..<3 do a[i] = n + i
	return a
}
