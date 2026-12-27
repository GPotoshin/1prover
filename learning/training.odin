package learning

import "core:math"
import "core:math/rand"
import "core:sync"
import "core:testing"
import "core:thread"

// Of a few outputs it is known what they should be, 0 or 1. The others don't matter.
Answer :: struct {
	output: u8,
	is_true: bool,
	weight: f32,
}

Example :: struct {
	tokens: []Token,
	answers: []Answer,
	worse: []Token, // or the first output should be larger for these tokens than for the others
}

// The wanted change of the outputs, and how far away they are
compare :: proc(outputs: ^[OUTPUTS]f32, answers: []Answer) -> (wanted: [OUTPUTS]f32, loss: f32) {
	for a in answers {
		x := outputs[a.output]
		// log(1 + e^x) without getting too big
		soft := max(x, 0) + math.ln(1 + math.exp(-abs(x)))
		loss += a.weight * (soft - (x if a.is_true else 0))
		wanted[a.output] += a.weight * (chance(x) - (1 if a.is_true else 0))
	}
	return
}

Trainer :: struct {
	network: ^Network,
	examples: []Example,
	order: []int, // of the ones for learning
	next, end: int,
	changes: []^Network,
}

BATCH :: 32
RATE :: 0.001

// Adam: each parameter has its own speed, from how much its changes differ
train :: proc(n: ^Network, examples: []Example, rounds, threads: int, seed: u64) {
	rand.reset(seed)
	order := make([]int, len(examples))
	defer delete(order)
	for &o, i in order do o = i
	t := Trainer{network = n, examples = examples, order = order, changes = make([]^Network, threads)}
	defer delete(t.changes)
	for &d in t.changes do d = new(Network)
	defer for d in t.changes do free(d)
	mean, square := make([]f32, PARAMETERS), make([]f32, PARAMETERS)
	defer { delete(mean); delete(square) }
	step, steps := 0, rounds * ((len(examples) + BATCH - 1) / BATCH)
	for _ in 0..<rounds {
		rand.shuffle(order)
		for from := 0; from < len(order); from += BATCH {
			t.next, t.end = from, min(from + BATCH, len(order))
			work :: proc(t: ^Trainer, worker: int) {
				trace, other := new(Trace), new(Trace)
				defer { free(trace); free(other) }
				d := t.changes[worker]
				d^ = {}
				for {
					i := sync.atomic_add(&t.next, 1)
					if i >= t.end do break
					e := t.examples[t.order[i]]
					wanted, _ := compare(run(t.network, e.tokens, trace), e.answers)
					if e.worse != nil {
						difference := trace.outputs[0] - run(t.network, e.worse, other)[0]
						wanted[0] = -chance(-difference)
						back: [OUTPUTS]f32
						back[0] = -wanted[0]
						run_back(t.network, d, other, &back)
					}
					run_back(t.network, d, trace, &wanted)
					free_all(context.temp_allocator)
				}
			}
			workers := make([]^thread.Thread, threads, context.temp_allocator)
			for &w, i in workers do w = thread.create_and_start_with_poly_data2(&t, i, work)
			for w in workers do thread.destroy(w)
			step += 1
			progress := f32(step) / f32(steps)
			rate := RATE * min(f32(step) / 50, 1) * (0.05 + 0.95 * 0.5 * (1 + math.cos(progress * math.PI)))
			all := parameters(n)
			for d in t.changes[1:] do for x, i in parameters(d) do parameters(t.changes[0])[i] += x
			length: f32
			for x in parameters(t.changes[0]) do length += x * x
			scale := 1 / f32(t.end - from)
			if limit := math.sqrt(length) * scale; limit > 1 do scale /= limit
			before, before_square := 1 - math.pow(f32(0.9), f32(step)), 1 - math.pow(f32(0.99), f32(step))
			for x, i in parameters(t.changes[0]) {
				g := x * scale
				mean[i] = 0.9 * mean[i] + 0.1 * g
				square[i] = 0.99 * square[i] + 0.01 * g * g
				all[i] -= rate * (mean[i] / before / (math.sqrt(square[i] / before_square) + 1e-8) + 0.01 * all[i])
			}
			free_all(context.temp_allocator)
		}
	}
}

@(private)
random_tokens :: proc(count: int) -> []Token {
	tokens := make([]Token, count)
	for &t, i in tokens do t = {kind = u8(rand.int_max(KINDS)), type = u8(rand.int_max(TYPES)), child = u8(rand.int_max(CHILDREN)), name = u8(rand.int_max(4)), number = u8(rand.int_max(NUMBERS)), parent = u8(rand.int_max(i + 1))}
	return tokens
}

@(test)
test_gradients :: proc(test: ^testing.T) {
	n, d, trace := new(Network), new(Network), new(Trace)
	defer { free(n); free(d); free(trace) }
	begin_randomly(n, 1)
	tokens := random_tokens(17)
	defer delete(tokens)
	answers := []Answer{{3, true, 1}, {7, false, 0.5}, {39, true, 2}}
	wanted, _ := compare(run(n, tokens, trace), answers)
	run_back(n, d, trace, &wanted)
	all, changes := parameters(n), parameters(d)
	compared := 0
	for tries := 0; compared < 300 && tries < 100_000; tries += 1 {
		i := rand.int_max(PARAMETERS)
		if abs(changes[i]) < 0.02 do continue
		compared += 1
		STEP :: 0.002
		before := all[i]
		all[i] = before + STEP
		_, more := compare(run(n, tokens, trace), answers)
		all[i] = before - STEP
		_, less := compare(run(n, tokens, trace), answers)
		all[i] = before
		really := (more - less) / (2 * STEP)
		testing.expectf(test, abs(really - changes[i]) < 0.02 + 0.1 * abs(really), "parameter %d: %f instead of %f", i, changes[i], really)
	}
	testing.expect(test, compared == 300)
}

// It can learn something that only the tree says: is the same variable on both sides?
@(test)
test_learning :: proc(test: ^testing.T) {
	examples := make([]Example, 600)
	defer { for e in examples { delete(e.tokens); delete(e.answers) }; delete(examples) }
	rand.reset(5)
	for &e in examples {
		e.tokens = make([]Token, 4)
		a, b := u8(1 + rand.int_max(6)), u8(1 + rand.int_max(6))
		if rand.int_max(2) == 0 do b = a
		copy(e.tokens, []Token{{kind = 1}, {kind = 2, parent = 0}, {kind = 3, name = a, parent = 1}, {kind = 3, name = b, child = 1, parent = 1}})
		e.answers = make([]Answer, 1)
		e.answers[0] = {0, a == b, 1}
	}
	n := new(Network)
	defer free(n)
	begin_randomly(n, 2)
	train(n, examples[:500], 25, 4, 3)
	trace := new(Trace)
	defer free(trace)
	right := 0
	for e in examples[500:] do if (run(n, e.tokens, trace)[0] > 0) == e.answers[0].is_true do right += 1
	testing.expectf(test, right >= 95, "only %d of 100 are right", right)
}

// Break ties at random. The written idea shares the remaining places with all the others that scored as well.
chance_of_selection :: proc(better, same, most: int) -> f64 {
	return f64(clamp(most - better, 0, same + 1)) / f64(same + 1)
}

@(test)
test_chance_of_selection :: proc(test: ^testing.T) {
	testing.expect(test, chance_of_selection(0, 1, 1) == 0.5)
	testing.expect(test, chance_of_selection(2, 3, 3) == 0.25)
	testing.expect(test, chance_of_selection(3, 1, 3) == 0)
	testing.expect(test, chance_of_selection(2, 0, 3) == 1)
	testing.expect(test, chance_of_selection(0, 3, 24) == 1)
}
