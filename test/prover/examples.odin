package prover

import "core:fmt"
import "core:mem/virtual"
import "core:time"

// The formulas from the original's ProverTest.mlw. Run them with
//	odin run test/prover -o:speed

v :: proc(name: int) -> Term {
	return Term{kind = .Variable, name = name}
}

fn :: proc(name: int, args: ..Term) -> Term {
	return Term{kind = .Function, name = name, args = list(..args)}
}

list :: proc(args: ..Term) -> (first: ^Term) {
	#reverse for arg, i in args {
		t := new_clone(arg)
		t.place, t.next = i, first
		first = t
	}
	return
}

pred :: proc(name: int, args: ..Term) -> ^Formula {
	return new_clone(Formula{kind = .Atom, name = name, args = list(..args)})
}

not :: proc(a: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Not, left = a})
}

and :: proc(a, b: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .And, left = a, right = b})
}

or :: proc(a, b: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Or, left = a, right = b})
}

imply :: proc(a, b: ^Formula) -> ^Formula {
	return or(not(a), b)
}

equiv :: proc(a, b: ^Formula) -> ^Formula {
	return and(imply(a, b), imply(b, a))
}

// for all of the variables from the first to the last
forall :: proc(first, last: int, a: ^Formula) -> ^Formula {
	if first > last do return a
	return new_clone(Formula{kind = .Forall, name = first, left = forall(first + 1, last, a)})
}

exists :: proc(x: int, a: ^Formula) -> ^Formula {
	return new_clone(Formula{kind = .Exists, name = x, left = a})
}

formulas :: proc(fs: ..^Formula) -> (first: ^Formulas) {
	#reverse for f in fs do first = new_clone(Formulas{f, first})
	return
}

// There is someone, and if they drink then everyone does.
drinker :: proc() -> ^Formulas {
	return formulas(not(exists(0, imply(pred(0, v(0)), forall(0, 0, pred(0, v(0)))))))
}

// If x*x = e for every x in a group, then x*y = y*x. mul(x, y, z) stands for x*y = z.
group :: proc() -> ^Formulas {
	mul :: proc(x, y, z: Term) -> ^Formula { return pred(0, x, y, z) }
	e := fn(1)
	return formulas(
		not(forall(0, 2, imply(mul(v(0), v(1), v(2)), mul(v(1), v(0), v(2))))),
		forall(0, 0, mul(v(0), v(0), e)),
		forall(0, 0, and(mul(e, v(0), v(0)), mul(v(0), e, v(0)))),
		forall(0, 5, imply(and(mul(v(0), v(1), v(3)), mul(v(1), v(2), v(5))),
			equiv(mul(v(3), v(2), v(4)), mul(v(0), v(5), v(4))))),
		forall(0, 1, exists(2, mul(v(0), v(1), v(2)))),
	)
}

bidon1 :: proc() -> ^Formulas {
	return formulas(not(imply(pred(0), pred(0))))
}

bidon2 :: proc() -> ^Formulas {
	return formulas(not(imply(and(pred(0), pred(1)), or(pred(0), pred(1)))))
}

bidon3 :: proc() -> ^Formulas {
	a, b, c := pred(0), pred(1), pred(2)
	return formulas(not(imply(imply(a, imply(b, c)), imply(imply(a, b), imply(a, c)))))
}

bidon4 :: proc() -> ^Formulas {
	a, b, c := pred(0), pred(1), pred(2)
	return formulas(not(imply(imply(a, imply(b, c)), imply(b, imply(a, c)))))
}

pierce :: proc() -> ^Formulas {
	a, b := pred(0), pred(1)
	return formulas(not(imply(imply(imply(a, b), a), a)))
}

zenon5 :: proc() -> ^Formulas {
	a, b := pred(0), pred(1, v(0))
	return formulas(not(exists(0, equiv(a, b))), exists(0, imply(b, a)), exists(0, imply(a, b)))
}

zenon6 :: proc() -> ^Formulas {
	p, q, r, s := pred(0, v(0)), pred(1, v(0)), pred(2, v(0)), pred(3, v(0))
	return formulas(
		not(exists(0, and(p, r))),
		forall(0, 0, imply(p, or(q, r))),
		forall(0, 0, imply(or(q, r), s)),
		imply(not(exists(0, p)), exists(0, q)),
		not(exists(0, and(s, q))),
	)
}

// r(x) or r(f(x)) for every x, so there is one with r(x) and r(f(f(...x))) for an even number of fs
zenon10 :: proc(n: int) -> ^Formulas {
	fx := v(0)
	for _ in 0..<n do fx = fn(1, fx)
	return formulas(
		not(exists(0, and(pred(0, v(0)), pred(0, fx)))),
		forall(0, 0, or(pred(0, v(0)), pred(0, fn(1, v(0))))),
	)
}

// Everyone has a mother, but it doesn't follow that someone is the mother of everyone. This needs the
// occurs check and the right arguments for the Skolem functions.
mothers :: proc() -> ^Formulas {
	return formulas(
		not(exists(1, forall(0, 0, pred(0, v(1), v(0))))),
		forall(0, 0, exists(1, pred(0, v(1), v(0)))),
	)
}

run :: proc(name: string, fs: ^Formulas, expected: Answer, goals := 1, max_depth := -1) -> bool {
	start := time.tick_now()
	result := refute(fs, goals, max_depth)
	fmt.printf("%-14s %v, depth %d, %.3f s%s\n", name, result.answer, result.depth,
		time.duration_seconds(time.tick_since(start)), "" if result.answer == expected else "  UNEXPECTED")
	return result.answer == expected
}

main :: proc() {
	arena: virtual.Arena
	if virtual.arena_init_static(&arena, reserved = 64 << 30) != nil do return
	context.allocator = virtual.arena_allocator(&arena)

	ok := run("drinker", drinker(), .Unsatisfiable)
	ok &= run("group", group(), .Unsatisfiable)
	ok &= run("bidon1", bidon1(), .Unsatisfiable)
	ok &= run("bidon2", bidon2(), .Unsatisfiable)
	ok &= run("bidon3", bidon3(), .Unsatisfiable)
	ok &= run("bidon4", bidon4(), .Unsatisfiable)
	ok &= run("pierce", pierce(), .Unsatisfiable)
	ok &= run("zenon5", zenon5(), .Unsatisfiable)
	for n in ([]int{2, 4, 6, 8, 10}) do ok &= run(fmt.tprintf("zenon10 %d", n), zenon10(n), .Unsatisfiable)
	ok &= run("zenon6", zenon6(), .Unsatisfiable) // the original's comment says "too long -> sat ?", but it isn't
	// these have a model, so no depth is enough
	ok &= run("zenon10 3", zenon10(3), .Unknown, max_depth = 10)
	ok &= run("mothers", mothers(), .Unknown, max_depth = 10)
	ok &= run("true", formulas(imply(pred(0), new_clone(Formula{kind = .True}))), .Valid)
	fmt.println("everything as expected" if ok else "SOMETHING IS WRONG")
}
