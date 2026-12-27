# Architecture Remarks (Compared with Why3, Dafny, Verus, GNATprove)

odin-prover already has an unusually tasteful and pragmatic architecture for a ~20k-line Odin verifier. These remarks highlight what makes it stand out and where a few small structural changes would pay off massively as it grows.

## What odin-prover gets *really* right

1. **Multi-process Z3 isolation (`jobs.odin`).** Running proofs and difficult checks in forked child processes solves the #1 operational nightmare of SMT-backed verifiers: Z3 hangs, crashes, and state pollution. Even our `frames.odin` bounds-check crash didn't take down the runner.
2. **Proof replay memory (`memory.odin`) separated from soundness.** Remembering *which* strategy, seed, lemmas, and invariants worked — while still re-checking everything with Z3 — hits the sweet spot between Why3's session files and GNATprove's proof replay, without forcing users to manage XML session trees in git.
3. **One unified induction rule (`induction.odin`) + automatic invariant inference (`loops.odin`).** On classic benchmarks (binary search, scans, sorts, DP, trees), writing zero or very few invariants is a *huge* DX win over Dafny/Why3.
4. **Built-in mutation testing (`-mutate`), proof auditing (`-hints`, `-assumptions`), stability testing (`-stable`), real-code validation (`-run`), and now fuzzing (`-try`).** Most academic verifiers make you bolt these on years later (or never). Having `-try` + `-run` + `-mutate` right inside the verifier directly addresses the real-world failure mode of formal verification: **proving the wrong/too-weak spec**.
5. **Measured data-oriented discipline (`DATA_ORIENTED_PLAN.md`).** Profiling before micro-optimizing and organizing `Verifier` / `Theorem` / `Pred` into cohesive groups + enums (`Proof_State`, `Job_Kind`) keeps the codebase readable.

## Constructive architectural remarks

### 1. Make the SMT encoding cleaner and more explicit about assumptions
Looking at `-log-z3` on `lc034_tools` (`lower_bound`):
```smt2
(forall ((k!37 Int))
  (! (or (not (and (>= k!37 0) (not (>= (+ k!37 (* (- 1) lo!35)) 0))))
         (not (>= (+ (select nums!0 k!37) (* (- 1) target!3)) 0))
         (not (and (>= k!37 (- 9223372036854775808))
                   (<= k!37 9223372036854775807))))
     :weight 0))
```
- **Redundant range guards inside quantifiers:** Every `k in 0..<lo` range quantifier carries `(-2^63 <= k <= 2^63-1)` even when `0 <= k < lo <= len(nums) <= 2^60` is already known! Stripping redundant `int` bounds when the range endpoints are proven in-bounds shrinks every quantifier and eliminates clutter for Z3.
- **Explicit triggers (`:pattern`) / quantifier budget:** On `lc026_remove_duplicates_inv` (nested `forall`/`exists` with `old(nums[j])`), odin-prover spent **197.90 s of CPU work** (almost 4x the nominal timeout across 4 workers) and still ended with `UNKNOWN`. Similarly `lc003_inv` spent **51.98 s** on 4-level quantifier alternation (`forall l :: !all_distinct(s, l, i)`). Having a **per-check total work cap** and optionally exposing a Dafny/Verus-style trigger or `assert ... by` / calc hint (or flagging "nested `forall`/`exists` without trigger" in `UNKNOWN` messages) would make quantifier timeouts far less painful.
- **Surface implicit soundness assumptions per theorem.** `buggy_bsearch_overflow` (`mid := (lo + hi) / 2`) was *proved* because odin-prover assumes `len(slice) <= 2^60`. That's actually very reasonable on 64-bit Odin, *just like* odin-prover already prints `(if it terminates)` or `(with axioms)`. Optionally documenting `len <= 2^60` in `-all` / `-json` / `REPORT.md` keeps the trusted computing base completely transparent.

### 2. Separate user-facing types from internal solver representations
The `has_maps_in_code()` + `is_slice -> is_map` collision we hit (`BUGS_AND_FRICTION.md` §2.1) is a classic symptom of overloading an AST/frontend type flag (`Type_Name.is_map`) to mean two different things:
- Frontend: "the user wrote `map[int]T` (a dynamic hash map with key presence)"
- Internal Z3 lowering: "a recursive pred's slice lowered to a total Z3 `(Array Int T)` plus an extra length parameter"

Similarly, the `frames.odin:100:58` crash happens because `definitions.odin` mutates `pred.params` in place to append a synthetic length parameter *without* updating all call sites in the AST before `frames.odin` inspects `node.children[frame.limit]`.

**Why this matters:** In Why3 / Dafny / Verus, the **desugared/lowered IR** is distinct from the parsed AST, so frontend type-checking, error reporting (`wrong_type`), and frame analysis can never disagree about arity or what `map[int]T` means. odin-prover doesn't need a huge new compiler pass — just keeping a couple of invariants clean helps enormously:
- Don't mutate `Type_Name.is_slice` into `is_map`; add a dedicated flag (e.g. `is_array_of_slice`) or resolve recursive-pred slice params directly in `named_type`.
- Keep `node.children` length and `pred.params` length in sync (or store `explicit_param_count` / guard `frame.limit < len(node.children)`).

### 3. Treat `-inferred` as readable odin-prover syntax (round-trippable!)
Right now `-inferred` prints prose like:
- `invariant a part of a clause, '<', for what lo has cut off`
- `invariant min_price never grows by more than 1 times what i changes`
- `invariant prev1 never shrinks by more than 1 times what #index changes`

In Why3/Dafny/Houdini-style tools, the #1 use of inferred invariants is **understanding why a proof succeeded or almost succeeded**, and pasting them into the file when you need to refine one! If every inferred invariant carries a printable AST/source expression (instead of prose placeholders like `"a part of a clause, '<'"`), users (and LLMs!) can actually read, debug, and copy-paste them.

### 4. Split the `clean the cache` step from the single-file edit-check loop
For editor/agent workflows (`odin-prover file.odin` or `-watch`), latency matters far more than throughput on the whole `test/` directory. On a 29-line file, `clean the cache` took **99.4 ms** out of **116.4 ms** (85%!). Making cache GC lazy (e.g. only when cache entry count grows or via a timestamp marker) would cut single-file latency from ~116 ms to ~17 ms!

- Scoping `-log-clauses` and `-log-trees` to the asked file/procedures (unless a directory was passed) makes debugging *much* easier to read.

### 6. Keep `-try` and the prover cleanly aligned
The brand-new `-try` mode is already awesome (finding 4/6 real bugs in 600 ms!). Two small design tweaks will make it shine:
- Give `-try` its own outcome label (e.g. `ok (20000 runs)` / `no bug found` instead of `not verified`), and only fail the exit code when a `WRONG` counterexample is found.
- Keep the shared report schema (`-json`) accurate for `-try` too so editors/agents can run `-try` as a fast pre-check before invoking Z3.
- Also fix the two dangling-pointer warnings in `runs.odin` (`891:2`, `1057:3`) before relying on `-try` heavily.

### 7. Test suite idea: a small "meta-suite" of verifier self-checks
`REPORT.md` already mentions awesome fuzzing/mutation tests (adding `ensures 1 == 2`, mutating 1,700 places, truncating 200 clauses). Adding these two tiny self-tests would have caught the bugs we found immediately:
1. Run every tool flag (`-assumptions`, `-hints`, `-mutate`, `-stable:2`, `-try`, `-json`, `-inferred`) on a small fixture with **at least one needless `requires`**, **one runtime crash**, and **one recursive `pred` on `[]T` alongside a `map[int]T`**.
2. Compile with `-vet` or treat Odin stack-escape warnings in `runs.odin` as errors.

## Overall verdict

odin-prover is honestly one of the coolest indie formal-verification tools around. For a solo/pair-built verifier in Odin, hitting zero-invariant proofs on binary search, 50–180 ms proofs on `map[int]int` Two Sum / Kadane's / Dutch National Flag / House Robber / Move Zeroes / `is_power_of_two`, a 4.2 s nonlinear Container With Most Water proof, and real-Odin counterexample execution (`-run` + `-try`) is seriously impressive. Fixing the `-assumptions` SIGSEGV, the `has_maps_in_code()` / recursive-pred collision, and the `frames.odin` bounds crash will immediately make it rock-solid for real LeetCode-scale and systems-Odin verification.
