package learning

import "base:intrinsics"
import "core:math"
import "core:math/rand"
import "core:simd"

/*
A small transformer that reads a formula as a tree. It has no names in it: a token only says what kind of node it is, what type that has,
which child it is, and for a variable that it is the first, second, ... one that is seen. So another name for a variable changes nothing.

	rows of numbers    each token is the sum of what is learned about its five parts
	BLOCKS times       every token looks at the others (attention) and then thinks about what it has seen (two layers). How much it
	                   looks at another one also depends on how these are related in the tree: parent, child, sibling, the same variable
	the end            the mean of all tokens and the first one give one number for each question, see Output

Everything is written out, also the way back that says in which direction each parameter has to go. test_gradients() compares that with
what really happens when a parameter is changed a bit.
*/
WIDTH :: 32
HEADS :: 4
HEAD_WIDTH :: WIDTH / HEADS
HIDDEN :: 64
BLOCKS :: 2
MOST_TOKENS :: 96

Token :: struct {
	kind, type, child, name, number: u8,
	parent: u8, // where it is in the list, and the first one is its own
}

KINDS :: 64
TYPES :: 8
CHILDREN :: 8
NAMES :: 32
NUMBERS :: 8
ROWS :: KINDS + TYPES + CHILDREN + NAMES + NUMBERS

Relation :: enum u8 { None, Itself, Parent, Child, Sibling, Same_Name, Root }

OUTPUTS :: 96

Block :: struct($T: typeid) {
	norm, second_norm: [WIDTH]T,
	query, key, value, out: [WIDTH * WIDTH]T,
	relations: [HEADS * len(Relation)]T,
	wide: [WIDTH * HIDDEN]T,
	bias: [HIDDEN]T,
	narrow: [HIDDEN * WIDTH]T,
}

Network :: struct {
	rows: [ROWS * WIDTH]f32,
	blocks: [BLOCKS]Block(f32),
	norm: [WIDTH]f32,
	last: [2 * WIDTH * OUTPUTS]f32,
	last_bias: [OUTPUTS]f32,
}

PARAMETERS :: size_of(Network) / size_of(f32)
parameters :: proc(n: ^Network) -> []f32 { return ([^]f32)(n)[:PARAMETERS] }

// What each token was at every step, for the way back
Trace :: struct {
	count: int,
	tokens: []Token,
	relations: [MOST_TOKENS * MOST_TOKENS]Relation,
	steps: [BLOCKS]Steps,
	x, normed: [MOST_TOKENS * WIDTH]f32,
	scale: [MOST_TOKENS]f32,
	pooled: [2 * WIDTH]f32,
	outputs: [OUTPUTS]f32,
}

Steps :: struct {
	normed, second_normed, q, k, v, seen, middle: [MOST_TOKENS * WIDTH]f32,
	scale, second_scale: [MOST_TOKENS]f32,
	looks: [HEADS * MOST_TOKENS * MOST_TOKENS]f32,
	hidden: [MOST_TOKENS * HIDDEN]f32,
}

begin_randomly :: proc(n: ^Network, seed: u64) {
	context.random_generator = rand.default_random_generator()
	rand.reset(seed)
	fill :: proc(part: []f32, size: f32) { for &x in part do x = size * rand.float32_normal(0, 1) }
	fill(n.rows[:], 0.5)
	for &b in n.blocks {
		b.norm, b.second_norm = 1, 1
		for part in ([][]f32{b.query[:], b.key[:], b.value[:]}) do fill(part, 1 / math.sqrt(f32(WIDTH)))
		fill(b.wide[:], 1 / math.sqrt(f32(WIDTH)))
		fill(b.out[:], 0.3 / math.sqrt(f32(WIDTH)))
		fill(b.narrow[:], 0.3 / math.sqrt(f32(HIDDEN)))
	}
	n.norm = 1
	fill(n.last[:], 0.02)
}

// 'count' numbers, always a multiple of 8
add_times :: #force_inline proc(target, source: [^]f32, x: f32, count: int) {
	for k := 0; k < count; k += HEAD_WIDTH {
		place := (^Part)(target[k:])
		intrinsics.unaligned_store(place, intrinsics.unaligned_load(place) + Part(x) * intrinsics.unaligned_load((^Part)(source[k:])))
	}
}

// out += a * b, with 'count' rows of 'from' numbers in a
multiply :: proc(out, a, b: []f32, count, from, to: int) {
	for i in 0..<count do for j in 0..<from {
		x := a[i * from + j]
		if x != 0 do add_times(raw_data(out)[i * to:], raw_data(b)[j * to:], x, to)
	}
}

// The way back: what 'out' would like to change is what a and b would like to change
multiply_back :: proc(d_out, a, b, d_a, d_b: []f32, count, from, to: int) {
	for i in 0..<count {
		change := raw_data(d_out)[i * to:]
		for j in 0..<from {
			row := raw_data(b)[j * to:]
			sum: Part
			for k := 0; k < to; k += HEAD_WIDTH do sum += intrinsics.unaligned_load((^Part)(change[k:])) * intrinsics.unaligned_load((^Part)(row[k:]))
			d_a[i * from + j] += simd.reduce_add_pairs(sum)
			if x := a[i * from + j]; x != 0 do add_times(raw_data(d_b)[j * to:], change, x, to)
		}
	}
}

// Every row gets the length 1 on average, times what is learned for each number in it
normalize :: proc(out, x: []f32, gains: ^[WIDTH]f32, scale: []f32, count: int) {
	for i in 0..<count {
		row, target := x[i * WIDTH:][:WIDTH], out[i * WIDTH:][:WIDTH]
		sum: f32 = 1e-5
		for v in row do sum += v * v
		scale[i] = 1 / math.sqrt(sum / WIDTH)
		for &t, k in target do t = row[k] * scale[i] * gains[k]
	}
}

normalize_back :: proc(d_out, x, d_x: []f32, gains, d_gains: ^[WIDTH]f32, scale: []f32, count: int) {
	for i in 0..<count {
		row, change, target := x[i * WIDTH:][:WIDTH], d_out[i * WIDTH:][:WIDTH], d_x[i * WIDTH:][:WIDTH]
		s := scale[i]
		along: f32
		for v, k in row {
			d_gains[k] += change[k] * v * s
			along += change[k] * gains[k] * v
		}
		for &t, k in target do t += s * change[k] * gains[k] - s * s * s / WIDTH * along * row[k]
	}
}

find_relations :: proc(t: ^Trace) {
	count := t.count
	for a, i in t.tokens[:count] do for b, j in t.tokens[:count] {
		relation := Relation.None
		switch {
		case i == j: relation = .Itself
		case int(a.parent) == j && j != 0: relation = .Parent
		case int(b.parent) == i && i != 0: relation = .Child
		case a.name != 0 && a.name == b.name && a.kind == b.kind: relation = .Same_Name
		case i == 0 || j == 0: relation = .Root
		case a.parent == b.parent: relation = .Sibling
		}
		t.relations[i * count + j] = relation
	}
}

rows_of :: proc(token: Token) -> [5]int {
	return {int(token.kind) % KINDS, KINDS + int(token.type) % TYPES, KINDS + TYPES + int(token.child) % CHILDREN, KINDS + TYPES + CHILDREN + int(token.name) % NAMES, KINDS + TYPES + CHILDREN + NAMES + int(token.number) % NUMBERS}
}

// What belongs to one head, of one token
Part :: #simd[HEAD_WIDTH]f32
part_of :: #force_inline proc(rows: []f32, i, head: int) -> Part { return intrinsics.unaligned_load((^Part)(raw_data(rows)[i * WIDTH + head * HEAD_WIDTH:])) }
add_part :: #force_inline proc(rows: []f32, i, head: int, part: Part) {
	place := (^Part)(raw_data(rows)[i * WIDTH + head * HEAD_WIDTH:])
	intrinsics.unaligned_store(place, intrinsics.unaligned_load(place) + part)
}

// e^(x - most), and their sum. 2^n is written into the bits of the number, and the rest is a polynomial that is off by less than 0.0001.
exponentials :: proc(all: []f32, most: f32) -> (sum: f32) {
	exponential :: #force_inline proc(x: Part) -> Part {
		x := simd.max(x * Part(1.44269504), Part(-100))
		n := simd.floor(x)
		f := x - n
		p := Part(1) + f * (Part(0.6951786) + f * (Part(0.2261697) + f * Part(0.0782455)))
		return p * transmute(Part)(simd.shl((#simd[HEAD_WIDTH]i32)(n) + 127, (#simd[HEAD_WIDTH]u32)(23)))
	}
	for i := 0; i < len(all); i += HEAD_WIDTH {
		some: [HEAD_WIDTH]f32
		count := copy(some[:], all[i:])
		some = transmute([HEAD_WIDTH]f32)exponential(transmute(Part)some - Part(most))
		for x, j in some[:count] {
			all[i+j] = x
			sum += x
		}
	}
	return
}

HEAD_SCALE :: 0.35355339 // 1 / sqrt(HEAD_WIDTH)

run :: proc(n: ^Network, tokens: []Token, t: ^Trace) -> ^[OUTPUTS]f32 {
	count := min(len(tokens), MOST_TOKENS)
	t.count, t.tokens = count, tokens[:count]
	find_relations(t)
	x := t.x[:count * WIDTH]
	for token, i in t.tokens {
		row := x[i * WIDTH:][:WIDTH]
		for &v in row do v = 0
		for from in rows_of(token) do for &v, k in row do v += n.rows[from * WIDTH + k]
	}
	for &b, layer in n.blocks {
		s := &t.steps[layer]
		normalize(s.normed[:], x, &b.norm, s.scale[:], count)
		for part in ([][]f32{s.q[:count * WIDTH], s.k[:count * WIDTH], s.v[:count * WIDTH], s.seen[:count * WIDTH], s.hidden[:count * HIDDEN]}) do for &v in part do v = 0
		multiply(s.q[:], s.normed[:], b.query[:], count, WIDTH, WIDTH)
		multiply(s.k[:], s.normed[:], b.key[:], count, WIDTH, WIDTH)
		multiply(s.v[:], s.normed[:], b.value[:], count, WIDTH, WIDTH)
		for h in 0..<HEADS do for i in 0..<count {
			looks := s.looks[(h * count + i) * count:][:count]
			q := part_of(s.q[:], i, h)
			most: f32 = min(f32)
			#no_bounds_check for &look, j in looks {
				look = simd.reduce_add_pairs(q * part_of(s.k[:], j, h)) * HEAD_SCALE + b.relations[h * len(Relation) + int(t.relations[i * count + j])]
				most = max(most, look)
			}
			sum := exponentials(looks, most)
			seen: Part
			#no_bounds_check for &look, j in looks {
				look /= sum
				seen += Part(look) * part_of(s.v[:], j, h)
			}
			add_part(s.seen[:], i, h, seen)
		}
		multiply(x, s.seen[:], b.out[:], count, WIDTH, WIDTH)
		copy(s.middle[:], x)
		normalize(s.second_normed[:], x, &b.second_norm, s.second_scale[:], count)
		multiply(s.hidden[:], s.second_normed[:], b.wide[:], count, WIDTH, HIDDEN)
		for &v, i in s.hidden[:count * HIDDEN] do v = max(v + b.bias[i % HIDDEN], 0)
		multiply(x, s.hidden[:], b.narrow[:], count, HIDDEN, WIDTH)
	}
	normalize(t.normed[:], x, &n.norm, t.scale[:], count)
	t.pooled = 0
	for i in 0..<count do for k in 0..<WIDTH do t.pooled[k] += t.normed[i * WIDTH + k] / f32(count)
	for k in 0..<WIDTH do t.pooled[WIDTH + k] = t.normed[k]
	t.outputs = n.last_bias
	multiply(t.outputs[:], t.pooled[:], n.last[:], 1, 2 * WIDTH, OUTPUTS)
	return &t.outputs
}

// 'wanted' is how the outputs should change, and the result is added to d.
run_back :: proc(n, d: ^Network, t: ^Trace, wanted: ^[OUTPUTS]f32) {
	Buffers :: struct {
		x, normed, second_normed, q, k, v, seen, middle: [MOST_TOKENS * WIDTH]f32,
		hidden: [MOST_TOKENS * HIDDEN]f32,
	}
	b := new(Buffers, context.temp_allocator)
	count := t.count
	d_pooled: [2 * WIDTH]f32
	d.last_bias += wanted^
	multiply_back(wanted[:], t.pooled[:], n.last[:], d_pooled[:], d.last[:], 1, 2 * WIDTH, OUTPUTS)
	for i in 0..<count do for k in 0..<WIDTH do b.normed[i * WIDTH + k] = d_pooled[k] / f32(count)
	for k in 0..<WIDTH do b.normed[k] += d_pooled[WIDTH + k]
	normalize_back(b.normed[:], t.x[:], b.x[:], &n.norm, &d.norm, t.scale[:], count)
	#reverse for &block, layer in n.blocks {
		s, changes := &t.steps[layer], &d.blocks[layer]
		x := b.x[:count * WIDTH] // the change of what comes out, and at the end the one of what goes in
		b.hidden, b.second_normed, b.normed, b.seen, b.q, b.k, b.v = 0, 0, 0, 0, 0, 0, 0
		multiply_back(x, s.hidden[:], block.narrow[:], b.hidden[:], changes.narrow[:], count, HIDDEN, WIDTH)
		for &v, i in b.hidden[:count * HIDDEN] {
			if s.hidden[i] <= 0 do v = 0
			changes.bias[i % HIDDEN] += v
		}
		multiply_back(b.hidden[:], s.second_normed[:], block.wide[:], b.second_normed[:], changes.wide[:], count, WIDTH, HIDDEN)
		normalize_back(b.second_normed[:], s.middle[:], x, &block.second_norm, &changes.second_norm, s.second_scale[:], count)
		multiply_back(x, s.seen[:], block.out[:], b.seen[:], changes.out[:], count, WIDTH, WIDTH)
		for h in 0..<HEADS do for i in 0..<count {
			looks := s.looks[(h * count + i) * count:][:count]
			change := part_of(b.seen[:], i, h)
			wishes: [MOST_TOKENS]f32
			mean: f32
			#no_bounds_check for look, j in looks {
				wishes[j] = simd.reduce_add_pairs(change * part_of(s.v[:], j, h))
				mean += look * wishes[j]
				add_part(b.v[:], j, h, Part(look) * change)
			}
			q := part_of(s.q[:], i, h)
			d_q: Part
			#no_bounds_check for look, j in looks {
				wish := look * (wishes[j] - mean)
				changes.relations[h * len(Relation) + int(t.relations[i * count + j])] += wish
				d_q += Part(wish * HEAD_SCALE) * part_of(s.k[:], j, h)
				add_part(b.k[:], j, h, Part(wish * HEAD_SCALE) * q)
			}
			add_part(b.q[:], i, h, d_q)
		}
		multiply_back(b.q[:], s.normed[:], block.query[:], b.normed[:], changes.query[:], count, WIDTH, WIDTH)
		multiply_back(b.k[:], s.normed[:], block.key[:], b.normed[:], changes.key[:], count, WIDTH, WIDTH)
		multiply_back(b.v[:], s.normed[:], block.value[:], b.normed[:], changes.value[:], count, WIDTH, WIDTH)
		before := t.steps[layer-1].middle[:] if layer > 0 else nil
		// What went into this block: the one before it has only kept what it was in its middle, so that is calculated again.
		input := make([]f32, count * WIDTH, context.temp_allocator)
		if layer > 0 {
			copy(input, before[:count * WIDTH])
			multiply(input, t.steps[layer-1].hidden[:], n.blocks[layer-1].narrow[:], count, HIDDEN, WIDTH)
		} else do for token, i in t.tokens do for from in rows_of(token) do for k in 0..<WIDTH do input[i * WIDTH + k] += n.rows[from * WIDTH + k]
		normalize_back(b.normed[:], input, x, &block.norm, &changes.norm, s.scale[:], count)
	}
	for token, i in t.tokens do for from in rows_of(token) do for k in 0..<WIDTH do d.rows[from * WIDTH + k] += b.x[i * WIDTH + k]
}

chance :: proc(output: f32) -> f32 { return 1 / (1 + math.exp(-output)) }
