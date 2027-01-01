package main

import "core:encoding/cbor"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strings"
import "core:time"
import "learning"
import "z3"

/*
Which strategy is tried first for a check, and which ideas for an invariant are worth a proof: that depends on what the formula looks
like, and it is learned from proofs instead of written down.

	1prover -record-training:DIRECTORY test    tries all strategies for all that isn't easy, and writes down what each of them has achieved.
	                                           And it leaves out each invariant once, and writes down what else is true there
	1prover -train:DIRECTORY test              learns from that, see learning/, and writes learning/network.bin, which the next build has in
	                                           it. Before that it tests how good this is for directories that it hasn't learned from

What it learns can only change the order, and so how long something takes. What counts as proved is still decided by Z3 alone.
*/

// The first output of the other networks: does an idea look like an invariant that somebody has written, see ideas.odin
IS_WRITTEN :: 0

/*
What an attempt promises is counted: of all the checks where every kind of attempt was recorded, how many would it have proved by now, and how long would
that have taken? The best end of its next slice is the one with the most proofs in each millisecond. When something hasn't worked, then
all recorded checks where it would have worked by then hardly count anymore, because this one isn't like them. The network says for a certain formula
how much more likely than usual each kind of attempt is.
*/
SLICES :: [?]u32{15, 30, 60, 120, 250, 500, 1000, 3000}
RECORDED_MILLISECONDS :: 1000 // nothing was recorded for longer
Rates :: [8]f32 // the proofs in each millisecond, if it goes on until the end of that slice
#assert(len(SLICES) == len(Rates))

A_PROCESS :: 3 // milliseconds to start one
BOOST :: 3 // for what has worked for another check of the same theorem
SOFT :: 0.02 // so much a recorded check still counts that this one isn't like
OPEN :: 20 // so many times what is usual for all kinds is added, for the ones that were seldom tried
CAREFUL :: 10 // milliseconds more, so that a single proof doesn't say much

has_worked: [KINDS_OF_ATTEMPTS]int // in this theorem

Outlook :: struct {
	model: ^Learned,
	failed_until: [KINDS_OF_ATTEMPTS]u32,
	weights: [MOST_CASES]f32,
	likely: [KINDS_OF_ATTEMPTS]Chances, // than usual
}

outlook_for :: proc(check: Check) -> ^Outlook {
	if learned == nil || verifier.is_small do return new(Outlook)
	outputs := outputs_of(&learned.for_strategies, tokens_of(check)) if TRUST > 0 else {}
	return begin_outlook(learned, &outputs, TRUST)
}

begin_outlook :: proc(l: ^Learned, outputs: ^[learning.OUTPUTS]f32, trust: f32) -> ^Outlook {
	o := new(Outlook)
	o.model, o.weights = l, l.weights
	for &likely, kind in o.likely do for &x, i in likely do x = math.pow((learning.chance(outputs[output_for(kind, i)]) + 0.02) / (l.usual[kind][i] + 0.02), trust)
	return o
}

note_failure :: proc(o: ^Outlook, kind: int, milliseconds: u32) {
	if o == nil || o.model == nil do return
	// A later pause only contradicts wins since the previous pause.
	previous := o.failed_until[kind]
	if milliseconds <= previous do return
	o.failed_until[kind] = milliseconds
	for one, i in o.model.cases do if one[kind] > f32(previous) && one[kind] <= f32(milliseconds) do o.weights[i] *= SOFT
}

rates_of :: proc(o: ^Outlook, attempt: ^Attempt) -> (rates: Rates) {
	slices := SLICES
	spent := f32(attempt.spent)
	again := spent + A_PROCESS if attempt.state == .Waiting else 0 // what it has to do once more
	if o == nil || o.model == nil { // each of them is as good as the others, and the longer the worse
		for end, i in slices do if f32(end) > spent do rates[i] = 0.1 / (f32(end) - spent + again + CAREFUL)
		return
	}
	won, cost: Rates
	won_late, cost_late: f32
	for one, i in o.model.cases do if x := one[attempt.kind]; x != 0 {
		needed, weight := abs(x), o.weights[i]
		if needed > slow_enough { // whatever has failed here
			cost_late += o.model.weights[i] * (min(needed, RECORDED_MILLISECONDS) - slow_enough)
			if x > 0 do won_late += o.model.weights[i]
		}
		if needed <= spent do continue
		for end, j in slices[:len(slices)-1] {
			cost[j] += weight * (min(needed, f32(end)) - spent + again)
			if x > 0 && needed <= f32(end) do won[j] += weight
		}
	}
	slow_enough :: 250
	at := 0
	for end, i in slices do if attempt.spent >= end do at = i + 1
	for end, i in slices[:len(slices)-1] do if f32(end) > spent {
		usual := o.model.average[at][i]
		limit := 0
		for limit < len(LIMITS) - 1 && end > LIMITS[limit] do limit += 1
		rates[i] = (won[i] + OPEN * usual.chance) / (cost[i] + OPEN * (usual.cost + again) + CAREFUL) * o.likely[attempt.kind][limit]
	}
	// Nobody knows what happens after that. But what often needed some time is more likely to need even more.
	if attempt.spent >= RECORDED_MILLISECONDS do rates[len(slices)-1] = won_late / (cost_late + 750) / 3
	return
}

PLAIN :: len(Strategy) // the first strategy again, with other random numbers and the formula as it is
STRICT :: PLAIN + 1
ONLY_TERMS :: PLAIN + 2 // lemmas, only for the terms that are there
OTHER_INDUCTION :: PLAIN + 3
ONE_LESS :: PLAIN + 4
PRODUCTS_WITH_LEMMAS :: PLAIN + 5
LEAN :: PLAIN + 6 // is added for the smaller question, see can_be_lean()
KINDS_OF_ATTEMPTS :: 2 * LEAN

kind_of_attempt :: proc(attempt: Attempt, first: Strategy) -> (kind: int) {
	kind = int(attempt.strategy)
	#partial switch attempt.strategy {
	case .Products: if attempt.variant > 0 do kind = PRODUCTS_WITH_LEMMAS
	case .Unfold_With_Lemmas:
		if attempt.variant == WITH_ONE_LESS do kind = ONE_LESS
		else if verifier.checks[attempt.checks[0]].way > 0 do kind = OTHER_INDUCTION
		else if attempt.variant == 0 do kind = ONLY_TERMS
	}
	if attempt.strategy == first && attempt.seed != 0 do kind = PLAIN
	if attempt.is_strict do kind = STRICT
	return kind + LEAN if attempt.is_lean else kind
}

// The outputs of the network for the strategies: does an attempt of this kind prove it within that limit?
LIMITS := [?]u32{30, 170, 1000}
Chances :: [len(LIMITS)]f32
output_for :: proc(kind, limit: int) -> int { return kind * len(LIMITS) + limit }
#assert(KINDS_OF_ATTEMPTS * len(LIMITS) <= learning.OUTPUTS)

MOST_RECORDED :: 16 // of a theorem, or a few large ones would decide everything

Recorded :: struct {
	place: string, // the directory, for a fair test
	theorem: string,
	question: int, // > 0 for ideas: the ones with the same number were possible instead of each other
	is_written: bool, // the one of them that somebody has written there
	tokens: []learning.Token,
	tries: []Recorded_Try,
}

Recorded_Try :: struct {
	kind: u8,
	is_proved: bool,
	before, milliseconds: u16, // of the processor, until the question is there and for the answer
}

Reader :: struct {
	tokens: [dynamic]learning.Token,
	names: map[rawptr]u8,
	words: map[string]u8,
	most: int,
}

// Every kind of operation that matters has its own number, and the others share some.
kind_of_token :: proc(term: Term) -> u8 {
	@(static, rodata) KINDS := [?]i32{
		z3.OP_EQ, z3.OP_ITE, z3.OP_AND, z3.OP_OR, z3.OP_IFF, z3.OP_NOT, z3.OP_IMPLIES, z3.OP_OEQ, z3.OP_ANUM, z3.OP_LE, z3.OP_GE, z3.OP_LT, z3.OP_GT, z3.OP_ADD, z3.OP_SUB,
		z3.OP_UMINUS, z3.OP_MUL, z3.OP_IDIV, z3.OP_MOD, z3.OP_TO_REAL, z3.OP_STORE, z3.OP_CONST_ARRAY, z3.OP_SELECT, z3.OP_DT_ACCESSOR, z3.OP_SEQ_CONCAT,
	}
	FIRST :: 10
	#partial switch ast_kind(term) {
	case .NUMERAL_AST: return 5
	case .VAR_AST: return 6
	case .QUANTIFIER_AST: return 7
	case .APP_AST:
	case: return 4
	}
	kind := function_kind(function_of(term))
	if kind == z3.OP_UNINTERPRETED do return 8 if argument_count(term) == 0 else 9
	if i, is_known := slice.linear_search(KINDS[:], kind); is_known do return u8(FIRST + i)
	#assert(FIRST + len(KINDS) < 40)
	return u8(40 + kind % 24)
}

read_term :: proc(r: ^Reader, term: Term, parent, child: int) {
	if len(r.tokens) >= r.most do return
	here := len(r.tokens)
	token := learning.Token{kind = kind_of_token(term), parent = u8(parent), child = u8(min(child, learning.CHILDREN - 1))}
	sort := sort_in(term)
	switch {
	case sort == int_sort: token.type = 1
	case: token.type = u8(2 + int(z3.get_sort_kind(z3_context, sort)) % 6)
	}
	name :: proc(r: ^Reader, thing: rawptr) -> u8 {
		if thing not_in r.names do r.names[thing] = u8(min(len(r.names) + 1, learning.NAMES - 1))
		return r.names[thing]
	}
	#partial switch ast_kind(term) {
	case .NUMERAL_AST:
		n, is_known := known_number(term)
		token.number = u8(1 if !is_known else 2 if n == 0 else 3 if n == 1 else 4 if n == -1 else 5 if n < 0 else 6 if n < 100 else 7)
		append(&r.tokens, token)
	case .VAR_AST:
		token.name = u8(learning.NAMES / 2 + int(z3.get_index_value(z3_context, term)) % (learning.NAMES / 2))
		append(&r.tokens, token)
	case .QUANTIFIER_AST:
		append(&r.tokens, token)
		read_term(r, z3.get_quantifier_body(z3_context, term), here, 0)
	case:
		kind := function_kind(function_of(term))
		if kind == z3.OP_UNINTERPRETED || kind == z3.OP_DT_ACCESSOR do token.name = name(r, function_of(term))
		append(&r.tokens, token)
		for i in 0..<argument_count(term) do read_term(r, argument(term, i), here, i)
	}
}

// First what has to be proved, and then what is known: the parts with the same variables first, and the ones that came last, because these
// are about what has just happened.
tokens_of :: proc(check: Check) -> []learning.Token {
	r := Reader{most = learning.MOST_TOKENS / 2}
	append(&r.tokens, learning.Token{kind = 1})
	flags := [?]bool{
		uses_recursive_functions(), len(verifier.facts) > 0, verifier.has_reals, verifier.theorem.lemma != nil, has_automatic_lemmas(), verifier.has_sets, verifier.has_bits, check.has_facts,
	}
	for flag, i in flags do if flag do append(&r.tokens, learning.Token{kind = 3, name = u8(i + 1)})
	read_term(&r, check.condition, 0, 0)
	in_goal := make(map[Term]bool, context.temp_allocator)
	for part in subterms(check.condition) do if is_application(part) && argument_count(part) == 0 do in_goal[part] = true
	r.most = learning.MOST_TOKENS
	parts := conjuncts(and(may_assume(check), check.path))
	for is_related in ([2]bool{true, false}) do #reverse for part in parts {
		is_one := false
		for other in subterms(part) do is_one ||= in_goal[other]
		if is_one == is_related && len(r.tokens) < r.most do read_term(&r, part, 0, 1)
	}
	return r.tokens[:]
}

NETWORKS :: 3 // one alone is a matter of luck, so it is the mean of what they say

Learned :: struct {
	for_strategies, for_ideas: [NETWORKS]learning.Network,
	usual: [KINDS_OF_ATTEMPTS]Chances, // whatever the formula is
	cases: [MOST_CASES][KINDS_OF_ATTEMPTS]f32, // the recorded checks: the milliseconds until a proof, or negative if there is none by then. 0 if that isn't possible there
	weights: [MOST_CASES]f32,
	average: [len(Rates)][len(Rates)]struct { chance, cost: f32 }, // of all kinds, from the end of one slice (or the beginning) until the end of another
}

MOST_CASES :: 512

NETWORK := #load("learning/network.bin")

learned: ^Learned

numbers_in :: proc(l: ^Learned) -> []f32 { return ([^]f32)(l)[:size_of(Learned) / size_of(f32)] }

outputs_of :: proc(networks: ^[NETWORKS]learning.Network, tokens: []learning.Token) -> (outputs: [learning.OUTPUTS]f32) {
	@(static) trace: ^learning.Trace
	if trace == nil do trace = new(learning.Trace, permanent_allocator)
	for &n in networks do outputs += learning.run(&n, tokens, trace)^ / NETWORKS
	return
}

// It is stored with 16 bits for each number.
load_network :: proc() {
	if options.untrained || options.train != "" do return
	if len(NETWORK) != size_of(Learned) / 2 {
		fmt.eprintln("learning/network.bin doesn't fit to this build anymore, so nothing learned is used. Make it again with -record-training and -train, see choices.odin")
		return
	}
	learned = new(Learned, permanent_allocator)
	for &x, i in numbers_in(learned) do x = f32((^f16)(&NETWORK[2 * i])^)
}

save_network :: proc(l: ^Learned, path: string) {
	halves := make([]f16, size_of(Learned) / size_of(f32))
	for x, i in numbers_in(l) do halves[i] = f16(x)
	if error := os.write_entire_file(path, slice.to_bytes(halves)); error != nil do fmt.eprintfln("%s can't be written: %v", path, error)
}

TRUST :: 1 // in what the network says

// Recording -------------------------------------------------------------------------------------------------------------------------

record_choices :: proc(states: []Check_State, work: ^time.Duration) {
	all: [dynamic]Recorded
	theorem := verifier.theorem
	directory := directory_of(source_of(line_of(theorem)).path)
	if os.exists(path_of_record(directory, "")) do return
	recorded := 0
	note_world()
	clear(&proved_questions) // or what has just been proved would look as if it takes no time
	for check, i in verifier.checks {
		if check.is_about_requires || check.condition == true_formula || check.path == false_formula || recorded >= MOST_RECORDED do continue
		if check.candidate > 0 && !verifier.candidates[check.candidate].is_used do continue
		state: Check_State
		if try_alone(i, {strategy = strategies_for(check)[0], milliseconds = FIRST_MILLISECONDS, is_first = true}, &state).is_proved do continue // all others are only needed if this isn't
		recorded += 1
		tries: [dynamic]Recorded_Try
		for attempt in attempts_for(i, state) do if attempt.milliseconds == 0 {
			attempt := attempt
			attempt.milliseconds = RECORDED_MILLISECONDS
			append(&tries, try_alone(i, attempt, &state))
		}
		append(&all, Recorded{place = directory, theorem = theorem.name, tokens = tokens_of(check), tries = tries[:]})
	}
	write_record(all[:], "")
}

write_record :: proc(all: []Recorded, what: string) {
	if len(all) == 0 do return
	encoded, error := cbor.marshal(all)
	if error == nil do _ = os.write_entire_file(path_of_record(all[0].place, what), encoded)
}

path_of_record :: proc(directory, what: string) -> string { return fmt.tprintf("%s/%s%s.cbor", options.record, hash_of(directory, verifier.theorem.key)[:16], what) }

// Each part of an invariant that somebody has written is left out once: then it is the right answer, and what else is true there isn't.
record_ideas :: proc() {
	if !find_ideas() do return
	theorem := verifier.theorem
	directory := directory_of(source_of(line_of(theorem)).path)
	all: [dynamic]Recorded
	question := 0
	for loop in verifier.collected.loops do for written, number in loop.written {
		question += 1
		append(&all, Recorded{place = directory, theorem = theorem.name, question = question, is_written = true, tokens = tokens_of_idea({node = written}, loop, number)})
		others: [dynamic]Idea
		for idea in verifier.collected.ideas do if idea.loop == loop.offset {
			is_written := false
			for other in loop.written do is_written ||= text_of_new_node(other) == text_of_new_node(idea.node)
			if !is_written do append(&others, idea)
		}
		for idea in others do append(&all, Recorded{place = directory, theorem = theorem.name, question = question, tokens = tokens_of_idea(idea, loop, number)})
	}
	write_record(all[:], "_ideas")
}

try_alone :: proc(position: int, attempt: Attempt, state: ^Check_State) -> (try: Recorded_Try) {
	attempt := attempt
	attempt.checks, attempt.world = {position}, len(verifier.worlds) - 1
	attempt.process, attempt.pipe = start_process()
	try = {kind = u8(kind_of_attempt(attempt, strategies_for(verifier.checks[position])[0])), milliseconds = u16(attempt.milliseconds)}
	if attempt.process == 0 {
		start := time_of_processor()
		make_attempt(attempt)
		end := time_of_processor()
		question := time_of_question if time_of_question != 0 else end // it may be proved without one
		try.before = u16(clamp(time.duration_milliseconds(question - start), 0, 60_000))
		try.milliseconds = u16(clamp(time.duration_milliseconds(end - question), 0, 60_000))
		write_all(attempt.pipe, mem.ptr_to_bytes(&try))
		end_now()
	}
	for read_more(attempt.pipe, &attempt.received) {}
	close_pipe(attempt.pipe)
	end_of(attempt.process)
	if len(attempt.received) >= size_of(try) do mem.copy(&try, &attempt.received[len(attempt.received)-size_of(try)], size_of(try))
	answer, _ := answer_for(attempt, 0)
	try.is_proved = answer.kind >= PROVED
	note_lean(state, answer)
	return
}

// Learning --------------------------------------------------------------------------------------------------------------------------

read_records :: proc(directory: string) -> []Recorded {
	all: [dynamic]Recorded
	infos, error := os.read_all_directory_by_path(directory, context.allocator)
	if error != nil do return nil
	slice.sort_by(infos, proc(a, b: os.File_Info) -> bool { return a.name < b.name })
	for info in infos do if strings.has_suffix(info.name, ".cbor") {
		bytes, _ := os.read_entire_file(fmt.tprintf("%s/%s", directory, info.name), context.allocator)
		some: []Recorded
		if cbor.unmarshal(bytes, &some) == nil do append(&all, ..some)
	}
	return all[:]
}

// Until there is an answer, with everything that comes before the question. Negative if that is no proof.
time_of :: proc(try: Recorded_Try) -> f32 {
	needed := max(f32(try.before) + f32(try.milliseconds), 1)
	return needed if try.is_proved && needed <= RECORDED_MILLISECONDS else -min(needed, RECORDED_MILLISECONDS)
}

answers_of :: proc(one: Recorded) -> []learning.Answer {
	answers: [dynamic]learning.Answer
	for try in one.tries do for limit, i in LIMITS {
		append(&answers, learning.Answer{u8(output_for(int(try.kind), i)), time_of(try) > 0 && time_of(try) <= f32(limit), 1 / f32(len(LIMITS))})
	}
	return answers[:]
}

FOLDS :: 5
EACH_OF_OTHERS :: 3
ROUNDS_FOR_STRATEGIES :: 25
ROUNDS_FOR_IDEAS :: 8

is_provable :: proc(one: Recorded) -> bool {
	for try, i in one.tries do if time_of(try) > 0 do return true
	return false
}

// Each directory belongs to one part, so what is in it is never both learned and tested.
part_of_place :: proc(place: string) -> int {
	sum := 7
	for c in place do sum = (sum * 31 + int(c)) % 1_000_003
	return sum % FOLDS
}

// Without the ones of one part
learn_from :: proc(records: []Recorded, without: int) -> ^Learned {
	l := new(Learned)
	strategies, ideas: [dynamic]learning.Example
	provable: [dynamic]Recorded
	right: Recorded
	others := 0
	for one in records do if part_of_place(one.place) != without do switch {
	case one.question > 0 && one.is_written: right, others = one, 0
	case one.question > 0: // which one is better, of two that are true at the same loop
		others += 1
		if one.question == right.question && one.theorem == right.theorem && one.place == right.place && others % EACH_OF_OTHERS == 0 do append(&ideas, learning.Example{tokens = right.tokens, worse = one.tokens})
	case is_provable(one): // the others say nothing about which one is better
		append(&strategies, learning.Example{tokens = one.tokens, answers = answers_of(one)})
		append(&provable, one)
	}
	make_table(l, provable[:])
	threads := options.jobs if options.jobs > 0 else max(os.get_processor_core_count() - 1, 1)
	for i in 0..<NETWORKS {
		learning.begin_randomly(&l.for_strategies[i], u64(i + 1))
		learning.train(&l.for_strategies[i], strategies[:], ROUNDS_FOR_STRATEGIES, threads, u64(i + 1))
		learning.begin_randomly(&l.for_ideas[i], u64(i + 1))
		learning.train(&l.for_ideas[i], ideas[:], ROUNDS_FOR_IDEAS, threads, u64(i + 1))
	}
	return l
}

learn_choices :: proc() {
	records := read_records(options.train)
	for one in records do for &token in one.tokens do switch options.blind {
	case "tree": token.parent, token.child = 0, 0 // what is left is how often there is what
	case "names": token.name = 0
	case "types": token.type = 0
	case "numbers": token.number = 0
	}
	say_human_line("%d examples, %d of them ideas, and %d networks with %d parameters", len(records), slice.count_proc(records, proc(one: Recorded) -> bool { return one.question > 0 }), NETWORKS, learning.PARAMETERS)
	if len(records) == 0 do return
	results := make([]Result_Of_Test, len(records))
	for part in 0..<FOLDS {
		l := learn_from(records, part)
		for one, i in records do if part_of_place(one.place) == part {
			results[i].outputs = outputs_of(&l.for_ideas if one.question > 0 else &l.for_strategies, one.tokens)
			if one.question == 0 do for trust, j in TRUSTS {
				results[i].milliseconds[j], results[i].proved[j] = time_until_proof(one, begin_outlook(l, &results[i].outputs, trust))
			}
		}
		say_human_line("tested with part %d of %d, which it hasn't seen", part + 1, FOLDS)
	}
	test_choices(records, results)
	if options.blind == "" do save_network(learn_from(records, -1), "learning/network.bin")
}

make_table :: proc(l: ^Learned, records: []Recorded) {
	slices := SLICES
	tried: [KINDS_OF_ATTEMPTS]f32
	// The second try of each kind goes in a second row for this check, and so on.
	// Keep the cost of each try. Picking just the fastest would give the queue advance knowledge.
	next, omitted := 0, 0
	for one in records {
		counts: [KINDS_OF_ATTEMPTS]int
		rows := 0
		for try in one.tries {
			counts[try.kind] += 1
			rows = max(rows, counts[try.kind])
			tried[try.kind] += 1
			for limit, j in LIMITS do if x := time_of(try); x > 0 && x <= f32(limit) do l.usual[try.kind][j] += 1
		}
		if next + rows > MOST_CASES { // never keep only the first tries of a check
			omitted += 1
			continue
		}
		same: f32
		for other in records do if other.place == one.place && other.theorem == one.theorem do same += 1
		for i in next..<next + rows do l.weights[i] = 1 / math.sqrt(same)
		counts = {}
		for try in one.tries {
			l.cases[next + counts[try.kind]][try.kind] = time_of(try)
			counts[try.kind] += 1
		}
		next += rows
	}
	if omitted > 0 do fmt.eprintfln("strategy table: %d of %d checks did not fit in %d rows", omitted, len(records), MOST_CASES)
	for &usual, kind in l.usual do usual /= max(tried[kind], 1)
	for from in 0..=len(slices)-2 do for end, j in slices[:len(slices)-1] do if j >= from {
		spent := f32(slices[from-1]) if from > 0 else 0
		sum, won, cost: f32
		for one, i in l.cases do for x in one do if x != 0 && (from == 0 || abs(x) > spent) {
			sum += l.weights[i]
			cost += l.weights[i] * (min(abs(x), f32(end)) - spent)
			if x > 0 && x <= f32(end) do won += l.weights[i]
		}
		l.average[from][j] = {won / max(sum, 0.001), cost / max(sum, 0.001)}
	}
}

Result_Of_Test :: struct {
	outputs: [learning.OUTPUTS]f32,
	milliseconds: [len(TRUSTS)]f32,
	proved: [len(TRUSTS)]bool,
}

TRUSTS := [?]f32{0, 0.5, 1, 2}

test_choices :: proc(records: []Recorded, results: []Result_Of_Test) {
	// Where is the one that somebody has written, among all that is true at that loop?
	Rule :: enum { Learned, Short_First, Any }
	all_true := 0
	for one in records do if one.question > 0 && !one.is_written do all_true += 1
	for rule in Rule {
		limits := [?]int{1, 3, 5, 10, 24, 48}
		hits: [len(limits)]f64
		written := 0
		score :: proc(rule: Rule, one: Recorded, result: Result_Of_Test) -> f32 {
			switch rule {
			case .Learned: return result.outputs[IS_WRITTEN]
			case .Short_First:
				size := 0 // of the idea, up to where the next part begins
				for token, i in one.tokens do if i > 0 && token.kind == 0 do break
				else do size += 1
				return -f32(size)
			case .Any:
			}
			return 0
		}
		for one, i in records do if one.question > 0 && one.is_written {
			better, same := 0, 0
			for other, j in records do if other.question == one.question && other.theorem == one.theorem && other.place == one.place && !other.is_written {
				a, b := score(rule, one, results[i]), score(rule, other, results[j])
				if b > a do better += 1
				if b == a do same += 1
			}
			written += 1
			for most, j in limits do hits[j] += learning.chance_of_selection(better, same, most)
		}
		if written == 0 do break
		if rule == .Learned {
			say_human_line("ideas: %d written parts of invariants, with %.1f other true ideas each on average. Ties share places.",
				written, f64(all_true) / f64(written))
		}
		say_human("  %-12v", rule)
		for most, j in limits do say_human("  %d: %.1f %%", most, 100 * hits[j] / f64(written))
		os.write_string(human_out, "\n")
	}
	// A replay that runs out of attempts can be cheap without proving anything.
	sums, unsuccessful: [len(TRUSTS)]f32
	missed: [len(TRUSTS)]int
	best: f32
	provable, others := 0, 0
	for one, i in records do if one.question == 0 {
		if !is_provable(one) {
			others += 1
			unsuccessful += results[i].milliseconds
			continue
		}
		provable += 1
		sums += results[i].milliseconds
		for proved, j in results[i].proved do if !proved do missed[j] += 1
		least: f32 = RECORDED_MILLISECONDS
		for try in one.tries do if time_of(try) > 0 do least = min(least, time_of(try))
		best += least
	}
	say_human_line("strategies: %d checks with a recorded proof, %d without", provable, others)
	for sum, i in sums do say_human_line("  %6.1f s, %d missed, plus %.1f s on checks without a proof, network power %.1f",
		sum / 1000, missed[i], unsuccessful[i] / 1000, TRUSTS[i])
	say_human_line("  %6.1f s if one always knew the best", best / 1000)
}

time_until_proof :: proc(one: Recorded, o: ^Outlook) -> (milliseconds: f32, proved: bool) {
	slices := SLICES
	attempts := make([dynamic]Attempt, context.temp_allocator)
	times := make([dynamic]f32, context.temp_allocator)
	for try in one.tries {
		append(&attempts, Attempt{kind = int(try.kind), most = RECORDED_MILLISECONDS})
		append(&times, time_of(try))
	}
	for {
		next := -1
		best: f32
		for &attempt, i in attempts do if attempt.spent < attempt.most {
			rates := rates_of(o, &attempt)
			for end, j in slices do if end > attempt.spent && end <= attempt.most && rates[j] > best do next, best, attempt.until = i, rates[j], end
		}
		if next < 0 do return
		attempt, needed := &attempts[next], abs(times[next])
		milliseconds += min(needed, f32(attempt.until)) - f32(attempt.spent) + (A_PROCESS if attempt.spent == 0 else 0)
		if times[next] > 0 && needed <= f32(attempt.until) do return milliseconds, true
		note_failure(o, attempt.kind, attempt.until)
		attempt.spent, attempt.state = attempt.until if needed > f32(attempt.until) else attempt.most, .Paused
	}
}
