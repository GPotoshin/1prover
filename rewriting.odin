package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

/*
A small prover without Z3, for the guesses of discovery.odin. For a law like

	joined(joined(a, b), c) == joined(a, joined(b, c))

both sides are made as simple as possible with the definitions, the laws that are proved already, and what the induction knows about
a.next. If they are the same then the law is proved, in some microseconds. A law is used from the side that is greater in an order that
always has an end, see is_greater(). Z3 has to prove the result again, so a mistake in here can't prove anything wrong.
*/

Rule :: struct {
	left, right: ^Law_Term,
}

Rewriter :: struct {
	e: ^Explorer,
	rules: [dynamic]Rule,
	steps: int,
}

the_sum := Pred{name = "+"}
the_maximum := Pred{name = "max"}
the_node := Pred{name = "&"}

find_laws :: proc(e: ^Explorer, guesses: []Guess, known: []Rule) -> (laws, others: []Guess) {
	r := Rewriter{e = e}
	append(&r.rules, ..known)
	found, open: [dynamic]Guess
	append(&open, ..guesses)
	for is_new := true; is_new; {
		is_new = false
		for i := 0; i < len(open); {
			guess := open[i]
			if follows(&r, {guess.left, guess.right}) {
				ordered_remove(&open, i)
			} else if is_law(&r, {guess.left, guess.right}) {
				ordered_remove(&open, i)
				append(&found, guess)
				append(&r.rules, Rule{guess.left, guess.right})
				is_new = true
			} else do i += 1
		}
	}
	return found[:], open[:]
}

follows :: proc(r: ^Rewriter, law: Rule) -> bool {
	variables: [dynamic]^Law_Term
	find_variables(law.left, &variables)
	find_variables(law.right, &variables)
	fixed: map[string]^Law_Term
	for variable in variables do fixed[variable.text] = known_term(fmt.aprintf("%s'", variable.text), variable.type)
	r.steps = 500
	return simplest(r, filled_term(law.left, fixed)).text == simplest(r, filled_term(law.right, fixed)).text
}

is_law :: proc(r: ^Rewriter, law: Rule) -> bool {
	variables: [dynamic]^Law_Term
	find_variables(law.left, &variables)
	find_variables(law.right, &variables)
	ways: for variable in variables {
		record := r.e.records[variable.type]
		if record == nil do continue
		with :: proc(law: Rule, name: string, value: ^Law_Term) -> Rule {
			known: map[string]^Law_Term
			known[name] = value
			return {filled_term(law.left, known), filled_term(law.right, known)}
		}
		if !follows(r, with(law, variable.text, known_term("nil", variable.type))) do continue
		count := len(r.rules)
		defer resize(&r.rules, count)
		fields := make([]^Law_Term, len(record.fields))
		for field, i in record.fields {
			is_part := field.type.kind == .Pointer && field.type.record == record
			fields[i] = known_term(fmt.aprintf("%s.%s", variable.text, field.name), variable.type if is_part else "?")
			if is_part do append(&r.rules, with(law, variable.text, fields[i]))
		}
		if follows(r, with(law, variable.text, with_args(&Law_Term{pred = &the_node, type = variable.type}, fields))) do return true
	}
	return false
}

known_term :: proc(text, type: string) -> ^Law_Term { return new_clone(Law_Term{text = text, type = type, size = 1}) }

simplest :: proc(r: ^Rewriter, term: ^Law_Term) -> ^Law_Term {
	if term.pred == nil || r.steps <= 0 do return term
	r.steps -= 1
	args := make([]^Law_Term, len(term.args))
	for &arg, i in args do arg = simplest(r, term.args[i])
	if term.pred == &the_sum do return sum_of_terms(term, args)
	term := with_args(term, args)
	if term.pred == &the_node do return term
	if body, ok := unfolded(r.e, term); ok do return simplest(r, body)
	for rule in r.rules do for sides in ([2]Rule{rule, {rule.right, rule.left}}) {
		known: map[string]^Law_Term
		if sides.left.is_variable || !matches_term(term, sides.left, &known) do continue
		other := filled_term(sides.right, known)
		variables: [dynamic]^Law_Term
		find_variables(other, &variables)
		if len(variables) == 0 && is_greater(r.e, term, other) do return simplest(r, other)
	}
	return term
}

sum_of_terms :: proc(sum: ^Law_Term, args: []^Law_Term) -> ^Law_Term {
	add_summands :: proc(summands: ^[dynamic]^Law_Term, number: ^int, term: ^Law_Term) {
		if term.pred == &the_sum do for arg in term.args do add_summands(summands, number, arg)
		else if n, is_number := strconv.parse_int(term.text); is_number && term.pred == nil do number^ += n
		else do append(summands, term)
	}
	number: int
	summands: [dynamic]^Law_Term
	for arg in args do add_summands(&summands, &number, arg)
	slice.sort_by(summands[:], proc(a, b: ^Law_Term) -> bool { return a.text < b.text })
	if number != 0 || len(summands) == 0 do append(&summands, known_term(fmt.aprint(number), "Zahl"))
	all := summands[0]
	for summand in summands[1:] do all = with_args(sum, {all, summand})
	return all
}

// The lexicographic path order. A pred is greater than the ones that it uses, so its definition always goes down: turned(a, b) ->
// joined(turned(a, nil), b), and joined(joined(a, b), c) -> joined(a, joined(b, c)).
is_greater :: proc(e: ^Explorer, a, b: ^Law_Term) -> bool {
	if a.text == b.text do return false
	for arg in a.args do if arg.text == b.text || is_greater(e, arg, b) do return true
	rank_a, rank_b := rank_of(e, a), rank_of(e, b)
	if rank_a < rank_b do return false
	for arg in b.args do if !is_greater(e, a, arg) do return false
	if rank_a > rank_b do return true
	if len(a.args) == 0 || len(a.args) != len(b.args) do return a.text > b.text
	for arg, i in a.args do if arg.text != b.args[i].text do return is_greater(e, arg, b.args[i])
	return false
}

rank_of :: proc(e: ^Explorer, term: ^Law_Term) -> int {
	switch term.pred {
	case nil: return 0 if term.text == "nil" || term.type == "Zahl" else 1
	case &the_node: return 2
	case &the_sum: return 3
	case &the_maximum: return 4
	}
	rank := 1000 if !strings.has_prefix(term.type, "^") else 500 if is_tail_call(term.pred.body, term.pred) else 100
	position, _ := slice.linear_search(e.preds[:], term.pred)
	return rank - position
}

is_tail_call :: proc(node: ^Ast_Node, pred: ^Pred) -> bool {
	if uses_pred(node, pred) do return true
	#partial switch node.type {
	case .If:  return is_tail_call(node.children[1], pred) || is_tail_call(last(node), pred)
	case .Let: return is_tail_call(last(node), pred)
	}
	return false
}

find_variables :: proc(term: ^Law_Term, found: ^[dynamic]^Law_Term) {
	if term.is_variable {
		for known in found do if known.text == term.text do return
		append(found, term)
	}
	for arg in term.args do find_variables(arg, found)
}

matches_term :: proc(term, pattern: ^Law_Term, known: ^map[string]^Law_Term) -> bool {
	if pattern.is_variable {
		if other := known[pattern.text]; other != nil do return other.text == term.text
		known[pattern.text] = term
		return true
	}
	if pattern.pred != term.pred || len(pattern.args) != len(term.args) do return false
	if pattern.pred == nil do return pattern.text == term.text
	for arg, i in pattern.args do if !matches_term(term.args[i], arg, known) do return false
	return true
}

filled_term :: proc(term: ^Law_Term, known: map[string]^Law_Term) -> ^Law_Term {
	if term.is_variable do return known[term.text] if term.text in known else term
	if term.pred == nil do return term
	args := make([]^Law_Term, len(term.args))
	for &arg, i in args do arg = filled_term(term.args[i], known)
	return with_args(term, args)
}

with_args :: proc(term: ^Law_Term, args: []^Law_Term) -> ^Law_Term {
	new := new_clone(Law_Term{pred = term.pred, type = term.type, args = slice.clone(args)})
	if term.pred == &the_maximum do slice.sort_by(new.args, proc(a, b: ^Law_Term) -> bool { return a.text < b.text })
	if term.pred == &the_sum do new.text = fmt.aprintf("%s + %s", args[0].text, args[1].text)
	else {
		texts := make([]string, len(args))
		for arg, i in new.args do texts[i] = arg.text
		new.text = fmt.aprintf("%s(%s)", term.pred.name, strings.join(texts, ", "))
	}
	return new
}

Term_Scope :: map[string]^Law_Term

unfolded :: proc(e: ^Explorer, term: ^Law_Term) -> (body: ^Law_Term, ok: bool) {
	if term.pred == &the_maximum || term.pred.body == nil || len(term.args) != len(term.pred.params) do return
	scope: Term_Scope
	for name, i in term.pred.params do scope[name] = term.args[i]
	return term_of_node(e, term.pred.body, &scope)
}

rule_of_lemma :: proc(e: ^Explorer, lemma: ^Pred) -> (rule: Rule, ok: bool) {
	if lemma.body == nil || lemma.body.id != .Eq do return
	scope: Term_Scope
	for name, i in lemma.params do scope[name] = new_clone(Law_Term{text = name, type = name_of_type(lemma, lemma.types[i]), size = 1, is_variable = true})
	rule.left = term_of_node(e, lemma.body.children[0], &scope) or_return
	rule.right = term_of_node(e, last(lemma.body), &scope) or_return
	return rule, true
}

term_of_node :: proc(e: ^Explorer, node: ^Ast_Node, scope: ^Term_Scope) -> (term: ^Law_Term, ok: bool) {
	is_nil_term :: proc(term: ^Law_Term) -> (is_nil, is_known: bool) { return term.text == "nil", term.text == "nil" || term.pred == &the_node }
	truth_of :: proc(e: ^Explorer, node: ^Ast_Node, scope: ^Term_Scope) -> (is_true, ok: bool) {
		#partial switch node.id {
		case .Not: return !(truth_of(e, first(node), scope) or_return), true
		case .And, .Or:
			first := truth_of(e, first(node), scope) or_return
			return first if first == (node.id == .Or) else truth_of(e, last(node), scope) or_return, true
		case .Eq, .Neq:
			a, b := term_of_node(e, first(node), scope) or_return, term_of_node(e, last(node), scope) or_return
			if a.text == "nil" do a, b = b, a
			if b.text != "nil" do return
			return (is_nil_term(a) or_return) == (node.id == .Eq), true
		}
		return
	}
	call :: proc(e: ^Explorer, node: ^Ast_Node, scope: ^Term_Scope, pred: ^Pred, type: string) -> (term: ^Law_Term, ok: bool) {
		args := make([]^Law_Term, len(node.children))
		for &arg, i in args do arg = term_of_node(e, node.children[i], scope) or_return
		return with_args(&Law_Term{pred = pred, type = type}, args), true
	}
	#partial switch node.id {
	case .None:
	case .Plus: return call(e, node, scope, &the_sum, "Zahl")
	case: return
	}
	#partial switch node.type {
	case .Int: return known_term(node.text, "Zahl"), true
	case .Ident:
		if node.text in scope do return scope[node.text], true
		if node.text == "nil" do return known_term("nil", ""), true
	case .If: return term_of_node(e, node.children[1] if truth_of(e, first(node), scope) or_return else last(node), scope)
	case .Address: return term_of_node(e, first(node), scope)
	case .Field:
		from := term_of_node(e, first(node), scope) or_return
		if from.pred != &the_node do return
		if position := find_field(e.records[from.type], node.text); position >= 0 do return from.args[position], true
	case .Struct:
		for type, record in e.records do if record != nil && record.declared_name == first(node).text {
			args := make([]^Law_Term, len(record.fields))
			for set, next in node.children[1:] {
				position := next if set.text == "" else find_field(record, set.text)
				if position < 0 || position >= len(args) do return
				args[position] = term_of_node(e, first(set), scope) or_return
			}
			if slice.contains(args, nil) do return
			return with_args(&Law_Term{pred = &the_node, type = type}, args), true
		}
	case .Func:
		if len(node.meanings) == 1 do return call(e, node, scope, node.meanings[0], name_of_type(node.meanings[0], node.meanings[0].result))
		if len(node.meanings) == 0 && node.text == "max" && len(node.children) == 2 do return call(e, node, scope, &the_maximum, "Zahl")
		if len(node.meanings) == 0 && node.text == "Zahl" && len(node.children) == 1 do return term_of_node(e, first(node), scope)
	}
	return
}
