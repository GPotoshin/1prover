package symbolic

/*
A symbolic interpreter for a small language, translated from WhyML:
https://toccata.gitlabpages.inria.fr/toccata/gallery/symbolic_imp.en.html

run() executes a program. explore() executes it for all values of its variables at the same time: it returns a
list of states, each with a constraint on these values. What is proved about it, at the end: whatever the program
does for some values is covered by one of the states, and every state with a constraint that has a solution is
something that the program really does.
*/

// The programs

Expression_Kind :: enum {
	Literal,
	Variable,
	Minus, // left - right
}

Expression :: struct {
	kind: Expression_Kind,
	value: int,
	name: string,
	left: ^Expression,
	right: ^Expression,
}

Command_Kind :: enum {
	Skip,
	Assign,   // name := value
	Sequence, // first ; second
	If,       // if value then first else second, where 0 is false
	While,    // while value do first
}

Command :: struct {
	kind: Command_Kind,
	name: string,
	value: ^Expression,
	first: ^Command,
	second: ^Command,
}

// The values of the variables, the first one with a name counts
Variable :: struct {
	name: string,
	value: int,
	next: ^Variable,
}

// What they mean

Behaviour :: enum {
	Normal,
	Unbound,    // it uses a variable that has no value
	Loop_Limit, // a loop takes too many iterations
}

Value :: struct {
	is_bound: bool,
	value: int, // 0 if it isn't
}

Final :: struct {
	behaviour: Behaviour,
	variables: ^Variable,
}

find_value :: proc(variables: ^Variable, name: string) -> Value {
	if variables == nil do return Value{false, 0}
	if variables.name == name do return Value{true, variables.value}
	return find_value(variables.next, name)
}

subtract :: proc(a, b: int) -> int {
	return a - b
}

evaluate :: proc(variables: ^Variable, e: ^Expression) -> Value {
	if e == nil do return Value{false, 0}
	switch e.kind {
	case .Literal:  return Value{true, e.value}
	case .Variable: return find_value(variables, e.name)
	case .Minus:
	}
	a := evaluate(variables, e.left)
	b := evaluate(variables, e.right)
	if !a.is_bound || !b.is_bound do return Value{false, 0}
	return Value{true, subtract(a.value, b.value)}
}

// Every loop may only take so many iterations. That is only for the symbolic interpreter, run() has no limit.
/* @Verif
execute :: pred(limit: Nat, variables: ^Variable, c: ^Command) -> Final {
	decreases c, 1, 0
	x := evaluate(variables, c.value)
	first := execute(limit, variables, c.first)
	Final{.Normal, variables} if c == nil else switch c.kind {
	case .Skip:     Final{.Normal, variables}
	case .Assign:   Final{.Normal, &Variable{c.name, x.value, variables}} if x.is_bound else Final{.Unbound, variables}
	case .Sequence: execute(limit, first.variables, c.second) if first.behaviour == .Normal else first
	case .If:       Final{.Unbound, variables} if !x.is_bound else first if x.value != 0 else execute(limit, variables, c.second)
	case .While:    repeat(limit, limit, variables, c)
	}
}

// The rest of a loop, if there are so many iterations left.
repeat :: pred(limit, left: Nat, variables: ^Variable, c: ^Command) -> Final {
	decreases c, 0, left
	x := evaluate(variables, c.value)
	body := execute(limit, variables, c.first)
	Final{.Loop_Limit, variables} if c == nil || left == 0 else
	Final{.Unbound, variables} if !x.is_bound else
	Final{.Normal, variables} if x.value == 0 else
	repeat(limit, left - 1, body.variables, c) if body.behaviour == .Normal else body
}
*/

// If a limit is enough then a higher one changes nothing.
/* @Verif
more_iterations :: lemma(n, m, j, k: Nat, variables: ^Variable, c: ^Command) {
	requires j <= k
	requires forall v: ^Variable :: execute(n, v, c.first).behaviour != .Loop_Limit ==> execute(m, v, c.first) == execute(n, v, c.first)
	requires repeat(n, j, variables, c).behaviour != .Loop_Limit
	ensures repeat(m, k, variables, c) == repeat(n, j, variables, c)
	decreases j
}

higher_limit :: lemma(n, m: Nat, variables: ^Variable, c: ^Command) {
	requires n <= m && execute(n, variables, c).behaviour != .Loop_Limit
	ensures execute(m, variables, c) == execute(n, variables, c)
	decreases c
	use more_iterations(n, m, n, m, variables, c)
}
*/

// For run()
/* @Verif
enough_for_both :: lemma(n, m: Nat, first, second: Final, variables: ^Variable, c: ^Command) {
	requires c != nil && c.kind == .Sequence && first.behaviour == .Normal && second.behaviour != .Loop_Limit
	requires execute(n, variables, c.first) == first && execute(m, first.variables, c.second) == second
	ensures execute(n + m, variables, c) == second
}

one_iteration_more :: lemma(n, m, j: Nat, before: ^Variable, body: Final, c: ^Command) {
	requires evaluate(before, c.value).is_bound && evaluate(before, c.value).value != 0
	requires execute(m, before, c.first) == body && body.behaviour == .Normal
	requires repeat(n, j, body.variables, c).behaviour != .Loop_Limit
	ensures repeat(n + m, j + 1, before, c) == repeat(n, j, body.variables, c)
	use higher_limit(m, n + m, before, c.first)
	use forall v: ^Variable :: higher_limit(n, n + m, v, c.first)
	use more_iterations(n, n + m, j, j, body.variables, c)
}

enough_for_loop :: lemma(n, j: Nat, variables: ^Variable, c: ^Command) {
	requires c.kind == .While && repeat(n, j, variables, c).behaviour != .Loop_Limit
	ensures execute(n + j, variables, c) == repeat(n, j, variables, c)
	use forall v: ^Variable :: higher_limit(n, n + j, v, c.first)
	use more_iterations(n, n + j, j, n + j, variables, c)
}
*/

// An interpreter for them

// Like execute(), but without a limit, so it may run for ever.
/* @Verif
ensures result.behaviour != .Loop_Limit
ensures exists n: Nat :: execute(n, variables, c) == result
*/
run :: proc(variables: ^Variable, c: ^Command) -> Final {
	if c == nil do return Final{.Normal, variables}
	switch c.kind {
	case .Skip:
		return Final{.Normal, variables}

	case .Assign:
		x := evaluate(variables, c.value)
		if !x.is_bound do return Final{.Unbound, variables}
		return Final{.Normal, new_clone(Variable{c.name, x.value, variables})}

	case .Sequence:
		first := run(variables, c.first)
		if first.behaviour != .Normal do return first
		second := run(first.variables, c.second)
		// @Verif use forall n, m: Nat :: enough_for_both(n, m, first, second, variables, c)
		return second

	case .If:
		x := evaluate(variables, c.value)
		if !x.is_bound do return Final{.Unbound, variables}
		branch := run(variables, c.first if x.value != 0 else c.second)
		return branch

	case .While:
	}

	now := variables
	/* @Verif
	invariant forall n, j: Nat :: repeat(n, j, now, c).behaviour != .Loop_Limit ==>
		(exists m, k: Nat :: repeat(m, k, variables, c) == repeat(n, j, now, c))
	*/
	for {
		// @Verif use forall n, j: Nat :: enough_for_loop(n, j, variables, c)
		x := evaluate(now, c.value)
		// @Verif assert !x.is_bound || x.value == 0 ==> repeat(0, 1, now, c) == Final{.Normal if x.is_bound else .Unbound, now}
		if !x.is_bound do return Final{.Unbound, now}
		if x.value == 0 do return Final{.Normal, now}
		body := run(now, c.first)
		if body.behaviour != .Normal {
			// @Verif assert forall n: Nat :: execute(n, now, c.first) == body ==> repeat(n, 1, now, c) == body
			return body
		}
		now = body.variables
	}
}


// THE SYMBOLIC INTERPRETER

// Instead of a value a variable of the program has a symbolic variable, which is a number. The symbolic
// variables stand for unknown values, and a constraint says what is known about them.

Symbolic_Kind :: enum {
	Literal,
	Variable,
	Minus,
}

Symbolic :: struct {
	kind: Symbolic_Kind,
	value: int,
	variable: int,
	left: ^Symbolic,
	right: ^Symbolic,
}

Constraint_Kind :: enum {
	True,
	False,
	Equal,     // a == b
	Not_Equal, // a != b
	And,       // left && right
	Exists,    // the variable isn't of any use anymore, apart from that it is the same as left
}

Constraint :: struct {
	kind: Constraint_Kind,
	variable: int,
	a: ^Symbolic,
	b: ^Symbolic,
	left: ^Constraint,
	right: ^Constraint,
}

// The symbolic variables of the program's variables, the first one with a name counts
Name :: struct {
	name: string,
	variable: int,
	next: ^Name,
}

State :: struct {
	names: ^Name,
	constraint: ^Constraint,
	next_variable: int, // this one and the ones after it aren't used yet
}

States :: struct {
	state: State,
	next: ^States,
}

Results :: struct {
	normal: ^States,
	unbound: ^States,
	limit: ^States,
}

// What they mean for the values of all symbolic variables

/* @Verif
Values :: map[int]int

symbolic_value :: pred(values: Values, e: ^Symbolic) -> int {
	0 if e == nil else switch e.kind {
	case .Literal:  e.value
	case .Variable: values[e.variable]
	case .Minus:    subtract(symbolic_value(values, e.left), symbolic_value(values, e.right))
	}
}

solves :: pred(values: Values, c: ^Constraint) {
	a := symbolic_value(values, c.a)
	b := symbolic_value(values, c.b)
	c != nil && switch c.kind {
	case .True:      true
	case .False:     false
	case .Equal:     a == b
	case .Not_Equal: a != b
	case .And:       solves(values, c.left) && solves(values, c.right)
	case .Exists:    solves(values, c.left)
	}
}

// the variables of the program
concrete :: pred(values: Values, names: ^Name) -> ^Variable {
	nil if names == nil else &Variable{names.name, values[names.variable], concrete(values, names.next)}
}
*/

// Only the first n symbolic variables are used.
/* @Verif
symbolic_uses :: pred(e: ^Symbolic, n: int) {
	e == nil || (e.kind == .Variable ==> 0 <= e.variable && e.variable < n) && symbolic_uses(e.left, n) && symbolic_uses(e.right, n)
}

constraint_uses :: pred(c: ^Constraint, n: int) {
	c == nil || symbolic_uses(c.a, n) && symbolic_uses(c.b, n) && constraint_uses(c.left, n) && constraint_uses(c.right, n)
}

names_use :: pred(names: ^Name, n: int) {
	names == nil || 0 <= names.variable && names.variable < n && names_use(names.next, n)
}

is_state :: pred(s: State) {
	0 <= s.next_variable && names_use(s.names, s.next_variable) && constraint_uses(s.constraint, s.next_variable)
}

more_symbolic :: lemma(e: ^Symbolic, n, m: int) {
	requires symbolic_uses(e, n) && n <= m
	ensures symbolic_uses(e, m)
}

more_constraint :: lemma(c: ^Constraint, n, m: int) {
	requires constraint_uses(c, n) && n <= m
	ensures constraint_uses(c, m)
}

more_names :: lemma(names: ^Name, n, m: int) {
	requires names_use(names, n) && n <= m
	ensures names_use(names, m)
}
*/

// The value of a new variable makes no difference for what is already there.
/* @Verif
same_symbolic :: lemma(values: Values, e: ^Symbolic, n, x: int) {
	requires symbolic_uses(e, n)
	ensures symbolic_value(values[n := x], e) == symbolic_value(values, e)
}

same_constraint :: lemma(values: Values, c: ^Constraint, n, x: int) {
	requires constraint_uses(c, n)
	ensures solves(values[n := x], c) == solves(values, c)
}

same_names :: lemma(values: Values, names: ^Name, n, x: int) {
	requires names_use(names, n)
	ensures concrete(values[n := x], names) == concrete(values, names)
}
*/

Found :: struct {
	is_there: bool,
	variable: int,
}

/* @Verif
ensures forall values: Values :: find_value(concrete(values, names), name) == Value{result.is_there, values[result.variable] if result.is_there else 0}
ensures forall n: int :: names_use(names, n) && result.is_there ==> 0 <= result.variable && result.variable < n
*/
find_variable :: proc(names: ^Name, name: string) -> Found {
	if names == nil do return Found{false, 0}
	if names.name == name do return Found{true, names.variable}
	return find_variable(names.next, name)
}

Translated :: struct {
	is_bound: bool,
	expression: ^Symbolic,
}

/* @Verif
ensures forall values: Values :: evaluate(concrete(values, names), e) ==
	Value{result.is_bound, symbolic_value(values, result.expression) if result.is_bound else 0}
ensures forall n: int :: names_use(names, n) ==> symbolic_uses(result.expression, n)
*/
translate :: proc(names: ^Name, e: ^Expression) -> Translated {
	if e == nil do return Translated{false, nil}
	switch e.kind {
	case .Literal:
		return Translated{true, new_clone(Symbolic{kind = .Literal, value = e.value})}
	case .Variable:
		found := find_variable(names, e.name)
		if !found.is_there do return Translated{false, nil}
		return Translated{true, new_clone(Symbolic{kind = .Variable, variable = found.variable})}
	case .Minus:
	}
	a := translate(names, e.left)
	b := translate(names, e.right)
	if !a.is_bound || !b.is_bound do return Translated{false, nil}
	return Translated{true, new_clone(Symbolic{kind = .Minus, left = a.expression, right = b.expression})}
}

// Lists of states

/* @Verif
among :: pred(state: State, list: ^States) {
	list != nil && (list.state == state || among(state, list.next))
}

// one of the final states with this behaviour
@(opaque)
yields :: pred(results: Results, behaviour: Behaviour, t: State) {
	switch behaviour {
	case .Normal:     among(t, results.normal)
	case .Unbound:    among(t, results.unbound)
	case .Loop_Limit: among(t, results.limit)
	}
}
*/

/* @Verif
ensures forall s: State :: among(s, result) == (among(s, a) || among(s, b))
*/
join :: proc(a, b: ^States) -> ^States {
	if a == nil do return b
	rest := join(a.next, b)
	return new_clone(States{a.state, rest})
}

/* @Verif
ensures forall t: State, b: Behaviour :: yields(result, b, t) == (yields(x, b, t) || yields(y, b, t))
*/
join_results :: proc(x, y: Results) -> Results {
	normal := join(x.normal, y.normal)
	unbound := join(x.unbound, y.unbound)
	limit := join(x.limit, y.limit)
	return Results{normal, unbound, limit}
}

/* @Verif
ensures forall t: State, b: Behaviour :: yields(result, b, t) == (t == s && b == behaviour)
*/
one_result :: proc(s: State, behaviour: Behaviour) -> Results {
	list := new_clone(States{s, nil})
	switch behaviour {
	case .Normal:     return Results{normal = list}
	case .Unbound:    return Results{unbound = list}
	case .Loop_Limit:
	}
	return Results{limit = list}
}

// The results of a second command that starts from the normal ones of the first.
/* @Verif
ensures forall t: State, b: Behaviour :: yields(result, b, t) == (yields(second, b, t) || b != .Normal && yields(first, b, t))
*/
continued :: proc(first, second: Results) -> Results {
	unbound := join(first.unbound, second.unbound)
	limit := join(first.limit, second.limit)
	return Results{second.normal, unbound, limit}
}

// The state with the condition that x is 0, or that it isn't.
/* @Verif
ensures is_state(s) && symbolic_uses(x, s.next_variable) ==> is_state(result)
ensures result.names == s.names
ensures forall values: Values :: solves(values, result.constraint) == (solves(values, s.constraint) && (symbolic_value(values, x) == 0) == is_zero)
*/
with_condition :: proc(s: State, x: ^Symbolic, is_zero: bool) -> State {
	zero := new_clone(Symbolic{kind = .Literal, value = 0})
	condition := new_clone(Constraint{kind = .Equal if is_zero else .Not_Equal, a = x, b = zero})
	t := s
	t.constraint = new_clone(Constraint{kind = .And, left = s.constraint, right = condition})
	return t
}

// The state after name := x. There is a new symbolic variable for the new value.
/* @Verif
requires is_state(s) && symbolic_uses(x, s.next_variable)
ensures is_state(result)
ensures forall values: Values :: solves(values, s.constraint) ==>
	solves(values[s.next_variable := symbolic_value(values, x)], result.constraint) &&
	concrete(values[s.next_variable := symbolic_value(values, x)], result.names) == &Variable{name, symbolic_value(values, x), concrete(values, s.names)}
ensures forall values: Values :: solves(values, result.constraint) ==>
	solves(values, s.constraint) && concrete(values, result.names) == &Variable{name, symbolic_value(values, x), concrete(values, s.names)}
*/
assigned :: proc(s: State, name: string, x: ^Symbolic) -> State {
	v := s.next_variable
	ensure(v < max(int), "too many variables")
	variable := new_clone(Symbolic{kind = .Variable, variable = v})
	is_x := new_clone(Constraint{kind = .Equal, a = variable, b = x})
	both := new_clone(Constraint{kind = .And, left = s.constraint, right = is_x})
	constraint := both
	old := find_variable(s.names, name)
	if old.is_there do constraint = new_clone(Constraint{kind = .Exists, variable = old.variable, left = both})
	return State{new_clone(Name{name, v, s.names}), constraint, v + 1}
}

// Is there a state among the results that has the final values, for some values of the symbolic variables?
/* @Verif
reaches :: pred(results: Results, final: Final) {
	exists t: State, values: Values :: yields(results, final.behaviour, t) && solves(values, t.constraint) &&
		concrete(values, t.names) == final.variables
}
*/

// false only if the constraint has no solution. It is the only place where a solver is needed.
/* @Verif
trusted
ensures !result ==> (forall values: Values :: !solves(values, c))
*/
is_possible :: proc(c: ^Constraint) -> bool {
	return has_solution(c) // in solver.odin
}

// What the explore procedures have to do: their results are the ones of the program, or of its loop c with so many
// iterations left, for all values that satisfy the constraint.
/* @Verif
meaning :: pred(limit, left: Nat, in_loop: bool, values: Values, s: State, c: ^Command) -> Final {
	repeat(limit, left, concrete(values, s.names), c) if in_loop else execute(limit, concrete(values, s.names), c)
}

is_right :: pred(results: Results, s: State, limit, left: Nat, in_loop: bool, c: ^Command) {
	(forall t: State, b: Behaviour :: yields(results, b, t) ==> is_state(t)) &&
	(forall values: Values :: solves(values, s.constraint) ==> reaches(results, meaning(limit, left, in_loop, values, s, c))) &&
	(forall t: State, b: Behaviour, values: Values :: yields(results, b, t) && solves(values, t.constraint) ==>
		solves(values, s.constraint) && meaning(limit, left, in_loop, values, s, c) == Final{b, concrete(values, t.names)})
}

// the same for a list of states
is_right_for_all :: pred(results: Results, list: ^States, limit, left: Nat, in_loop: bool, c: ^Command) {
	(forall t: State, b: Behaviour :: yields(results, b, t) ==> is_state(t)) &&
	(forall s: State, values: Values :: among(s, list) && solves(values, s.constraint) ==>
		reaches(results, meaning(limit, left, in_loop, values, s, c))) &&
	(forall t: State, b: Behaviour, values: Values :: yields(results, b, t) && solves(values, t.constraint) ==>
		(exists s: State :: among(s, list) && solves(values, s.constraint) &&
			meaning(limit, left, in_loop, values, s, c) == Final{b, concrete(values, t.names)}))
}
*/

// The symbolic interpreter

/* @Verif
requires 0 <= limit && is_state(s)
ensures is_right(result, s, limit, limit, false, c)
decreases c, 1, 0, 0, 0
*/
explore :: proc(limit: int, s: State, c: ^Command) -> Results {
	if c == nil do return one_result(s, .Normal)
	switch c.kind {
	case .Skip:
		return one_result(s, .Normal)

	case .Assign:
		x := translate(s.names, c.value)
		if !x.is_bound do return one_result(s, .Unbound)
		t := assigned(s, c.name, x.expression)
		return one_result(t, .Normal)

	case .Sequence:
		first := explore(limit, s, c.first)
		// @Verif assert forall t: State :: among(t, first.normal) == yields(first, .Normal, t)
		second := explore_all(limit, first.normal, c.second)
		return continued(first, second)

	case .If:
		x := translate(s.names, c.value)
		if !x.is_bound do return one_result(s, .Unbound)
		s1 := with_condition(s, x.expression, false)
		s2 := with_condition(s, x.expression, true)
		r1, r2: Results
		if is_possible(s1.constraint) do r1 = explore(limit, s1, c.first)
		if is_possible(s2.constraint) do r2 = explore(limit, s2, c.second)
		return join_results(r1, r2)

	case .While:
	}
	return explore_loop(limit, limit, s, c)
}

// The same for each state in a list.
/* @Verif
requires 0 <= limit
requires forall s: State :: among(s, list) ==> is_state(s)
ensures is_right_for_all(result, list, limit, limit, false, c)
decreases c, 2, 0, 0, list
*/
explore_all :: proc(limit: int, list: ^States, c: ^Command) -> Results {
	if list == nil do return Results{}
	// @Verif assert among(list.state, list)
	first := explore(limit, list.state, c)
	rest := explore_all(limit, list.next, c)
	return join_results(first, rest)
}

/* @Verif
requires 0 <= left && left <= limit && is_state(s) && c != nil
ensures is_right(result, s, limit, left, true, c)
decreases c, 0, left, 0, 0
*/
explore_loop :: proc(limit, left: int, s: State, c: ^Command) -> Results {
	if left == 0 do return one_result(s, .Loop_Limit)
	x := translate(s.names, c.value)
	if !x.is_bound do return one_result(s, .Unbound)
	s1 := with_condition(s, x.expression, false)
	s2 := with_condition(s, x.expression, true)

	results: Results
	if is_possible(s1.constraint) {
		body := explore(limit, s1, c.first)
		// @Verif assert forall t: State :: among(t, body.normal) == yields(body, .Normal, t)
		rest := explore_loop_all(limit, left - 1, body.normal, c)
		results = continued(body, rest)
		// @Verif assert is_right(results, s1, limit, left, true, c)
	}
	if is_possible(s2.constraint) do results = join_results(results, one_result(s2, .Normal))
	return results
}

/* @Verif
requires 0 <= left && left <= limit && c != nil
requires forall s: State :: among(s, list) ==> is_state(s)
ensures is_right_for_all(result, list, limit, left, true, c)
decreases c, 0, left, 1, list
*/
explore_loop_all :: proc(limit, left: int, list: ^States, c: ^Command) -> Results {
	if list == nil do return Results{}
	// @Verif assert among(list.state, list)
	first := explore_loop(limit, left, list.state, c)
	rest := explore_loop_all(limit, left, list.next, c)
	return join_results(first, rest)
}
