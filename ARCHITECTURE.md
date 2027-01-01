# Why 1prover is built like this

The decisions, and what went wrong before them. [GUIDE.md](GUIDE.md) says which file does what, and in which order to read them.

The smallest useful unit of verification is a source declaration with a contract. The user needs to know which obligations passed, which assumptions the proof uses and what to inspect when it fails. A faster search is useful only if those answers remain sound.

## Decisions in this build

### One verdict per declaration

Keep the source file, line and declared name together. Different packages can declare `max`. The suite previously lost results by indexing them only by name. A call into a procedure without a contract can fail inside that procedure. The diagnostic belongs to the calling theorem and must still identify the callee.

`results.odin` collects the proof dependencies before exposing a verdict. What is said about a result is a `Message` (`messages.odin`): a kind, a place, the theorem, the clause, and the evidence with the values, the round of the loop and what the code returned. The terminal text (`log.odin`) and the JSON (`report.odin`) are both written from these records, and nothing parses text any more.

`exit_status` decides the exit code for both views. The proof flag stays false on input errors, interrupted runs, example-only runs, trusted-only runs and unproved termination. Proof conditions remain attached to individual rows. An accepted assumption does not certify its implementation.

### One record for what has to be shown

A `Goal` (`goals.odin`) says of which kind an obligation is, which clause it is about and who asks for it. The search, the messages, the runs and the memory of old proofs all read the kind, so a new sort of obligation is one more kind and one more line in `failure_of`. Before that each of them compared pieces of text.

### An operation has to have a value

`defined.odin`. For Z3 `a[i]` is something for every `i`, and so is `x / 0`. A clause that says something about it would be proved for the wrong reason. So a `requires`, an `ensures` and an `assert` have to show that each operation in them is defined where it is used, and `&&`, `||`, `==>` and `if` count from left to right. A `func` can have its own `requires`, and that has to hold wherever it is used. An `invariant` is only a guess until it is proved, so it doesn't need that.

Inside of a pred, a lemma and an axiom, an array has no end. Otherwise each of them would need its bounds in the statement, and the induction would have to carry them along.

### What a clause calculates with

`a + 1` for an `int` is the sum of Odin, also in a clause. Where it meets a `Zahl`, both readings are possible, so it has to be shown that they are equal. If they aren't, the clause is refused and the message has both spellings. A silent choice would be a wrong proof for one of the two readers.

### `modifies` is a set of places, evaluated once

`modifies.odin`. A `Region` is a parameter and the way into it, with the values at the beginning. `change_place` is the only procedure that writes, so that is where a write is compared with the regions. What a callee writes is compared as a whole region. A call and a loop get the opposite for free: outside of the regions everything is as before (`outside_of_regions`). A write that puts back the old value is a write too, because somebody could look in between.

### A witness is chosen by the caller, for all of them

A `witness` is a value that the proof of a procedure takes as given. The caller shows that one exists with the `requires`. Then the `ensures` hold for every one that fits, and not only for the one that was found, because the procedure was proved for all of them. That is why a witness can't be assigned.

### Contracts find their code by what it says

`proof_files.odin`. A contract names a procedure, `loop 2` or `loop name`, and `before "code"`. There is no position and no hash in it, except for `trusted`, where the hash says which body somebody has looked at. If something isn't found, or found twice, it is an error in the input. A clause that nobody looks at any more would be the worst kind of failure, because everything stays green.

### Flags are a table

`flags.odin`. The name, the kind, the place, the text of the help and the older spellings are in one row, so a flag that isn't in the help can't exist. What the memory is used for is one value with five names (`-cache:`) instead of flags that contradict each other.

### Mutable recursive records

A field tagged `verif:"heap"` selects address identity for the enclosing record. The ordinary structural encoding is still useful for immutable inductive lists and trees. It cannot represent a back edge. For a tagged record, a pointer is nil or an address. Each field is a map keyed by that address. A write through a local or parameter updates the same map. Different pointers can have identical payloads. The verifier checks nil access in executable code.

[heap.odin](heap.odin) uses the existing environment, ghost variables and map stores. The entry and label environments capture the field maps for `old` and `at`. For example, `old(a.next).mark` reads the current mark at the original successor, while `old(a.next.mark)` reads its original mark. Inlined helpers return the changed maps. A contracted call or loop replaces every potentially modified map with a fresh one, so surviving facts need a frame condition or invariant. The effect calculation follows direct calls to a fixed point and rejects untracked indirect writes.

A child slice has an immutable base and length for each owner. All child slices of one node type share a cell map indexed by base plus index. Unequal owners do not imply disjoint slices. An executable index must be within its own header's length. Detached views, resizing and potentially overlapping standalone slice arguments with writes are outside this model.

For a finite set of live nodes, `heap_false_count(p.mark)` counts the locations with a false mark. The selector identifies the node type and field, so the count is independent of the current value of `p`. A store updates the count by the old Boolean indicator minus the new one. Writing true twice through aliases decreases it at most once. The starting count is an unknown natural and the resulting count is nonnegative because only live locations can be written. A recursive push decreases this rank even on a cyclic graph. A pop or swing needs a separate measure of the pending work.

The model assumes live, typed nodes and ordinary slice backing storage separate from the node records. It excludes allocation, deallocation, whole-record writes, storage reinterpretation and concurrent mutation. Recursive predicates over arbitrary links cannot rely on structural descent. The list and tree examples instead supply finite order witnesses in their preconditions. The graph examples prove termination, safe access and a marked root. Marking every reachable node and restoring every edge are separate properties. The [native graph test](checks/guards/heap_graphs/main.odin) checks both for all 614,125 ordered three-node graphs with separate child arrays of length zero through three, allowing nil children, cycles and repeated edges.

[The heap checks](checks/check_heap.py) exercise aliases, overlapping slices, snapshots, calls and loops. They also change one store in each of three temporary copies of the gallery and require the affected proof to fail.

### Separate examples from proof search

A concrete execution can refute a specification. An arbitrary solver state can be unreachable, and a search budget can expire on a true proposition. Keep all three cases distinct. Example execution checks lengths before calling Odin’s allocator so that an overflow is reported at its originating statement.

### Two models of a float, one after the other

A proof first takes a float for the number that it stands for (`reals.odin`). Index each error by both the exact and rounded results. Otherwise one exact operation can force the error of a different rounded operation to zero. What isn't proved like that, or only with the note about NaN, is tried again with the bits (`ieee.odin`). The two are never in one question to Z3.

A proof with numbers holds for a run in which every float is one. `finite.odin` asks for that after the proof, by induction over the run: what comes from outside has to be finite because of the clauses, read as Odin reads them (`!(x < 0)` is true for a NaN), and what is calculated from finite floats has to fit. The questions are only written down during the proof and built afterwards. Their terms made Z3 slower in a proof that doesn't need them.

Keep what is known in one model away from the other one:

- With numbers, `forall x: f64` is about every real number. In a clause it is therefore always decided with the bits, and a lemma that is proved with the bits isn't used for all numbers.
- With the bits, a lemma or a generic procedure that is proved with numbers, or for any type, says nothing about a NaN. It is only used for the floats that the program has, and the result keeps the note.
- If only the parameters of a procedure may be NaN then its callers don't get the note: whoever is proved without one passes numbers.

`#Real` is a flag on the nodes of a clause. The operators under it lift floats to `Real`, so nothing in there is rounded, except by `f64(...)`. The runs evaluate these clauses with exact sums of floats and a radius for the rest (`running/reals.odin`). If the radius leaves a comparison open then the run says nothing, so an inexact calculation is never shown as a counterexample.

### One place, many names

`places.odin`. The value of a pointer, of a part of a slice, of `using v` and of the element in `for &x in a` is a `Place`: a variable and the way into it (fields and indices). There is no heap and no address. A write through any name goes to the variable at the root (`change_variable`), and `tell_the_others` calculates what all other names see from there. So there is only one procedure that changes something, and reading stays as cheap as before.

- A place can't be put in a struct or returned, so whoever can write to a variable is known from the code. Memory from `new` is a variable without a name (`#new`), and such a pointer can go anywhere.
- An `append` can move an array, and an assignment gives a slice another one. Then the names for places in it are `gone`, and using them is refused.
- What a loop or a call forgets is decided twice: by the names in the code (`follow_other_names`), and by the places that are known when the loop begins (`add_what_is_behind`). The first one can't see `p := new(int)`, the second one can't see what is declared in the body. `writes_through` follows calls until nothing new is reached. A limit on the depth would be a wrong proof for somebody.
- Two parameters that are changed are different places. The caller has to prove it (`must_be_apart`).
- `for &x in a` with simple names is still rewritten to `a[i]` before all of that (`name_elements`), because the guesses for invariants read the code, and `a[i] = ...` is what they know.

### A map is its keys

A map is a set of keys and an array of values, both total functions for Z3. The number of keys is a function of the set (`key_functions`), and its rules are only added to a question that has it in it: as a third field it cost `remove_duplicate` its proof, without being used.

### An idea works on storage of its own

`try_ideas` puts the verifier back if the invariants that it found don't help. In Odin a copied struct shares the slots of its maps and the elements of its arrays. What was added to a map stayed visible and wasn't counted, and an array that was cut and filled again had the new elements in the old one. So `own_storage` in `arena.odin` gives the running copy slots and elements of its own, and the one from before isn't touched at all. Whoever saves a struct to put it back later needs that.

### Which branch of a `when` counts is decided for each file

`choose_declarations` runs before the names of the packages are told apart, because what a branch declares has to get a name like everything else. At that point two files can have a `MODE` each, so every file sees its own names and what isn't private in the others. A wrong branch would be a wrong proof. It reads types and asks Z3, so a new context begins after it, and `start_z3` forgets the sorts of all types: a sort of another context is a crash.

### The compiler has the last word on what is Odin

`compiler.odin` runs `odin check` for every package that was asked for, next to the proofs. 1prover reads only what a clause needs, so it can't notice an unknown type somewhere else, and to check that itself would be a second compiler. A result is kept until a file of the package or of its imports changes.

### Inspect arithmetic without changing solver mode

The product pass looks up existing absolute-value declarations. Constructing a real function during inspection sets `has_reals` and changes which integer facts and induction strategies are available to later checks. The regression test in `numbers_test.odin` checks both an integer-only query and an explicitly registered absolute value.

Expression evaluation and bound propagation share interval operations for nonnegative division and remainder. An unbounded upper endpoint stays open after division by a constant. For a negative dividend, Z3's modulo can exceed the dividend's magnitude, so the modulus alone bounds it. Odin's signed remainder follows the sign of the dividend.

### The scheduler owns the lifetime of a job

Each top-level theorem job leads a process group on Unix. Its subprocesses inherit that group, including competing searches. When a job ends, stop any unused speculative example process. On an interrupt, let workers return results, then stop the remaining groups. A fatal worker signal must return its tokens and exit without retrying the faulting instruction.

An interrupted run finalizes its available results through the dependency checks. Pending obligations stay unproved. It must not publish incomplete certificates.

The Unix worker timers measure processor time. The aggregate `-budget` check in `queue.odin` adds elapsed time from running attempts to the time already charged by `note_work`. Parallel attempts spend the budget concurrently. Load can therefore change a verdict even with `-timeout` disabled. The separate wall deadline covers the proof phase, including waiting for a worker slot, followed by cleanup.

## How to measure progress

1. `make release`, and then `python3 test/verdicts.py --baseline OLD --dump NEW -j 2 --workers 4 -b 20000` for everything in `test/`. It compares by file and name. A lost proof, a missing declaration, a refusal without a reason or a false claim that is proved is an error.
2. `make units`, `make checks` and `make wrong`.
3. Speed only counts on a computer that does nothing else, with `-cache:refresh`, the same limits and the same flags. A smaller `-budget` that loses proofs isn't faster. The numbers of today are in [PERFORMANCE.md](HISTORY/PERFORMANCE.md).
4. The size is the number of lines in the root, `running/` and `z3/`, 37,000 on 1 January 2027. Taking out comments, moving code to other folders or putting more on a line doesn't count.

## What should become one thing

| Area | Shared implementation to build | Acceptance check |
|---|---|---|
| Proof and example expressions | Define operator domain, checkedness, rounding and comparison semantics once. Keep the symbolic and native renderers separate. | Differential tests for signed zero, NaN, mixed-width integers, overflow and narrowing. |
| Value representation | Reuse a single type-directed traversal for scalar, slice, array and record fields. Keep storage equality distinct from language equality. | Alias and record guards, including unsupported escape and write cases. |
| Search | Own a running attempt, token and process together. A pause, failure or cancellation releases the token exactly once. | Repeated single-slot sweeps and interruption tests with no stranded workers. |

Keep search heuristics outside the logical rules. Invariant guesses, learned schedules, prior runs and example generators can suggest an obligation or a strategy. Only the checked proof and its validated dependencies can establish it.
