# odin-prover research history

This folder preserves the reasoning behind odin-prover, including the paths that failed. It exists so nobody has to rediscover the same verifier limitations, proof dead ends, or measurement traps. Read this before cleaning up old experiments, and record new conclusions here before deleting their raw logs.

## The short version

odin-prover is an experimental verifier for Odin. It reads clauses from `@Verif` comments or adjacent `.odin-prover` files, executes each procedure symbolically once, turns every proof obligation into a Z3 query, and searches for counterexamples when a proof fails. The design target is few handwritten clauses, useful failures, and a long-term budget near 1 s per 1000 lines. The useful identity of the project is not "a finished verifier"; it is a fast feedback loop for turning ordinary Odin contracts into proofs.

The strongest ideas that survived repeated use:

- Verify ordinary Odin without a separate specification language.
- Make index bounds, overflow, division by zero, termination, and called preconditions automatic.
- Guess invariants and only ask the user for the missing ones.
- Keep clauses small; a clause that does not change a result is a maintenance cost.
- Treat counterexamples and real-Odin runs as first-class evidence.
- Isolate every hard query in its own process, and remember both successful and failed attempts.
- Decompose a hard proof before adding more helper lemmas.
- Never accept "nearly proved". An unsupported case must stay visibly unsupported.

## Reading order

The [27 December kernel report](KERNEL-2026-12-27.md) covers current collection proofs, self-verification and focused timings.

1. [WHAT_WORKED.md](WHAT_WORKED.md) — techniques, architecture, workflow, and measurements that repeatedly paid off.
2. [WHAT_DID_NOT_WORK.md](WHAT_DID_NOT_WORK.md) — dead ends, false starts, unsound shortcuts, and performance ideas that failed.
3. [FRICTIONS_AND_FIXES.md](FRICTIONS_AND_FIXES.md) — chronological bug and usability history, with exact symptoms.
4. [STATE-2026-12-27.md](STATE-2026-12-27.md) — what passes and what does not, one page, before anything else.
5. [PORTING_PLAYBOOK.md](PORTING_PLAYBOOK.md) — how to port a Why3/Toccata/LeetCode/core-library example without losing correctness.
6. [PERFORMANCE.md](PERFORMANCE.md) — measurements, the 1 s/1000-line goal, and why most numbers are noisy.
7. [EVIDENCE.md](EVIDENCE.md) — canonical documents, logs, provenance, and the cleanup policy.
8. [FRICTIONS-THAT-ARE-GONE.md](FRICTIONS-THAT-ARE-GONE.md) — which of the recorded frictions are no longer true, checked by re-running every folder that reports one.
9. [NOT-GREEN-2026-12-27.md](NOT-GREEN-2026-12-27.md) — why `test/` is not green: the seven folders that never return, the nineteen `WRONG` obligations, the fifteen refused constructs, and where the 167 open proofs cluster.
10. [CLEANUP-2026-12-27.md](CLEANUP-2026-12-27.md) — what was deleted on 27 December, why it was safe, and the measured facts that existed only in the deleted notes.

## Timeline

### 24 December 2026 — clause parser, Z3, first ports

The project began with a clause parser and a Z3 connection, then sorting examples, whole-directory runs, examples, and large Why3/Toccata ports such as `prover`, `path_resolution`, `sudoku`, `colis`, and `symbolic`. Proofs moved into separate processes and a cache; `.odin-prover` sidecars and bit-vector support followed. Automatic lemmas and one general induction were the major proof-search advances. Several real unsoundness bugs were found and closed; their lessons are in [FRICTIONS_AND_FIXES.md](FRICTIONS_AND_FIXES.md).

### 25 December 2026 — collections, self-formalisation, Advent, reals

odin-prover was pointed at its own kernel and at real Odin `core:` procedures. This produced useful proofs and unusually valuable failures: an interval-soundness bug in odin-prover's own `numbers.odin`, a missing nil guard in `line_in_file`, and several unsupported Odin features that now define the roadmap. Exact-real arithmetic and floating-point error bounds made sum-of-floats specifications practical. A data-oriented optimisation pass showed that compact structs did not speed proofs; avoiding repeated work did.

### 26 December 2026 — coordination, control flow, and the last ten ports

The workspace became multi-agent. The durable process was blunt: a task board, a mailbox, a lock for timing runs, one binary per worker, `try.sh` for acceptance, and `type_audit/check.sh` for semantic regressions. `or_else`, `or_return`, `or_break`, and `or_continue` were implemented. Ten Why3/Toccata examples were selected; nine were fully integrated. Counting sort first needed a reduced concrete harness because its generic proof exceeded practical limits. Later, a modular built-in `count_equal` proof proved both full generic contracts in the normal run (11/11, about 7.3 s), and Opus clarified that strict `-without:examples,lemmas` is a false-proof trap rather than a requirement for true theorems. The generic proof now replaces the concrete harness in `test/toccata/counting_sort`. A generated-run bug for `old(x)` in `requires` was reproduced, fixed, and added to `test/`.

## What this folder is not

- It is not a changelog of every edit. The append-only audit remains in [`playground/mistral/AUDIT.md`](../playground/mistral/AUDIT.md) until that evidence is archived.
- It is not a claim that every recorded experiment was correct. Some notes record hypotheses that were later corrected; dates and explicit corrections matter.
- It is not a substitute for executable tests. Every durable claim should point to a test, a reproducible command, or a preserved log summary.

## Recording new history

When an experiment finishes, add:

1. the question;
2. the smallest reproducer or command;
3. the exact result, including whether it was proved, wrong, unsupported, or timed out;
4. what changed in the verifier, if anything;
5. why the approach failed or worked;
6. where the raw evidence lives.

Prefer concrete wording such as `WRONG with a = [1, 1]` over "did not work". Never delete the only record of a failed proof until its conclusion and reproducer are captured here.

### 27 December 2026 — five audits, and the examples made honest

S2 (thirty wrong programs), S1 (forty false lemmas), M1 (`-json` on stdout only),
M3 (`-only` reports only what was asked) and M5 (`it returns` without
parameters). The audits found a parameter assignment that cost a whole file's
examples, `WRONG` counted as `not proved`, silent float and enum assumptions,
and a `-json` that dropped the log. Most were fixed the same night; the rest are
listed in [STATE-2026-12-27.md](STATE-2026-12-27.md). The one thing that was red there,
`test/toccata/symbolic`, finishes again: 27 proved and 1 trusted in 11.26 s for 635 lines.

The port of the whole Why3 gallery has its own record: [GALLERY_PORT.md](GALLERY_PORT.md) — where the sources come from
(the GitHub mirror of Why3, not the unreachable gallery site), the rule about where a loop invariant goes, and the list of
things odin-prover still refuses, in its own words.

**The name.** Until 27 December 2026 this project was called **fafnir**, after the dragon. That name was already taken,
so it is now **odin-prover**. Every file, path, message, clause-sidecar extension (`.fafnir` → `.odin-prover`), cache file
(`fafnir.cbor` → `odin-prover.cbor`), environment variable (`FAFNIR` → `ODIN_PROVER`) and line of prose in this repository
was renamed in one pass, and the numbers in these documents are unchanged. Only three things still say fafnir: the
checkout directory's own name, the archived binaries under `playground/logs/archive/` and `playground/mistral/odin-prover-f2`
(compiled before the rename, so their bytes are old), and git history.
