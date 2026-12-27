# Traced in lldb — 27 December 2026

**Follow-up.** Trace E describes the pre-fix ordering. Trusted contracts now return
after the validity checks and before constructing the proof state. The writer is named
in the overlap diagnostic. The W1 run also showed frequent pauses across repeated
attempts, so the kernel now counts accumulated solver work. See the
[measured follow-up](NOT-GREEN-2026-12-27.md).

Every claim below is a frame or a stack read from the verifier itself, not an inference from a message. The
commands are reproducible; the binary used is a **debug build**, `odin build . -debug -extra-linker-flags:"-lc++"
-out:odin-prover-dbg`, and the probes are in [`evidence/probes-2026-12-27/`](evidence/probes-2026-12-27/).

## How to debug odin-prover at all (three traps, all found the hard way)

1. **`make` produces no usable line info.** The recipe builds and then runs `codesign -s - -f ./odin-prover`, and
   the dSYM either is not created or no longer matches, so `breakpoint set -f theorems.odin -l 314` stays
   *pending* forever. Build a separate debug binary without codesigning; then a file:line breakpoint resolves to
   `main::execute_procedure at theorems.odin:314`.
2. **The verifier forks twice.** `main.odin:224` (per change, in `-watch`) and `jobs.odin:121` (`start_process`)
   each call `posix.fork()`; a worker then forks again for hard queries. `lldb`'s
   `target.process.follow-fork-mode child` does not survive that, so a breakpoint set on `run` is hit by a child
   with no debugger attached: the child executes the planted `brk`, traps, and **hangs forever** — which looks
   exactly like the hang I was investigating. Attach to the trapped child instead (`lldb -p <pid>`), and you get
   the frame that traps, with its source line.
3. **Variables are readable only in a launched parent.** In `read_type` (parent, launched by `run`) lldb prints
   `type` and `pos`; in an attached child, or for loop variables and maps in `collect_theorems`, it prints
   nothing — Odin's DWARF does not give lldb locations it can use. Stacks and source lines are reliable
   everywhere; values are not. Every conclusion below therefore rests on stacks, lines, and behaviour.

## Trace A — the hang: a `0 ms` query is never interrupted

```sh
./odin-prover-dbg test/toccata/mergesort_list -only:merge_aux -jobs:1   # hangs
sample <worker> 1        # or: lldb -p <worker> -o "thread backtrace"
```

The worker is at 100 % of one core, and every sample is the same stack:

```text
Z3_solver_check
  solver::check_sat → smt::context::check → smt::context::search
    → smt::context::propagate → smt::qi_queue::instantiate → ast_manager::mk_app
```

Z3 is instantiating quantifiers, not proving. `-log-z3` names the query and its budget:

```text
(reset) ; Recursive, 0 ms, merge_aux, …/mergesort_list.odin:100,
          the call of merge_aux breaks its 'requires forall x: Zahl, y: Zahl :: mem(x, acc) && mem(y, l2) ==> x <= y'
```

`solver.odin:347` arms the interrupt timer **only for a positive budget**:

```odin
if milliseconds > 0 do start_timer(milliseconds, patience if … )
return z3.solver_check(z3_context, solver)   // line 354, unbounded when milliseconds == 0
```

So `0 ms` (documented at `attempts.odin:23` as "0 if it pauses instead") reaches Z3 with no timer. There is a
second net — `start_process` calls `limit_seconds(MOST_SECONDS)` with `MOST_SECONDS = 600` (`jobs.odin:118-129`) —
but by then the user has waited ten minutes, and the parent simply starts the next attempt.

**Fix, in the code:** clamp the budget (`min(milliseconds, FIRST_MILLISECONDS)` when it is 0), and give Z3 its own
limit through the binding that already exists (`z3/z3.odin:206 solver_set_params`): `("timeout", ms)` /
`("rlimit", n)`. Z3 honours those inside `qi_queue`, where SIGVTALRM cannot reach.

## Trace B — "a slice can't be in a struct" is decided while *reading the signature*

```sh
lldb -b ./odin-prover-dbg -o "breakpoint set -f types.odin -l 266" \
     -o "run HISTORY/evidence/probes-2026-12-27/06_slice_in_struct"
```

```text
frame #0  main::read_type                                  types.odin:266
frame #1  main::parameter_type                             theorems.odin:383
frame #2  main::read_signature                             theorems.odin:454
frame #3  main::collect_theorems                           collect.odin:91
frame #4  main::load_package                               packages.odin:328
frame #5  main::main                                       main.odin:129
```

The refusal happens in the **parent**, before any theorem runs, when a parameter's type is read. It is therefore
not a proof-search failure at all: `record.unsupported_field` / `record.unsupported_why` (filled while reading the
record) hold the sentence, which is why the message can name the chain: `'Marking' … 'Node' has the field 'kids',
which is a slice`.

## Trace C — "assigning to 'next' of something other than a local struct"

```sh
lldb -b ./odin-prover-dbg -o "breakpoint set -f statements.odin -l 628" \
     -o "run HISTORY/evidence/probes-2026-12-27/12_local_ptr_write -only:link_local"
# the child traps at the planted breakpoint; attach to it:
lldb -p <trapped child> -o "thread backtrace"
```

```text
frame #0  main::execute_assign   statements.odin:628   (the refusal)
  626   path[j].field = find_field(type.record, e.field.name) if type.kind == .Record else -1
  627   if path[j].field < 0 {  // everything behind a pointer stays as it is
  628       return unsupported(lhs.pos, "assigning to '%s' of something other than a local struct", e.field.name)
```

The deciding fact is `type.kind != .Record` → `path[j].field = -1`. `prev.next = q` reaches here because the
prefix `prev` is a **local variable of pointer type**, whose value the environment does not treat as a record; a
**parameter** pointer is, which is why probe `03_pointer_write` proves. Nothing here knows the difference between
"a pointer held in a local" and "a local struct", which is what the message says.

## Trace D — "a loop in a procedure without clauses"

```text
frame #0  main::execute_iterations   loops.odin:166
  165   if verifier.defining != nil do return
  166   if verifier.inlining > 0 do return {}, unsupported(loop.statement.pos, "a loop in a procedure without clauses")
```

So the trigger is the **`verifier.inlining` counter**: whenever a procedure without clauses is being inlined into a
caller's proof, an iteration inside it cannot be summarised and is refused. The message is true but does not say
what to do; the check is at the top of `execute_iterations`, before any invariant is looked at.

## Trace E — the `is_disjoint` message, and why it blames the wrong slices

```text
frame #0  main::execute_procedure   theorems.odin:314
  309   for param, i in theorem.params {
  311       for other in theorem.params[:i] {
  312           if … || !theorem.changed[param.name] && !theorem.changed[other.name] do continue
  313           if theorem.disjoint[param.name] && theorem.disjoint[other.name] || !may_overlap(…) do continue
  314           return unsupported(theorem.lit.pos, "changing a slice without 'requires is_disjoint(%s, %s)', …",
                                 other.name, param.name)
```

Four facts follow from the code and are confirmed by the probes:

1. **One changed slice is enough to blame a pair, and the pair is blamed unconditionally.** Line 312 skips only when
   *neither* parameter is changed. Nothing asks whether the other slice's contents are observable after the write:
   probe `p37` is the whole defect in eight lines — `w :: proc(c1, c2: []int) { c2[0] = 1 }` with
   `ensures c2[0] == 1` and no mention of `c1` anywhere — and it is refused all the same. `p32` shows the same with
   the other slice read once; `p38` (which does claim something about `c1`) is refused identically, so the check
   cannot tell the two apart.
2. **Propagating a change through a callee is correct; the blame is not.** `collect.odin:99-110` runs `find_changes`
   over the body and repeats until stable, so probe `p24`'s `caller(a, b, c3)` legitimately counts `a` as changed
   after `write_one(a, 0)`. What is wrong is that the reported pair is the first one with a changed member and the
   message names the *innocent* slice first: `is_disjoint(a, b)` where `b` is read and `c3` (actually written) is
   not even mentioned.
3. **The check runs before the `trusted` return** (`theorems.odin:324`). This is a bug, not a nuance: a `trusted`
   procedure is meant to be taken on faith, yet `p39` (`trusted`, two slice parameters, one written) is reported
   `1 not verified`, while `p40` — the same with a single parameter — is `1 trusted`. `koda_ruskey.product` is
   exactly `p39`: it is `trusted`, its body writes only the fresh local `c := make([]Color, n)`, and it is the one
   `not verified` in that folder.
4. **Inside a `trusted` procedure, `find_changes` marks every argument of an unknown call as changed**
   (`statements.odin:49-51`, `if verifier.theorem.trusted && callee == nil`). That is why the `koda_ruskey` message
   names `c1` at all: `copy(c, c1)` is a call the tool cannot read, so `c1` is counted changed even though nothing
   writes it.

**Fix 1, in the code, verified and since applied by Codex in C-040.** Move the `trusted` return above the parameter loop: at `theorems.odin:306`,
immediately after the `if !theorem.supported do return false` line. On a throwaway copy of the sources (`/tmp/faf-patch`, built with
the `Makefile` command) this changes `koda_ruskey` from `2 proved, 1 trusted, 1 not verified` to
`2 proved, 2 trusted`, and turns `p39` from `1 not verified` into `1 trusted`. Nothing else changes on the five
folders that use `trusted` at all (`WP_revisited`, `colis`, `knuth_prime_numbers`, `koda_ruskey`, `symbolic`); the
other four are unaffected because they have no pair of slice parameters with a changed member.

**Fix 2, in the code, applied by Codex in C-040 as `needs_separation`.** The gate now fires only when the untouched
slice's contents are still observable — it is named in a clause, or read in the body after the write, or handed to a
helper that reads it; `length_only` marks the peers whose elements are never read. Before that, it fired on any pair,
which is why six ports had to add `requires is_disjoint(...)` to procedures whose callers can never discharge it
(`mergesort_array` is the honest case: `merge(tmp, a)` writes `a` and reads `tmp` afterwards; `p37` was not, and now
proves). Those six keep the clause, because a content read anywhere still counts.

**Fix 3, in the message, applied by Codex in C-040.** It now says which one is written and which one may overlap it:
`writing 'c2', which may overlap 'c1', without 'requires is_disjoint(c2, c1)'`. The old wording put the innocent
slice first, which read as if it were the one being changed.

## What this trace changed in the report

`HISTORY/NOT-GREEN-2026-12-27.md` W3 now carries the per-obligation table with these causes, and the `koda_ruskey`
row is marked as a **diagnostic defect**, not a limitation. The open question left there — whether proving the
clause-less helper removes the demand — is answered: it does not. `p25` proves the helper and the demand still
fires, because the pair rule only looks at which parameters of the *caller* change; and `p37` shows that no call is
needed at all — a plain `c2[0] = 1` earns the demand on its own.
