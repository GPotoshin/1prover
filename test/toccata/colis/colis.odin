package colis

import "core:strings"

/*
An interpreter for CoLiS, a small language like the shell, translated from WhyML:
https://toccata.gitlabpages.inria.fr/toccata/gallery/colis_interpreter.en.html

The rules of the language are the preds evals, loops, calls, evals_text and evals_words. What is proved about
run(), at the end: what it returns is what the rules say, there is no other result by the rules, and it always
comes to an end. A program can run for ever, so run() gets a limit for the depth of its calls. If it returns
.Nothing then the rules have no result either that needs as few steps; with a higher limit there may be one.
*/

// The programs

Term_Kind :: enum {
	True,        // true
	False,       // false
	Fatal,       // fatal
	Return,      // return first
	Exit,        // exit first
	Set_String,  // name := text
	Set_List,    // name := words
	Sequence,    // first ; second
	If,          // if first then second else third
	For,         // for name in words do first done
	Do_While,    // do first while second done
	Process,     // ( first )
	Call,        // call words
	Shift,       // shift
	Pipe,        // first | second
}

Term :: struct {
	kind: Term_Kind,
	name: string,
	text: ^Text,
	words: ^Words,
	first: ^Term,
	second: ^Term,
	third: ^Term,
}

Text_Kind :: enum {
	Literal,  // "foobar"
	Variable, // "$foo"
	Argument, // "$1", but counted from 0
	Output,   // "$(term)"
}

// A string in a program is a list of parts.
Text :: struct {
	kind: Text_Kind,
	text: string, // or the name of the variable
	number: int,
	term: ^Term,
	next: ^Text,
}

Words_Kind :: enum {
	One,      // "foo$bar"
	Split,    // foo$bar without the quotes: every word in it for itself
	Variable, // the list with that name
}

// The same for a list
Words :: struct {
	kind: Words_Kind,
	text: ^Text,
	name: string,
	next: ^Words,
}

// What they work with

Strings :: struct {
	text: string,
	next: ^Strings,
}

String_Variable :: struct {
	name: string,
	value: string,
	next: ^String_Variable, // the older ones
}

List_Variable :: struct {
	name: string,
	value: ^Strings,
	next: ^List_Variable,
}

Procedure :: struct {
	name: string,
	body: ^Term,
	next: ^Procedure,
}

State :: struct {
	strings: ^String_Variable,
	lists: ^List_Variable,
	arguments: ^Strings,
	input: string,
	procedures: ^Procedure,
}

Behaviour :: enum {
	Normal,
	Fatal,
	Return,
	Exit,
	Nothing, // no result, the limit was too low (or a part of the program is nil)
}

Result :: struct {
	behaviour: Behaviour,
	value: bool, // false for .Fatal
	output: string,
	state: State,
}

// Whether the last $(...) in a string or a list has failed
Status :: enum {
	None, // there was none
	Fine,
	Failed,
}


// The rules

Text_Value :: struct {
	text: string,
	status: Status,
	state: State,
}

Words_Value :: struct {
	words: ^Strings,
	status: Status,
	state: State,
}

/* @Verif
plain :: pred(value: bool, s: State) -> Result {
	Result{.Normal, value, "", s}
}


assigned :: pred(ok: bool, s: State) -> Result {
	Result{.Normal if ok else .Fatal, ok, "", s}
}

goes_on :: pred(r: Result) {
	r.behaviour == .Normal && r.value
}

goes_wrong :: pred(r: Result) {
	r.behaviour == .Normal && !r.value || r.behaviour == .Fatal
}

leaves :: pred(r: Result) {
	r.behaviour == .Return || r.behaviour == .Exit
}


// A process can't change the variables of the one that started it.
back_in :: pred(s, inner: State) -> State {
	s{input = inner.input}
}

called :: pred(r: Result, s: State) -> Result {
	Result{
		.Exit if r.behaviour == .Exit else .Normal if is_success(r) else .Fatal,
		is_success(r),
		r.output,
		r.state{arguments = s.arguments}}
}

newer :: pred(a, b: Status) -> Status {
	a if b == .None else b
}
*/

// The number n is a limit for the steps inside of each other, every rule needs one more than its parts.
/* @Verif
evals :: pred(t: ^Term, s: State, r: Result, n: Nat) {
	decreases n
	t != nil && n > 0 && (
		t.kind == .True && r == plain(true, s) ||
		t.kind == .False && r == plain(false, s) ||
		t.kind == .Fatal && r == Result{.Fatal, false, "", s} ||

		t.kind == .Return && (exists a: Result :: evals(t.first, s, a, n - 1) &&
			r == a{behaviour = .Return if a.behaviour == .Normal else a.behaviour}) ||
		t.kind == .Exit && (exists a: Result :: evals(t.first, s, a, n - 1) &&
			r == a{behaviour = .Exit if a.behaviour == .Normal else a.behaviour}) ||

		t.kind == .Set_String && (exists v: Text_Value :: evals_text(t.text, s, v, n - 1) &&
			r == assigned(v.status != .Failed, v.state{strings = &String_Variable{t.name, v.text, v.state.strings}})) ||
		t.kind == .Set_List && (exists v: Words_Value :: evals_words(t.words, s, v, n - 1) &&
			r == assigned(v.status != .Failed, v.state{lists = &List_Variable{t.name, v.words, v.state.lists}})) ||

		t.kind == .Sequence && (exists a: Result :: evals(t.first, s, a, n - 1) && a.behaviour != .Normal && r == a) ||
		t.kind == .Sequence && (exists a, b: Result :: evals(t.first, s, a, n - 1) && a.behaviour == .Normal &&
			evals(t.second, a.state, b, n - 1) && r == follow(a, b)) ||

		t.kind == .If && (exists a: Result :: evals(t.first, s, a, n - 1) && leaves(a) && r == a) ||
		t.kind == .If && (exists a, b: Result :: evals(t.first, s, a, n - 1) && goes_on(a) &&
			evals(t.second, a.state, b, n - 1) && r == follow(a, b)) ||
		t.kind == .If && (exists a, b: Result :: evals(t.first, s, a, n - 1) && goes_wrong(a) &&
			evals(t.third, a.state, b, n - 1) && r == follow(a, b)) ||

		t.kind == .For && (exists v: Words_Value :: evals_words(t.words, s, v, n - 1) &&
			loops(t.name, v.words, t.first, v.state, r, n - 1)) ||

		t.kind == .Do_While && (exists a: Result :: evals(t.first, s, a, n - 1) && a.behaviour != .Normal && r == a) ||
		t.kind == .Do_While && (exists a, b: Result :: evals(t.first, s, a, n - 1) && a.behaviour == .Normal &&
			evals(t.second, a.state, b, n - 1) && leaves(b) && r == follow(a, b)) ||
		t.kind == .Do_While && (exists a, b: Result :: evals(t.first, s, a, n - 1) && a.behaviour == .Normal &&
			evals(t.second, a.state, b, n - 1) && goes_wrong(b) && r == follow(a, b){behaviour = .Normal, value = a.value}) ||
		t.kind == .Do_While && (exists a, b, c: Result :: evals(t.first, s, a, n - 1) && a.behaviour == .Normal &&
			evals(t.second, a.state, b, n - 1) && goes_on(b) &&
			evals(t, b.state, c, n - 1) && r == follow(follow(a, b), c)) ||

		t.kind == .Process && (exists a: Result :: evals(t.first, s, a, n - 1) &&
			r == Result{.Normal if is_success(a) else .Fatal, is_success(a), a.output, back_in(s, a.state)}) ||

		t.kind == .Call && (exists v: Words_Value :: evals_words(t.words, s, v, n - 1) && calls(v.words, v.state, r, n - 1)) ||

		t.kind == .Shift && r == (plain(false, s) if s.arguments == nil else plain(true, s{arguments = s.arguments.next})) ||

		t.kind == .Pipe && (exists a, b: Result :: evals(t.first, s, a, n - 1) &&
			evals(t.second, a.state{input = a.output}, b, n - 1) && r == b{state = b.state{input = a.state.input}}))
}

// The first word is the name, the others are the arguments.
calls :: pred(words: ^Strings, s: State, r: Result, n: Nat) {
	decreases n
	n > 0 && (
		words == nil && r == plain(true, s) ||
		words != nil && get_procedure(s.procedures, words.text) != nil &&
			(exists a: Result :: evals(get_procedure(s.procedures, words.text), s{arguments = words.next}, a, n - 1) && r == called(a, s)) ||
		words != nil && get_procedure(s.procedures, words.text) == nil &&
			r == called(run_builtin(words.text, s{arguments = words.next}), s))
}

loops :: pred(name: string, words: ^Strings, body: ^Term, s: State, r: Result, n: Nat) {
	decreases n
	n > 0 && (
		words == nil && r == plain(true, s) ||
		words != nil && words.next == nil &&
			evals(body, s{strings = &String_Variable{name, words.text, s.strings}}, r, n - 1) ||
		words != nil && words.next != nil && (exists a: Result ::
			evals(body, s{strings = &String_Variable{name, words.text, s.strings}}, a, n - 1) && a.behaviour != .Normal && r == a) ||
		words != nil && words.next != nil && (exists a, b: Result ::
			evals(body, s{strings = &String_Variable{name, words.text, s.strings}}, a, n - 1) && a.behaviour == .Normal &&
			loops(name, words.next, body, a.state, b, n - 1) && r == follow(a, b)))
}

evals_text :: pred(x: ^Text, s: State, v: Text_Value, n: Nat) {
	decreases n
	n > 0 && (
		x == nil && v == Text_Value{"", .None, s} ||
		x != nil && x.kind != .Output && (exists b: Text_Value :: evals_text(x.next, s, b, n - 1) &&
			v == b{text = (x.text if x.kind == .Literal else get_string(s.strings, x.text) if x.kind == .Variable else
				get_argument(s.arguments, x.number)) + b.text}) ||
		x != nil && x.kind == .Output && (exists a: Result, b: Text_Value :: evals(x.term, s, a, n - 1) &&
			evals_text(x.next, back_in(s, a.state), b, n - 1) &&
			v == Text_Value{a.output + b.text, newer(.Fine if is_success(a) else .Failed, b.status), b.state}))
}

evals_words :: pred(x: ^Words, s: State, v: Words_Value, n: Nat) {
	decreases n
	n > 0 && (
		x == nil && v == Words_Value{nil, .None, s} ||
		x != nil && x.kind == .Variable && (exists b: Words_Value :: evals_words(x.next, s, b, n - 1) &&
			v == b{words = join(get_list(s.lists, x.name), b.words)}) ||
		x != nil && x.kind != .Variable && (exists a: Text_Value, b: Words_Value :: evals_text(x.text, s, a, n - 1) &&
			evals_words(x.next, a.state, b, n - 1) &&
			v == Words_Value{
				join(split(a.text) if x.kind == .Split else &Strings{a.text, nil}, b.words),
				newer(a.status, b.status), b.state}))
}
*/

// The interpreter

/* @Verif
ensures variables != nil && variables.name == name ==> result == variables.value
*/
get_string :: proc(variables: ^String_Variable, name: string) -> string {
	if variables == nil do return ""
	if variables.name == name do return variables.value
	return get_string(variables.next, name)
}

/* @Verif
ensures variables != nil && variables.name == name ==> result == variables.value
*/
get_list :: proc(variables: ^List_Variable, name: string) -> ^Strings {
	if variables == nil do return nil
	if variables.name == name do return variables.value
	return get_list(variables.next, name)
}

/* @Verif
ensures procedures != nil && procedures.name == name ==> result == procedures.body
*/
get_procedure :: proc(procedures: ^Procedure, name: string) -> ^Term {
	if procedures == nil do return nil
	if procedures.name == name do return procedures.body
	return get_procedure(procedures.next, name)
}

get_argument :: proc(arguments: ^Strings, n: int) -> string {
	if arguments == nil do return ""
	if n == 0 do return arguments.text
	return get_argument(arguments.next, n - 1)
}

join :: proc(a, b: ^Strings) -> ^Strings {
	if a == nil do return b
	rest := join(a.next, b)
	return new_clone(Strings{a.text, rest})
}

/* @Verif
trusted
*/
split :: proc(text: string) -> (words: ^Strings) {
	fields := strings.fields(text)
	#reverse for field in fields do words = new_clone(Strings{field, words})
	return
}

/* @Verif
trusted
ensures result.behaviour != .Nothing
*/
run_builtin :: proc(name: string, s: State) -> Result {
	return builtin(name, s) // in builtins.odin
}

is_success :: proc(r: Result) -> bool {
	return r.behaviour != .Fatal && r.value
}

// What is there after the other result
/* @Verif
ensures result.output == a.output + b.output
*/
follow :: proc(a, b: Result) -> Result {
	return Result{b.behaviour, b.value, strings.concatenate({a.output, b.output}), b.state}
}

/* @Verif
requires depth >= 0
ensures result.behaviour != .Nothing ==> evals(t, s, result, depth)
ensures forall r: Result :: evals(t, s, r, depth) ==> r == result && r.behaviour != .Nothing
decreases depth
*/
run :: proc(t: ^Term, s: State, depth: int) -> Result {
	nothing := Result{.Nothing, false, "", s}
	if t == nil || depth == 0 do return nothing

	switch t.kind {
	case .True:
		return Result{.Normal, true, "", s}

	case .False:
		return Result{.Normal, false, "", s}

	case .Fatal:
		return Result{.Fatal, false, "", s}

	case .Return:
		a := run(t.first, s, depth - 1)
		if a.behaviour == .Normal do a.behaviour = .Return
		return a

	case .Exit:
		a := run(t.first, s, depth - 1)
		if a.behaviour == .Normal do a.behaviour = .Exit
		return a

	case .Set_String:
		v := run_text(t.text, s, true, depth - 1)
		if !v.done do return nothing
		state := v.state
		state.strings = new_clone(String_Variable{t.name, v.text, state.strings})
		return Result{.Normal if v.ok else .Fatal, v.ok, "", state}

	case .Set_List:
		v := run_words(t.words, s, true, depth - 1)
		if !v.done do return nothing
		state := v.state
		state.lists = new_clone(List_Variable{t.name, v.words, state.lists})
		return Result{.Normal if v.ok else .Fatal, v.ok, "", state}

	case .Sequence:
		a := run(t.first, s, depth - 1)
		if a.behaviour != .Normal do return a
		b := run(t.second, a.state, depth - 1)
		return follow(a, b)

	case .If:
		a := run(t.first, s, depth - 1)
		if a.behaviour != .Normal && a.behaviour != .Fatal do return a
		b := run(t.second if is_success(a) else t.third, a.state, depth - 1)
		return follow(a, b)

	case .For:
		v := run_words(t.words, s, true, depth - 1) // it doesn't matter if something in it has failed
		if !v.done do return nothing
		return run_loop(t.name, v.words, t.first, v.state, depth - 1)

	case .Do_While:
		a := run(t.first, s, depth - 1)
		if a.behaviour != .Normal do return a
		b := run(t.second, a.state, depth - 1)
		so_far := follow(a, b)
		if b.behaviour != .Normal && b.behaviour != .Fatal do return so_far
		if !is_success(b) {
			so_far.behaviour = .Normal
			so_far.value = a.value
			return so_far
		}
		c := run(t, b.state, depth - 1)
		return follow(so_far, c)

	case .Process:
		a := run(t.first, s, depth - 1)
		if a.behaviour == .Nothing do return nothing
		state := s
		state.input = a.state.input
		ok := is_success(a)
		return Result{.Normal if ok else .Fatal, ok, a.output, state}

	case .Call:
		v := run_words(t.words, s, true, depth - 1) // here neither
		if !v.done do return nothing
		return run_call(v.words, v.state, depth - 1)

	case .Shift:
		if s.arguments == nil do return Result{.Normal, false, "", s}
		state := s
		state.arguments = s.arguments.next
		return Result{.Normal, true, "", state}

	case .Pipe:
		a := run(t.first, s, depth - 1)
		if a.behaviour == .Nothing do return nothing
		state := a.state
		state.input = a.output
		b := run(t.second, state, depth - 1)
		b.state.input = a.state.input
		return b
	}
	return nothing
}

/* @Verif
requires depth >= 0
ensures result.behaviour != .Nothing ==> calls(words, s, result, depth)
ensures forall r: Result :: calls(words, s, r, depth) ==> r == result && r.behaviour != .Nothing
decreases depth
*/
run_call :: proc(words: ^Strings, s: State, depth: int) -> Result {
	nothing := Result{.Nothing, false, "", s}
	if depth == 0 do return nothing
	if words == nil do return Result{.Normal, true, "", s}

	inside := s
	inside.arguments = words.next
	a := nothing
	body := get_procedure(s.procedures, words.text)
	if body != nil {
		a = run(body, inside, depth - 1)
		if a.behaviour == .Nothing do return nothing
	} else {
		a = run_builtin(words.text, inside)
	}

	ok := is_success(a)
	state := a.state
	state.arguments = s.arguments
	return Result{.Exit if a.behaviour == .Exit else .Normal if ok else .Fatal, ok, a.output, state}
}

/* @Verif
requires depth >= 0
ensures result.behaviour != .Nothing ==>
	loops(name, words, body, s, result, depth)
ensures forall r: Result :: loops(name, words, body, s, r, depth) ==>
	r == result && r.behaviour != .Nothing
decreases depth
*/
run_loop :: proc(name: string, words: ^Strings, body: ^Term, s: State, depth: int) -> Result {
	if depth == 0 do return Result{.Nothing, false, "", s}
	if words == nil do return Result{.Normal, true, "", s}

	state := s
	state.strings = new_clone(String_Variable{name, words.text, s.strings})
	a := run(body, state, depth - 1)
	if words.next == nil || a.behaviour != .Normal do return a
	b := run_loop(name, words.next, body, a.state, depth - 1)
	return follow(a, b)
}

Text_Result :: struct {
	done: bool,
	ok: bool, // false if the last $(...) has failed
	text: string,
	state: State,
}

Words_Result :: struct {
	done: bool,
	ok: bool,
	words: ^Strings,
	state: State,
}

/* @Verif
ok_after :: pred(before: bool, status: Status) {
	before if status == .None else status == .Fine
}
*/

// ok is what has come out of the parts before this one.
/* @Verif
requires depth >= 0
ensures result.done ==>
	evals_text(x, s, Text_Value{result.text, .None, result.state}, depth) &&
		result.ok == ok ||
	evals_text(x, s, Text_Value{result.text, .Fine if result.ok else .Failed,
		result.state}, depth)
ensures forall v: Text_Value :: evals_text(x, s, v, depth) ==>
	result == Text_Result{true, ok_after(ok, v.status), v.text, v.state}
decreases depth
*/
run_text :: proc(x: ^Text, s: State, ok: bool, depth: int) -> Text_Result {
	nothing := Text_Result{false, false, "", s}
	if depth == 0 do return nothing
	if x == nil do return Text_Result{true, ok, "", s}

	text := ""
	state := s
	now_ok := ok
	switch x.kind {
	case .Literal:
		text = x.text
	case .Variable:
		text = get_string(s.strings, x.text)
	case .Argument:
		text = get_argument(s.arguments, x.number)
	case .Output:
		a := run(x.term, s, depth - 1)
		if a.behaviour == .Nothing do return nothing
		text = a.output
		state.input = a.state.input
		now_ok = is_success(a)
	}
	b := run_text(x.next, state, now_ok, depth - 1)
	if !b.done do return nothing
	return Text_Result{true, b.ok, strings.concatenate({text, b.text}), b.state}
}

/* @Verif
requires depth >= 0
ensures result.done ==>
	evals_words(x, s, Words_Value{result.words, .None, result.state}, depth) &&
		result.ok == ok ||
	evals_words(x, s, Words_Value{result.words, .Fine if result.ok else .Failed,
		result.state}, depth)
ensures forall v: Words_Value :: evals_words(x, s, v, depth) ==>
	result == Words_Result{true, ok_after(ok, v.status), v.words, v.state}
decreases depth
*/
run_words :: proc(x: ^Words, s: State, ok: bool, depth: int) -> Words_Result {
	nothing := Words_Result{false, false, nil, s}
	if depth == 0 do return nothing
	if x == nil do return Words_Result{true, ok, nil, s}

	words: ^Strings
	state := s
	now_ok := ok
	if x.kind == .Variable {
		words = get_list(s.lists, x.name)
	} else {
		a := run_text(x.text, s, ok, depth - 1)
		if !a.done do return nothing
		if x.kind == .Split {
			words = split(a.text)
		} else {
			words = new_clone(Strings{a.text, nil})
		}
		state = a.state
		now_ok = a.ok
	}
	b := run_words(x.next, state, now_ok, depth - 1)
	if !b.done do return nothing
	return Words_Result{true, b.ok, join(words, b.words), b.state}
}

// More about the rules

/* @Verif
not_ :: pred(t: ^Term) -> ^Term {
	&Term{kind = .If, first = t, second = &Term{kind = .False}, third = &Term{kind = .True}}
}

and_ :: pred(a, b: ^Term) -> ^Term {
	&Term{kind = .If, first = a, second = b, third = &Term{kind = .False}}
}

or_ :: pred(a, b: ^Term) -> ^Term {
	&Term{kind = .If, first = a, second = &Term{kind = .True}, third = b}
}

process :: pred(t: ^Term) -> ^Term {
	&Term{kind = .Process, first = t}
}

pipe :: pred(a, b: ^Term) -> ^Term {
	&Term{kind = .Pipe, first = a, second = b}
}
*/

// What has a result with some limit has the same one with a higher limit.
/* @Verif
one_more :: lemma(n: Nat) {
	ensures forall t: ^Term, s: State, r: Result :: evals(t, s, r, n) ==> evals(t, s, r, n + 1)
	ensures forall words: ^Strings, s: State, r: Result :: calls(words, s, r, n) ==> calls(words, s, r, n + 1)
	ensures forall name: string, words: ^Strings, body: ^Term, s: State, r: Result ::
		loops(name, words, body, s, r, n) ==> loops(name, words, body, s, r, n + 1)
	ensures forall x: ^Text, s: State, v: Text_Value :: evals_text(x, s, v, n) ==> evals_text(x, s, v, n + 1)
	ensures forall x: ^Words, s: State, v: Words_Value :: evals_words(x, s, v, n) ==> evals_words(x, s, v, n + 1)
	decreases n
}

more :: lemma(t: ^Term, s: State, r: Result, n, m: Nat) {
	requires n <= m && evals(t, s, r, n)
	ensures evals(t, s, r, m)
	decreases m
	use one_more(m - 1)
}
*/

// There is only one result, whatever the limit is.
/* @Verif
one_result_at :: lemma(n: Nat) {
	ensures forall t: ^Term, s: State, a, b: Result :: evals(t, s, a, n) && evals(t, s, b, n) ==> a == b
	ensures forall words: ^Strings, s: State, a, b: Result :: calls(words, s, a, n) && calls(words, s, b, n) ==> a == b
	ensures forall name: string, words: ^Strings, body: ^Term, s: State, a, b: Result ::
		loops(name, words, body, s, a, n) && loops(name, words, body, s, b, n) ==> a == b
	ensures forall x: ^Text, s: State, a, b: Text_Value :: evals_text(x, s, a, n) && evals_text(x, s, b, n) ==> a == b
	ensures forall x: ^Words, s: State, a, b: Words_Value :: evals_words(x, s, a, n) && evals_words(x, s, b, n) ==> a == b
	decreases n
}

one_result :: lemma(t: ^Term, s: State, a, b: Result, n, m: Nat) {
	requires evals(t, s, a, n) && evals(t, s, b, m)
	ensures a == b
	use more(t, s, a, n, n + m)
	use more(t, s, b, m, n + m)
	use one_result_at(n + m)
}
*/

/* @Verif
never_nothing :: lemma(n: Nat) {
	ensures forall t: ^Term, s: State, r: Result :: evals(t, s, r, n) ==> r.behaviour != .Nothing
	ensures forall words: ^Strings, s: State, r: Result :: calls(words, s, r, n) ==> r.behaviour != .Nothing
	ensures forall name: string, words: ^Strings, body: ^Term, s: State, r: Result :: loops(name, words, body, s, r, n) ==> r.behaviour != .Nothing
	decreases n
}
*/

// The ones of the original about !, &&, ||, ( ) and |
/* @Verif
negated :: pred(r: Result) -> Result {
	r if leaves(r) else r{behaviour = .Normal, value = !goes_on(r)}
}

not_works :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	requires evals(t, s, r, n)
	ensures evals(not_(t), s, negated(r), n + 1)
	use never_nothing(n)
	assert evals(t, s, r, n) ==> evals(&Term{kind = .False}, r.state, plain(false, r.state), n)
	assert evals(t, s, r, n) ==> evals(&Term{kind = .True}, r.state, plain(true, r.state), n)
}

not_comes_from :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	requires evals(not_(t), s, r, n + 1)
	ensures exists a: Result :: evals(t, s, a, n) && r == negated(a)
	assert forall s: State, b: Result, i: Nat :: evals(&Term{kind = .False}, s, b, i) ==> b == plain(false, s)
	assert forall s: State, b: Result, i: Nat :: evals(&Term{kind = .True}, s, b, i) ==> b == plain(true, s)
}

not_never_fails :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	requires evals(not_(t), s, r, n)
	ensures r.behaviour != .Fatal
}

not_not_not :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	requires evals(not_(t), s, r, n)
	ensures evals(not_(not_(not_(t))), s, r, n + 2)
	use not_works(not_(t), s, r, n)
	use not_works(not_(not_(t)), s, negated(r), n + 1)
}

not_from_three :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	requires evals(not_(not_(not_(t))), s, r, n + 2)
	ensures evals(not_(t), s, r, n)
	use not_comes_from(not_(not_(t)), s, r, n + 1)
}

and_true :: lemma(t, u: ^Term, s: State, a, b: Result, n: Nat) {
	requires evals(t, s, a, n) && goes_on(a) && evals(u, a.state, b, n)
	ensures evals(and_(t, u), s, follow(a, b), n + 1)
}

and_false :: lemma(t, u: ^Term, s: State, a: Result, n: Nat) {
	requires evals(t, s, a, n) && goes_wrong(a)
	ensures evals(and_(t, u), s, a{behaviour = .Normal, value = false}, n + 1)
	assert evals(t, s, a, n) ==> evals(&Term{kind = .False}, a.state, plain(false, a.state), n)
}

and_leaves :: lemma(t, u: ^Term, s: State, a: Result, n: Nat) {
	requires evals(t, s, a, n) && leaves(a)
	ensures evals(and_(t, u), s, a, n + 1)
}

and_comes_from :: lemma(t, u: ^Term, s: State, r: Result, n: Nat) {
	requires evals(and_(t, u), s, r, n + 1)
	ensures (exists a: Result :: evals(t, s, a, n) && leaves(a) && r == a) ||
		(exists a: Result :: evals(t, s, a, n) && goes_wrong(a) && r == a{behaviour = .Normal, value = false}) ||
		(exists a, b: Result :: evals(t, s, a, n) && goes_on(a) && evals(u, a.state, b, n) && r == follow(a, b))
	assert forall s: State, b: Result, i: Nat :: evals(&Term{kind = .False}, s, b, i) ==> b == plain(false, s)
}

or_true :: lemma(t, u: ^Term, s: State, a: Result, n: Nat) {
	requires evals(t, s, a, n) && goes_on(a)
	ensures evals(or_(t, u), s, a, n + 1)
	assert evals(t, s, a, n) ==> evals(&Term{kind = .True}, a.state, plain(true, a.state), n)
}

or_false :: lemma(t, u: ^Term, s: State, a, b: Result, n: Nat) {
	requires evals(t, s, a, n) && goes_wrong(a) && evals(u, a.state, b, n)
	ensures evals(or_(t, u), s, follow(a, b), n + 1)
}

or_leaves :: lemma(t, u: ^Term, s: State, a: Result, n: Nat) {
	requires evals(t, s, a, n) && leaves(a)
	ensures evals(or_(t, u), s, a, n + 1)
}

or_comes_from :: lemma(t, u: ^Term, s: State, r: Result, n: Nat) {
	requires evals(or_(t, u), s, r, n + 1)
	ensures (exists a: Result :: evals(t, s, a, n) && (leaves(a) || goes_on(a)) && r == a) ||
		(exists a, b: Result :: evals(t, s, a, n) && goes_wrong(a) && evals(u, a.state, b, n) && r == follow(a, b))
	assert forall s: State, b: Result, i: Nat :: evals(&Term{kind = .True}, s, b, i) ==> b == plain(true, s)
}

// what t && u && w can do, wherever the parentheses are
three_and :: pred(t: ^Term, u: ^Term, w: ^Term, s: State, r: Result, n: Nat) {
	(exists a: Result :: evals(t, s, a, n) && leaves(a) && r == a) ||
	(exists a: Result :: evals(t, s, a, n) && goes_wrong(a) && r == a{behaviour = .Normal, value = false}) ||
	(exists a, b: Result :: evals(t, s, a, n) && goes_on(a) && evals(u, a.state, b, n) && leaves(b) && r == follow(a, b)) ||
	(exists a, b: Result :: evals(t, s, a, n) && goes_on(a) && evals(u, a.state, b, n) && goes_wrong(b) && r == follow(a, b){behaviour = .Normal, value = false}) ||
	(exists a, b, c: Result :: evals(t, s, a, n) && goes_on(a) && evals(u, a.state, b, n) && goes_on(b) && evals(w, b.state, c, n) &&
		r == follow(follow(a, b), c))
}

three_and_stops :: lemma(t, u, w: ^Term, s: State, x: Result, n: Nat) {
	ensures evals(and_(t, u), s, x, n + 1) && leaves(x) ==> three_and(t, u, w, s, x, n + 1)
	ensures evals(and_(t, u), s, x, n + 1) && goes_wrong(x) ==> three_and(t, u, w, s, x{behaviour = .Normal, value = false}, n + 1)
	use forall a: Result :: more(t, s, a, n, n + 1)
	use forall s: State, a: Result :: more(u, s, a, n, n + 1)
	use and_comes_from(t, u, s, x, n)
}

three_and_goes_on :: lemma(t, u, w: ^Term, s: State, x, c: Result, n: Nat) {
	requires evals(and_(t, u), s, x, n + 1) && goes_on(x) && evals(w, x.state, c, n + 1)
	ensures three_and(t, u, w, s, follow(x, c), n + 1)
	use forall a: Result :: more(t, s, a, n, n + 1)
	use forall s: State, a: Result :: more(u, s, a, n, n + 1)
	use and_comes_from(t, u, s, x, n)
}

three_and_from_left :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(and_(and_(t, u), w), s, r, n + 2)
	ensures three_and(t, u, w, s, r, n + 1)
	use and_comes_from(and_(t, u), w, s, r, n + 1)
	use forall x: Result :: three_and_stops(t, u, w, s, x, n)
	use forall x, c: Result :: three_and_goes_on(t, u, w, s, x, c, n)
}

three_and_from_right :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(and_(t, and_(u, w)), s, r, n + 2)
	ensures three_and(t, u, w, s, r, n + 1)
	use one_more(n)
	use and_comes_from(t, and_(u, w), s, r, n + 1)
	use forall s: State, a: Result :: and_comes_from(u, w, s, a, n)
}

three_and_to_left :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires three_and(t, u, w, s, r, n)
	ensures evals(and_(and_(t, u), w), s, r, n + 2)
	use one_more(n)
	use forall s: State, a, b: Result :: and_true(t, u, s, a, b, n)
	use forall s: State, a: Result :: and_false(t, u, s, a, n)
	use forall s: State, a: Result :: and_leaves(t, u, s, a, n)
	use forall s: State, a: Result :: and_false(and_(t, u), w, s, a, n + 1)
}

three_and_to_right :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires three_and(t, u, w, s, r, n)
	ensures evals(and_(t, and_(u, w)), s, r, n + 2)
	use one_more(n)
	use forall s: State, a, b: Result :: and_true(u, w, s, a, b, n)
	use forall s: State, a: Result :: and_false(u, w, s, a, n)
	use forall s: State, a: Result :: and_leaves(u, w, s, a, n)
	use forall s: State, a: Result :: and_false(t, and_(u, w), s, a, n + 1)
}

and_and :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	ensures evals(and_(and_(t, u), w), s, r, n + 2) ==> evals(and_(t, and_(u, w)), s, r, n + 3)
	ensures evals(and_(t, and_(u, w)), s, r, n + 2) ==> evals(and_(and_(t, u), w), s, r, n + 3)
	use three_and_from_left(t, u, w, s, r, n)
	use three_and_from_right(t, u, w, s, r, n)
	use three_and_to_left(t, u, w, s, r, n + 1)
	use three_and_to_right(t, u, w, s, r, n + 1)
}

// what t || u || w can do, wherever the parentheses are
three_or :: pred(t: ^Term, u: ^Term, w: ^Term, s: State, r: Result, n: Nat) {
	(exists a: Result :: evals(t, s, a, n) && leaves(a) && r == a) ||
	(exists a: Result :: evals(t, s, a, n) && goes_on(a) && r == a) ||
	(exists a, b: Result :: evals(t, s, a, n) && goes_wrong(a) && evals(u, a.state, b, n) && leaves(b) && r == follow(a, b)) ||
	(exists a, b: Result :: evals(t, s, a, n) && goes_wrong(a) && evals(u, a.state, b, n) && goes_on(b) && r == follow(a, b)) ||
	(exists a, b, c: Result :: evals(t, s, a, n) && goes_wrong(a) && evals(u, a.state, b, n) && goes_wrong(b) && evals(w, b.state, c, n) &&
		r == follow(follow(a, b), c))
}

three_or_stops :: lemma(t, u, w: ^Term, s: State, x: Result, n: Nat) {
	ensures evals(or_(t, u), s, x, n + 1) && leaves(x) ==> three_or(t, u, w, s, x, n + 1)
	ensures evals(or_(t, u), s, x, n + 1) && goes_on(x) ==> three_or(t, u, w, s, x, n + 1)
	use forall a: Result :: more(t, s, a, n, n + 1)
	use forall s: State, a: Result :: more(u, s, a, n, n + 1)
	use or_comes_from(t, u, s, x, n)
}

three_or_goes_on :: lemma(t, u, w: ^Term, s: State, x, c: Result, n: Nat) {
	requires evals(or_(t, u), s, x, n + 1) && goes_wrong(x) && evals(w, x.state, c, n + 1)
	ensures three_or(t, u, w, s, follow(x, c), n + 1)
	use forall a: Result :: more(t, s, a, n, n + 1)
	use forall s: State, a: Result :: more(u, s, a, n, n + 1)
	use or_comes_from(t, u, s, x, n)
}

three_or_from_left :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(or_(or_(t, u), w), s, r, n + 2)
	ensures three_or(t, u, w, s, r, n + 1)
	use or_comes_from(or_(t, u), w, s, r, n + 1)
	use forall x: Result :: three_or_stops(t, u, w, s, x, n)
	use forall x, c: Result :: three_or_goes_on(t, u, w, s, x, c, n)
}

three_or_from_right :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(or_(t, or_(u, w)), s, r, n + 2)
	ensures three_or(t, u, w, s, r, n + 1)
	use one_more(n)
	use or_comes_from(t, or_(u, w), s, r, n + 1)
	use forall s: State, a: Result :: or_comes_from(u, w, s, a, n)
}

three_or_to_left :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires three_or(t, u, w, s, r, n)
	ensures evals(or_(or_(t, u), w), s, r, n + 2)
	use one_more(n)
	use forall s: State, a, b: Result :: or_false(t, u, s, a, b, n)
	use forall s: State, a: Result :: or_true(t, u, s, a, n)
	use forall s: State, a: Result :: or_leaves(t, u, s, a, n)
	use forall s: State, a: Result :: or_true(or_(t, u), w, s, a, n + 1)
}

three_or_to_right :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires three_or(t, u, w, s, r, n)
	ensures evals(or_(t, or_(u, w)), s, r, n + 2)
	use one_more(n)
	use forall s: State, a, b: Result :: or_false(u, w, s, a, b, n)
	use forall s: State, a: Result :: or_true(u, w, s, a, n)
	use forall s: State, a: Result :: or_leaves(u, w, s, a, n)
	use forall s: State, a: Result :: or_true(t, or_(u, w), s, a, n + 1)
}

or_or :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	ensures evals(or_(or_(t, u), w), s, r, n + 2) ==> evals(or_(t, or_(u, w)), s, r, n + 3)
	ensures evals(or_(t, or_(u, w)), s, r, n + 2) ==> evals(or_(or_(t, u), w), s, r, n + 3)
	use three_or_from_left(t, u, w, s, r, n)
	use three_or_from_right(t, u, w, s, r, n)
	use three_or_to_left(t, u, w, s, r, n + 1)
	use three_or_to_right(t, u, w, s, r, n + 1)
}

pipe_works :: lemma(t, u: ^Term, s: State, a, b: Result, n: Nat) {
	requires evals(t, s, a, n) && evals(u, a.state{input = a.output}, b, n)
	ensures evals(pipe(t, u), s, b{state = b.state{input = a.state.input}}, n + 1)
}

pipe_comes_from :: lemma(t, u: ^Term, s: State, r: Result, n: Nat) {
	requires evals(pipe(t, u), s, r, n + 1)
	ensures exists a, b: Result ::
		evals(t, s, a, n) && evals(u, a.state{input = a.output}, b, n) && r == b{state = b.state{input = a.state.input}}
}

pipe_to_the_right :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(pipe(pipe(t, u), w), s, r, n + 2)
	ensures evals(pipe(t, pipe(u, w)), s, r, n + 3)
	use one_more(n + 1)
	use forall s: State, a, b: Result :: pipe_works(u, w, s, a, b, n + 1)
}

pipe_to_the_left :: lemma(t, u, w: ^Term, s: State, r: Result, n: Nat) {
	requires evals(pipe(t, pipe(u, w)), s, r, n + 2)
	ensures evals(pipe(pipe(t, u), w), s, r, n + 3)
	use one_more(n + 1)
	use forall s: State, a, b: Result :: pipe_works(t, u, s, a, b, n + 1)
}

process_in_process :: lemma(t: ^Term, s: State, r: Result, n: Nat) {
	ensures evals(process(process(t)), s, r, n + 1) ==> evals(process(t), s, r, n)
	ensures evals(process(t), s, r, n) ==> evals(process(process(t)), s, r, n + 1)
}
*/

// Whole programs

Program :: struct {
	procedures: ^Procedure,
	body: ^Term,
}

/* @Verif
at_start :: pred(p: Program, arguments: ^Strings, input: string) -> State {
	State{arguments = arguments, input = input, procedures = declare(p.procedures, nil)}
}
*/

/* @Verif
the_last_one_counts :: lemma(name: string, a, b: ^Term, old: ^Procedure) {
	ensures get_procedure(declare(&Procedure{name, a, &Procedure{name, b, nil}}, old), name) == b
}

*/
declare :: proc(new, old: ^Procedure) -> ^Procedure {
	if new == nil do return old
	return declare(new.next, new_clone(Procedure{new.name, new.body, old}))
}

// Whatever it returns is what the rules say about the program, and every result by the rules that needs no
// more than depth steps inside of each other is found.
/* @Verif
requires depth >= 0
ensures result.behaviour != .Nothing ==>
	evals(p.body, at_start(p, arguments, input), result, depth)
ensures forall r: Result, n: Nat :: n <= depth && evals(p.body, at_start(p, arguments, input), r, n) ==>
	r == result
ensures forall r: Result, n: Nat :: result.behaviour != .Nothing &&
	evals(p.body, at_start(p, arguments, input), r, n) ==> r == result
*/
run_program :: proc(p: Program, arguments: ^Strings, input: string, depth: int) -> Result {
	state: State
	state.arguments = arguments
	state.input = input
	state.procedures = declare(p.procedures, nil)
	result := run(p.body, state, depth)
	/* @Verif
	use forall r: Result, n: Nat :: more(p.body, state, r, n, depth)
	use forall r: Result, n: Nat :: one_result(p.body, state, result, r, depth, n)
	*/
	return result
}
