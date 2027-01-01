package prover

/*
A theorem prover for first-order logic, translated from the one in WhyML that is in the Toccata gallery:
https://toccata.gitlabpages.inria.fr/toccata/gallery/prover.zip

What is proved about it is at refute(), at the end: if it answers Unsatisfiable, then there is no
model in which all of the given formulas are true, and if it answers Valid, they are true in every one.
It is not proved that it finds every proof, the original doesn't do that either.
*/


// FORMULAS

// A list of terms. The arguments of a function are at the places 0, 1, 2...
// It is also used for what the variables of a formula stand for, there the place is the variable.
Term :: struct {
	place: int,
	kind: Term_Kind,
	name: int,
	body: ^Formula, // only for the functions that skolemize() makes
	args: ^Term,
	next: ^Term,
}

Term_Kind :: enum {
	Variable,
	Constant, // a variable that no quantifier belongs to
	Function,
}

// nil is the same as False
Formula :: struct {
	kind: Formula_Kind,
	name: int, // of the predicate, or of the variable
	args: ^Term,
	left: ^Formula, // the only one for Not, Forall and Exists
	right: ^Formula,
}

Formula_Kind :: enum {
	False,
	True,
	Atom,
	Not,
	And,
	Or,
	Forall,
	Exists,
}

Formulas :: struct {
	formula: ^Formula,
	next: ^Formulas,
}

/* @Verif
Value :: type
Env :: map[int]Value

@(abstract) fun :: func(name: int, body: ^Formula, args: Env) -> Value
@(abstract) rel :: pred(name: int, args: Env)
@(abstract) start :: func() -> Env

values :: func(ts: ^Term, e: Env) -> Env {
	start() if ts == nil else values(ts.next, e)[ts.place :=
		e[ts.name] if ts.kind == .Variable else
		start()[ts.name] if ts.kind == .Constant else
		fun(ts.name, ts.body, values(ts.args, e))]
}

value :: func(t: ^Term, e: Env) -> Value {
	values(t, e)[t.place]
}

holds :: pred(f: ^Formula, e: Env) {
	f != nil && (
		f.kind == .True ||
		f.kind == .Atom && rel(f.name, values(f.args, e)) ||
		f.kind == .Not && !holds(f.left, e) ||
		f.kind == .And && holds(f.left, e) && holds(f.right, e) ||
		f.kind == .Or && (holds(f.left, e) || holds(f.right, e)) ||
		f.kind == .Forall && (forall d: Value :: holds(f.left, e[f.name := d])) ||
		f.kind == .Exists && !(forall d: Value :: !holds(f.left, e[f.name := d])))
}

all :: pred(fs: ^Formulas) {
	fs == nil || holds(fs.formula, start()) && all(fs.next)
}

choice :: axiom(f: ^Formula, e: Env) {
	requires f.kind == .Exists && holds(f, e)
	ensures holds(f.left, e[f.name := fun(f.name, f.left, e)])
}
*/


// NEGATION NORMAL FORM

/* @Verif
ensures result != nil
ensures forall e: Env :: holds(result, e) == b
*/
make_constant :: proc(b: bool) -> ^Formula {
	if b do return new_clone(Formula{kind = .True})
	return new_clone(Formula{kind = .False})
}

/* @Verif
ensures result != nil
ensures forall e: Env :: holds(result, e) == (holds(a, e) && holds(b, e))
*/
make_and :: proc(a, b: ^Formula) -> ^Formula {
	if a == nil || b == nil || a.kind == .False || b.kind == .False do return make_constant(false)
	if a.kind == .True do return b
	if b.kind == .True do return a
	return new_clone(Formula{kind = .And, left = a, right = b})
}

/* @Verif
ensures result != nil
ensures forall e: Env :: holds(result, e) == (holds(a, e) || holds(b, e))
*/
make_or :: proc(a, b: ^Formula) -> ^Formula {
	if a == nil do return b if b != nil else make_constant(false)
	if b == nil do return a
	if a.kind == .True || b.kind == .True do return make_constant(true)
	if a.kind == .False do return b
	if b.kind == .False do return a
	return new_clone(Formula{kind = .Or, left = a, right = b})
}

/* @Verif
requires a != nil
ensures result != nil
ensures forall e: Env :: holds(result, e) == (forall d: Value :: holds(a, e[x := d]))
*/
make_forall :: proc(x: int, a: ^Formula) -> ^Formula {
	if a.kind == .True || a.kind == .False do return a
	return new_clone(Formula{kind = .Forall, name = x, left = a})
}

/* @Verif
requires a != nil
ensures result != nil
ensures forall e: Env :: holds(result, e) == !(forall d: Value :: !holds(a, e[x := d]))
*/
make_exists :: proc(x: int, a: ^Formula) -> ^Formula {
	if a.kind == .True || a.kind == .False do return a
	return new_clone(Formula{kind = .Exists, name = x, left = a})
}

// Moves every not down to the atoms, and True and False up until they disappear.
/* @Verif
ensures result != nil
ensures forall e: Env :: holds(result, e) == (holds(f, e) != negated)
*/
simplify :: proc(f: ^Formula, negated: bool) -> ^Formula {
	if f == nil do return make_constant(negated)
	#partial switch f.kind {
	case .True:  return make_constant(!negated)
	case .False: return make_constant(negated)
	case .Atom:
		if negated do return new_clone(Formula{kind = .Not, left = f})
		return f
	case .Not: return simplify(f.left, !negated)
	}

	left := simplify(f.left, negated)
	#partial switch f.kind {
	case .Forall: return make_exists(f.name, left) if negated else make_forall(f.name, left)
	case .Exists: return make_forall(f.name, left) if negated else make_exists(f.name, left)
	}
	right := simplify(f.right, negated)
	if (f.kind == .And) != negated do return make_and(left, right)
	return make_or(left, right)
}


// SKOLEMIZATION

Names :: struct {
	name: int,
	next: ^Names,
}


is_member :: proc(x: int, names: ^Names) -> bool {
	return names != nil && (names.name == x || is_member(x, names.next))
}

/* @Verif
ensures forall x: int :: is_member(x, result) == (is_member(x, a) || is_member(x, b))
*/
join :: proc(a, b: ^Names) -> ^Names {
	if a == nil do return b
	rest := join(a.next, b)
	if is_member(a.name, rest) do return rest
	return new_clone(Names{a.name, rest})
}

/* @Verif
ensures forall x: int :: is_member(x, result) == (is_member(x, names) && x != name)
*/
without :: proc(name: int, names: ^Names) -> ^Names {
	if names == nil do return nil
	rest := without(name, names.next)
	if names.name == name do return rest
	return new_clone(Names{names.name, rest})
}

/* @Verif
ensures forall a: Env, b: Env :: (forall x: int :: is_member(x, result) ==> a[x] == b[x]) ==> values(ts, a) == values(ts, b)
*/
variables_of :: proc(ts: ^Term) -> ^Names {
	if ts == nil do return nil
	rest := variables_of(ts.next)
	#partial switch ts.kind {
	case .Variable: return new_clone(Names{ts.name, rest})
	case .Function: return join(variables_of(ts.args), rest)
	}
	return rest
}

// the variables that aren't bound by a quantifier inside of the formula
/* @Verif
ensures forall a: Env, b: Env :: (forall x: int :: is_member(x, result) ==> a[x] == b[x]) ==> holds(f, a) == holds(f, b)
*/
free_variables :: proc(f: ^Formula) -> ^Names {
	if f == nil do return nil
	switch f.kind {
	case .True, .False:     return nil
	case .Atom:             return variables_of(f.args)
	case .Not:              return free_variables(f.left)
	case .And, .Or:         return join(free_variables(f.left), free_variables(f.right))
	case .Forall, .Exists:  return without(f.name, free_variables(f.left))
	}
	return nil
}

// what a variable stands for
/* @Verif
ensures result == nil ==> (forall r: Env :: values(env, r)[x] == start()[x])
ensures result != nil ==> (forall r: Env :: values(env, r)[x] == value(result, r))
*/
find :: proc(env: ^Term, x: int) -> ^Term {
	if env == nil || env.place == x do return env
	return find(env.next, x)
}

// Replaces the variables by what they stand for.
/* @Verif
ensures forall r: Env :: values(result, r) == values(ts, values(env, r))
*/
instantiate :: proc(ts, env: ^Term) -> ^Term {
	if ts == nil do return nil
	next := instantiate(ts.next, env)
	if ts.kind == .Variable {
		t := find(env, ts.name)
		if t == nil do return new_clone(Term{place = ts.place, kind = .Constant, name = ts.name, next = next})
		return new_clone(Term{place = ts.place, kind = t.kind, name = t.name, body = t.body, args = t.args, next = next})
	}
	if ts.kind == .Constant do return new_clone(Term{place = ts.place, kind = .Constant, name = ts.name, next = next})
	return new_clone(Term{place = ts.place, kind = .Function, name = ts.name, body = ts.body, args = instantiate(ts.args, env), next = next})
}

// Only what the given variables stand for.
/* @Verif
ensures forall r: Env, x: int :: is_member(x, names) ==> values(result, r)[x] == values(env, r)[x]
ensures forall r: Env, q: Env :: values(env, r) == values(env, q) ==> values(result, r) == values(result, q)
*/
restrict :: proc(env: ^Term, names: ^Names) -> ^Term {
	if names == nil do return nil
	rest := restrict(env, names.next)
	t := find(env, names.name)
	if t == nil do return new_clone(Term{place = names.name, kind = .Constant, name = names.name, next = rest})
	return new_clone(Term{place = names.name, kind = t.kind, name = t.name, body = t.body, args = t.args, next = rest})
}

// Replaces every variable of an exists by a function of the free variables of what it is about. The
// functions are named by the variable and by this formula itself, so that no other one has the same name.
// The variables of the foralls become fresh, fresh + 1...; env has what they stand for in f.
/* @Verif
fresh_from :: pred(env: ^Term, n: int) {
	forall r: Env, k: int, d: Value :: k >= n ==> values(env, r[k := d]) == values(env, r)
}

requires fresh_from(env, fresh)
ensures forall r: Env :: holds(f, values(env, r)) ==> holds(result, r)
*/
skolemize :: proc(f: ^Formula, env: ^Term, fresh: int) -> ^Formula {
	if f == nil do return nil
	switch f.kind {
	case .True, .False: return f
	case .Atom: return new_clone(Formula{kind = .Atom, name = f.name, args = instantiate(f.args, env)})
	case .Not: // only in front of atoms, simplify() has moved it there
		if f.left == nil || f.left.kind != .Atom do return make_constant(true)
		atom := new_clone(Formula{kind = .Atom, name = f.left.name, args = instantiate(f.left.args, env)})
		return new_clone(Formula{kind = .Not, left = atom})
	case .And: return new_clone(Formula{kind = .And, left = skolemize(f.left, env, fresh), right = skolemize(f.right, env, fresh)})
	case .Or:  return new_clone(Formula{kind = .Or, left = skolemize(f.left, env, fresh), right = skolemize(f.right, env, fresh)})
	case .Forall:
		if fresh == 9223372036854775807 do return make_constant(true) // there are no more names
		variable := new_clone(Term{place = f.name, kind = .Variable, name = fresh, next = env})
		return new_clone(Formula{kind = .Forall, name = fresh, left = skolemize(f.left, variable, fresh + 1)})
	case .Exists:
		args := restrict(env, without(f.name, free_variables(f.left)))
		function := new_clone(Term{place = f.name, kind = .Function, name = f.name, body = f.left, args = args, next = env})
		return skolemize(f.left, function, fresh)
	}
	return f
}

// Puts the parts of an and in front of the rest.
/* @Verif
ensures holds(f, start()) && all(rest) ==> all(result)
*/
split :: proc(f: ^Formula, rest: ^Formulas) -> ^Formulas {
	if f != nil && f.kind == .And do return split(f.left, split(f.right, rest))
	return new_clone(Formulas{f, rest})
}

// @Verif ensures true
length :: proc(fs: ^Formulas) -> int {
	return 0 if fs == nil else 1 + length(fs.next)
}

Answer :: enum {
	Unknown,
	Unsatisfiable, // there is no model in which all of the formulas are true
	Valid, // they are true in every one
}

Prepared :: struct {
	answer: Answer, // the formulas are only needed if it is Unknown
	formulas: ^Formulas,
	goals: int, // how many come from the goals
}

// The first ones are goals, the search starts with one of these.
/* @Verif
ensures result.answer == .Unsatisfiable ==> !all(fs)
ensures result.answer == .Valid ==> all(fs)
ensures all(fs) ==> all(result.formulas)
*/
prepare :: proc(fs: ^Formulas, goals: int) -> Prepared {
	if fs == nil do return Prepared{answer = .Valid}
	rest := prepare(fs.next, goals - 1)
	if rest.answer == .Unsatisfiable do return rest
	f := simplify(fs.formula, false)
	if f.kind == .True do return rest
	if f.kind == .False do return Prepared{answer = .Unsatisfiable, formulas = new_clone(Formulas{f, nil})}
	formulas := split(skolemize(f, nil, 0), rest.formulas)
	more := length(formulas) - length(rest.formulas) if goals > 0 else 0
	return Prepared{formulas = formulas, goals = rest.goals + more}
}


// UNIFICATION

// What the variables were found to stand for, the last one first. Their terms have no variable in them
// that had a binding before, resolve() takes care of that. So there are no cycles.
Binding :: struct {
	name: int,
	term: ^Term, // without the next ones
	next: ^Binding,
}

/* @Verif
satisfies :: pred(r: Env, bs: ^Binding) {
	bs == nil || r[bs.name] == value(bs.term, r) && satisfies(r, bs.next)
}

complete :: pred(bs: ^Binding) {
	bs == nil || bs.term != nil && complete(bs.next)
}
*/

// Changes the values of the variables so that they satisfy the bindings, if these are usable.
/* @Verif
solve :: func(bs: ^Binding, r: Env) -> Env {
	r if bs == nil else solve(bs.next, r[bs.name := value(bs.term, r)])
}

usable :: pred(bs: ^Binding) {
	complete(bs) && (forall r: Env :: satisfies(solve(bs, r), bs))
}
*/

/* @Verif
requires complete(bs)
ensures result == nil ==> (forall r: Env :: solve(bs, r)[x] == r[x])
ensures result != nil ==> (forall r: Env :: satisfies(r, bs) ==> r[x] == value(result, r))
*/
find_binding :: proc(bs: ^Binding, x: int) -> ^Term {
	if bs == nil do return nil
	if bs.name == x do return bs.term
	return find_binding(bs.next, x)
}

// The first term of the list without any variable that has a binding, or nil if it has the variable x in it.
/* @Verif
requires complete(bs)
requires t != nil
ensures result != nil ==> (forall r: Env :: satisfies(r, bs) ==> value(result, r) == value(t, r))
ensures result != nil ==> (forall r: Env :: value(result, solve(bs, r)) == value(result, r))
ensures result != nil ==> (forall r: Env, d: Value :: value(result, r[x := d]) == value(result, r))
*/
resolve :: proc(t: ^Term, bs: ^Binding, x: int) -> ^Term {
	switch t.kind {
	case .Variable:
		if t.name == x do return nil
		bound := find_binding(bs, t.name)
		if bound != nil do return resolve(bound, bs, x)
	case .Constant:
	case .Function:
		if t.args != nil {
			args := resolve_all(t.args, bs, x)
			if args == nil do return nil
			return new_clone(Term{place = t.place, kind = .Function, name = t.name, body = t.body, args = args})
		}
	}
	return new_clone(Term{place = t.place, kind = t.kind, name = t.name, body = t.body, args = t.args})
}

/* @Verif
requires complete(bs)
requires ts != nil
ensures result != nil ==> (forall r: Env :: satisfies(r, bs) ==> values(result, r) == values(ts, r))
ensures result != nil ==> (forall r: Env :: values(result, solve(bs, r)) == values(result, r))
ensures result != nil ==> (forall r: Env, d: Value :: values(result, r[x := d]) == values(result, r))
*/
resolve_all :: proc(ts: ^Term, bs: ^Binding, x: int) -> ^Term {
	t := resolve(ts, bs, x)
	if t == nil do return nil
	next: ^Term
	if ts.next != nil {
		next = resolve_all(ts.next, bs, x)
		if next == nil do return nil
	}
	list := new_clone(Term{place = ts.place, kind = t.kind, name = t.name, body = t.body, args = t.args, next = next})
	// @Verif assert forall r: Env :: values(list, r) == values(next, r)[ts.place := value(t, r)]
	return list
}

Unifier :: struct {
	found: bool,
	changed: bool, // there are more bindings than before
	bindings: ^Binding,
}

/* @Verif
unifies :: pred(u: Unifier, bs: ^Binding) {
	usable(u.bindings) && (forall r: Env :: satisfies(r, u.bindings) ==> satisfies(r, bs))
}

requires usable(bs)
requires forall r: Env :: solve(bs, r)[x] == r[x]
requires t != nil
ensures result.found ==> unifies(result, bs)
ensures result.found ==> (forall r: Env :: satisfies(r, result.bindings) ==> r[x] == value(t, r))
*/
bind :: proc(x: int, t: ^Term, bs: ^Binding) -> Unifier {
	term := resolve(t, bs, x)
	if term == nil do return Unifier{}
	return Unifier{true, true, new_clone(Binding{x, term, bs})}
}

// Adds bindings that make the first terms of both lists the same.
/* @Verif
requires usable(bs) && a != nil && b != nil
ensures result.found ==> unifies(result, bs)
ensures result.found ==> (forall r: Env :: satisfies(r, result.bindings) ==> value(a, r) == value(b, r))
*/
unify :: proc(a, b: ^Term, bs: ^Binding) -> Unifier {
	if a.kind == .Variable {
		bound := find_binding(bs, a.name)
		if bound != nil do return unify(bound, b, bs)
	}
	if b.kind == .Variable {
		bound := find_binding(bs, b.name)
		if bound != nil do return unify(a, bound, bs)
	}
	if a.kind == .Variable && b.kind == .Variable && a.name == b.name do return Unifier{true, false, bs}
	if a.kind == .Variable do return bind(a.name, b, bs)
	if b.kind == .Variable do return bind(b.name, a, bs)
	if a.kind != b.kind || a.name != b.name do return Unifier{}
	if a.kind == .Constant do return Unifier{true, false, bs}
	if a.body != b.body do return Unifier{} // it's the same formula in both, so the address is enough
	return unify_all(a.args, b.args, bs)
}

/* @Verif
requires usable(bs)
ensures result.found ==> unifies(result, bs)
ensures result.found ==> (forall r: Env :: satisfies(r, result.bindings) ==> values(a, r) == values(b, r))
*/
unify_all :: proc(a, b: ^Term, bs: ^Binding) -> Unifier {
	if a == nil && b == nil do return Unifier{true, false, bs}
	if a == nil || b == nil || a.place != b.place do return Unifier{}
	first := unify(a, b, bs)
	if !first.found do return first
	rest := unify_all(a.next, b.next, first.bindings)
	return Unifier{rest.found, first.changed || rest.changed, rest.bindings}
}


// THE SEARCH

// A list of literals, which stands for the claim that one of them is true.
Literal :: struct {
	negative: bool,
	name: int,
	args: ^Term,
	next: ^Literal,
}

// More parts of an or, with what their variables stand for.
Parts :: struct {
	formula: ^Formula,
	env: ^Term,
	next: ^Parts,
}

// A tableau, from the current leaf to the root. In every node one literal was chosen, and the others are
// still open: to be closed after the current one, each with its own branch down from the next node.
Tableau :: struct {
	negative: bool,
	name: int,
	args: ^Term,
	others: ^Literal,
	next: ^Tableau,
}

/* @Verif
any_literal :: pred(ls: ^Literal, r: Env) {
	ls != nil && (rel(ls.name, values(ls.args, r)) != ls.negative || any_literal(ls.next, r))
}

any_part :: pred(ps: ^Parts, r: Env) {
	ps != nil && (holds(ps.formula, values(ps.env, r)) || any_part(ps.next, r))
}

leaf :: pred(t: ^Tableau, r: Env) {
	rel(t.name, values(t.args, r)) != t.negative
}

open :: pred(t: ^Tableau, below: bool, r: Env) {
	below if t == nil else open(t.next, any_literal(t.others, r) || below && leaf(t, r), r)
}

follows :: pred(base: ^Formulas, bs: ^Binding, t: ^Tableau) {
	forall r: Env :: satisfies(r, bs) && all(base) ==> open(t, true, r)
}
*/

/* @Verif
ensures forall r: Env :: any_literal(result, r) == (any_literal(a, r) || any_literal(b, r))
*/
merge :: proc(a, b: ^Literal) -> ^Literal {
	if a == nil do return b
	return merge(a.next, new_clone(Literal{a.negative, a.name, a.args, b}))
}

Contracted :: struct {
	tableau: ^Tableau, // nil if there is nothing left to do
	depth: int,
}

// Goes on with the literals below the current leaf. Without any the leaf is closed, and the next ones that
// are still open are somewhere above.
/* @Verif
ensures result.tableau == nil ==> (forall r: Env :: !open(t, any_literal(ls, r), r))
ensures result.tableau != nil ==> (forall r: Env :: open(t, any_literal(ls, r), r) ==> open(result.tableau, true, r))
*/
contract :: proc(t: ^Tableau, ls: ^Literal, depth: int) -> Contracted {
	if ls != nil do return Contracted{new_clone(Tableau{ls.negative, ls.name, ls.args, ls.next, t}), depth}
	if t == nil do return Contracted{nil, depth}
	return contract(t.next, t.others, depth + 1)
}

// Two lists of terms that shouldn't become the same, because that would only repeat something.
Conflict :: struct {
	a: ^Term,
	b: ^Term,
	next: ^Conflict,
}

Conflicts :: struct {
	avoidable: bool,
	list: ^Conflict,
}

// @Verif requires usable(bs) ensures true
avoid :: proc(a, b: ^Term, bs: ^Binding, conflicts: ^Conflict) -> Conflicts {
	u := unify_all(a, b, bs)
	if !u.found do return Conflicts{true, conflicts}
	if !u.changed do return Conflicts{false, conflicts}
	return Conflicts{true, new_clone(Conflict{a, b, conflicts})}
}

// @Verif requires usable(bs) ensures true
all_avoided :: proc(conflicts: ^Conflict, bs: ^Binding) -> bool {
	if conflicts == nil do return true
	u := unify_all(conflicts.a, conflicts.b, bs)
	if u.found && !u.changed do return false
	return all_avoided(conflicts.next, bs)
}

// None of the literals should be on the branch above already.
// @Verif requires usable(bs) ensures true
avoid_repeating :: proc(ls: ^Literal, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict) -> Conflicts {
	if ls == nil do return Conflicts{true, conflicts}
	first := avoid_on_branch(ls, t, bs, conflicts)
	if !first.avoidable do return first
	return avoid_repeating(ls.next, t, bs, first.list)
}

// @Verif requires usable(bs) && l != nil ensures true
avoid_on_branch :: proc(l: ^Literal, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict) -> Conflicts {
	if t == nil do return Conflicts{true, conflicts}
	if l.name != t.name || l.negative != t.negative do return avoid_on_branch(l, t.next, bs, conflicts)
	first := avoid(l.args, t.args, bs, conflicts)
	if !first.avoidable do return first
	return avoid_on_branch(l, t.next, bs, first.list)
}

// What the search needs everywhere and doesn't change.
Problem :: struct {
	base: ^Formulas,
	goals: int, // the first formulas of the base, one of them has to be used first
}

// The next procedures try to close the tableau. All of them are true only if the base can't be, and they
// can give up for any reason.

// Turns f and the remaining parts into literals. For an and it is enough to use one side.
/* @Verif
requires usable(bs) && follows(problem.base, bs, t)
requires forall r: Env :: satisfies(r, bs) && all(problem.base) ==>
	holds(f, values(env, r)) || any_literal(done, r) || any_part(remaining, r)
ensures result ==> !all(problem.base)
*/
decompose :: proc(problem: Problem, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh: int,
	f: ^Formula, env: ^Term, done: ^Literal, remaining: ^Parts, depth: int) -> bool {
	if f == nil do return false
	#partial switch f.kind {
	case .Or:
		return decompose(problem, t, bs, conflicts, fresh, f.left, env, done, new_clone(Parts{f.right, env, remaining}), depth)
	case .And:
		return decompose(problem, t, bs, conflicts, fresh, f.left, env, done, remaining, depth) ||
			decompose(problem, t, bs, conflicts, fresh, f.right, env, done, remaining, depth)
	case .Forall:
		variable := new_clone(Term{place = f.name, kind = .Variable, name = fresh, next = env})
		return decompose(problem, t, bs, conflicts, fresh + 1, f.left, variable, done, remaining, depth)
	case .Atom:
		return add_literal(problem, t, bs, conflicts, fresh, new_clone(Literal{false, f.name, instantiate(f.args, env), done}), remaining, depth)
	case .Not:
		if f.left == nil || f.left.kind != .Atom do return false
		return add_literal(problem, t, bs, conflicts, fresh, new_clone(Literal{true, f.left.name, instantiate(f.left.args, env), done}), remaining, depth)
	}
	return false
}

/* @Verif
requires usable(bs) && follows(problem.base, bs, t) && done != nil
requires forall r: Env :: satisfies(r, bs) && all(problem.base) ==> any_literal(done, r) || any_part(remaining, r)
ensures result ==> !all(problem.base)
*/
add_literal :: proc(problem: Problem, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh: int,
	done: ^Literal, remaining: ^Parts, depth: int) -> bool {
	if remaining != nil {
		return decompose(problem, t, bs, conflicts, fresh, remaining.formula, remaining.env, done, remaining.next, depth)
	}
	if t != nil do return close_leaf(problem, t, bs, conflicts, fresh, done, nil, depth)

	// This was the first formula, there is nothing to contradict yet.
	first := new_clone(Tableau{done.negative, done.name, done.args, done.next, nil})
	return depth != 0 && select_formula(problem, problem.base, first, bs, conflicts, fresh, depth - 1, -1)
}

// Looks for a literal that contradicts the leaf. The ones that were tried already are in done.
/* @Verif
requires usable(bs) && follows(problem.base, bs, t) && t != nil
requires forall r: Env :: satisfies(r, bs) && all(problem.base) ==> any_literal(ls, r) || any_literal(done, r)
ensures result ==> !all(problem.base)
*/
close_leaf :: proc(problem: Problem, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh: int, ls, done: ^Literal, depth: int) -> bool {
	if ls == nil do return false
	conflicts := conflicts
	if ls.name == t.name && ls.negative != t.negative {
		u := unify_all(t.args, ls.args, bs)
		if u.found && (!u.changed || all_avoided(conflicts, u.bindings)) {
			others := merge(done, ls.next)
			more := avoid_repeating(others, t, u.bindings, conflicts)
			if more.avoidable {
				if continue_with(problem, t, others, u.bindings, more.list, fresh, depth) do return true
				if !u.changed do return false // another one can't be better
				avoided := avoid(t.args, ls.args, bs, conflicts)
				if !avoided.avoidable do return false
				conflicts = avoided.list
			}
		}
	}
	return close_leaf(problem, t, bs, conflicts, fresh, ls.next, new_clone(Literal{ls.negative, ls.name, ls.args, done}), depth)
}

// The leaf of the tableau is closed by all but these literals.
/* @Verif
requires usable(bs)
requires forall r: Env :: satisfies(r, bs) && all(problem.base) ==> open(t, any_literal(ls, r), r)
ensures result ==> !all(problem.base)
*/
continue_with :: proc(problem: Problem, t: ^Tableau, ls: ^Literal, bs: ^Binding, conflicts: ^Conflict, fresh, depth: int) -> bool {
	c := contract(t, ls, depth)
	if c.tableau == nil {
		// Everything is closed for all values that satisfy the bindings, and there are such values.
		/* @Verif
		assert !open(t, any_literal(ls, solve(bs, start())), solve(bs, start()))
		*/
		return true
	}
	return extend_branch(problem, c.tableau, bs, conflicts, fresh, c.depth)
}

/* @Verif
requires usable(bs) && follows(problem.base, bs, t)
ensures result ==> !all(problem.base)
*/
extend_branch :: proc(problem: Problem, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh, depth: int) -> bool {
	if t != nil do return close_by_branch(problem, t, t.next, bs, conflicts, fresh, depth)
	return depth != 0 && select_formula(problem, problem.base, t, bs, conflicts, fresh, depth - 1, problem.goals)
}

// Looks for a node above the leaf that contradicts it, from the cursor on.
/* @Verif
requires usable(bs) && follows(problem.base, bs, t) && t != nil
requires forall r: Env :: open(cursor, true, r) == open(cursor, false, r) ==> open(t.next, true, r) == open(t.next, false, r)
ensures result ==> !all(problem.base)
*/
close_by_branch :: proc(problem: Problem, t, cursor: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh, depth: int) -> bool {
	if cursor == nil do return depth != 0 && select_formula(problem, problem.base, t, bs, conflicts, fresh, depth - 1, -1)
	conflicts := conflicts
	if cursor.name == t.name && cursor.negative != t.negative {
		u := unify_all(t.args, cursor.args, bs)
		if u.found && (!u.changed || all_avoided(conflicts, u.bindings)) {
			if continue_with(problem, t.next, t.others, u.bindings, conflicts, fresh, depth) do return true
			if !u.changed do return false
			avoided := avoid(t.args, cursor.args, bs, conflicts)
			if !avoided.avoidable do return false
			conflicts = avoided.list
		}
	}
	return close_by_branch(problem, t, cursor.next, bs, conflicts, fresh, depth)
}

// Tries the first ones of the formulas, or all of them if count is negative.
/* @Verif
requires usable(bs) && follows(problem.base, bs, t)
requires all(problem.base) ==> all(fs)
ensures result ==> !all(problem.base)
*/
select_formula :: proc(problem: Problem, fs: ^Formulas, t: ^Tableau, bs: ^Binding, conflicts: ^Conflict, fresh, depth, count: int) -> bool {
	if fs == nil || count == 0 do return false
	return decompose(problem, t, bs, conflicts, fresh, fs.formula, nil, nil, nil, depth) ||
		select_formula(problem, fs.next, t, bs, conflicts, fresh, depth, count - 1)
}

Refutation :: struct {
	answer: Answer,
	depth: int, // that it was found with
}

// The main theorem. fun, rel and start() can be anything, so this is about all models, and about all values
// of the variables that aren't bound. The first ones of the formulas are goals, or none if that isn't
// positive. With goals it only finds what follows from one of them, but often a lot faster.
// It gives up after max_depth, or never if that is negative.
/* @Verif
ensures result.answer == .Unsatisfiable ==> !all(fs)
ensures result.answer == .Valid ==> all(fs)
*/
refute :: proc(fs: ^Formulas, goals, max_depth: int) -> Refutation {
	p := prepare(fs, goals)
	if p.answer != .Unknown do return Refutation{p.answer, 0}
	problem := Problem{p.formulas, p.goals if p.goals > 0 else -1}

	for depth := 0; max_depth < 0 || depth <= max_depth; depth += 1 {
		if extend_branch(problem, nil, nil, nil, 0, depth) do return Refutation{.Unsatisfiable, depth}
	}
	return Refutation{.Unknown, max_depth}
}
