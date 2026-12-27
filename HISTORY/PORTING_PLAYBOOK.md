# Porting playbook

How to turn a Why3, Toccata, LeetCode, or Odin `core:` example into a odin-prover test without producing a proof of something false, and without leaving behind a harness that proves less than its name suggests.

This playbook is distilled from the ten Toccata ports and the counting-sort attempts. It assumes the commands in the repository root.

## 1. Choose the claim, not the file

Decide in one sentence what the test is evidence for. Examples:

- “`binary_search` returns an index whose value is `target`, or a negative index when absent.”
- “`counting_sort` returns a sorted permutation of its input.”
- “`trim` removes leading zeros without changing the numeric value.”

A port that only compiles is not evidence. A port whose contract is weaker than the algorithm's advertised behaviour is a regression in the test suite's meaning. Write the strongest contract that is both true and useful, then record why anything weaker was chosen.

Prefer one test folder per idea. A folder named after the algorithm may contain several related procedures, but every procedure should have a contract you can state aloud.

## 2. Check the licence and the shape of the original

For Why3/Toccata sources:

- keep the original algorithm, not a simplified rewrite;
- translate the specification faithfully; do not silently replace a mathematical integer with `int` unless overflow is part of the claim;
- keep helper functions (`is_sorted`, `is_permutation`, `count_equal`) in the test package if they are needed to state the contract;
- note the source URL and the original module in a comment at the top of the Odin file.

For `core:` procedures:

- copy the real procedure shape, including pointer and slice types;
- add the nil and length guards the real code needs; a missing guard in the test is a missing requirement in the contract, not an invitation to weaken the proof;
- do not “fix” the library behaviour to make the proof easier without recording the difference.

## 3. Make it run before making it prove

From the repository root:

```sh
odin run test/<theme>/<name> -out:/tmp/<name>
```

The package must build and its own `main` (if any) must run. `try.sh` refuses a folder whose program does not run, and rightly so: a verifier result on code that cannot execute is not useful.

If the example is a pure library with no `main`, omit one; `try.sh` handles folders without a runnable program.

## 4. Write the clauses in the smallest useful form

- Put `@Verif` immediately above the procedure. One tag can cover a multi-line comment; do not repeat the tag per line.
- Use `requires` for what the caller must guarantee, `ensures` for the result, and loop `invariant`s only for facts the verifier cannot guess.
- Every loop invariant should name the reason it is needed: index bounds, a count, a partition, or a relationship to `old`.
- Prefer a named helper `pred` or `lemma` over repeating a large formula. Built-in facts about `count_equal`, slices, and stores are available; use them before inventing an axiom.
- Do not mark a helper as trusted merely to make a later proof pass. Trusted clauses must be reviewed like code because nothing checks them.
- When a proof needs an arithmetic fact, first try `use` of a proved lemma. If you must introduce an axiom, write down why it is true and keep it local to the test.

Names should be verbose enough to read in a timing report: `count_below`, `emit_counts`, `is_permutation`, not `cb`, `ec`, `perm`.

## 5. Run the acceptance script

```sh
sh playground/opus_codex/try.sh test/<theme>/<name>
```

What it checks:

1. the Odin program runs;
2. a normal odin-prover run finishes within 60 s and prints its verdicts;
3. a strict run with `-without:examples,lemmas` prints any `_wrong … proved`, which would be the most serious possible result;
4. the summary counts right/proved, false/not-proved, and right-but-unproved procedures.

Read the output, do not just look at the exit status. Acceptance means:

- every intended true procedure is `proved` in the normal run;
- every `_wrong` procedure is `not proved` or `wrong` in the normal run;
- no `_wrong … proved` appears in the strict run;
- no procedure is `not verified` because of a crash, parser refusal, or unsupported feature that the test claims to cover.

`-without:examples,lemmas` is not required to prove a true theorem. It is a trap for false lemmas: it removes examples and unnamed lemmas so a proof that depends on a bad helper is exposed. A true theorem that needs its named helpers may legitimately fail this strict run; record that, do not weaken the test to make it pass. See Opus O-013.

## 6. Inspect failures before changing the contract

Classify the result:

- **WRONG with a concrete example:** the statement or the code is false. Preserve the example. Fix the code if the test is about the code; fix the clause if the clause was wrong. Add the example to a `_wrong` companion when the point is the false claim itself.
- **not proved, no example:** the verifier lacks a fact, the invariant is too weak, or the query is too hard. Try a smaller lemma, a named helper, or a decomposition. Time-box the search.
- **not verified / crash / timeout:** a tool defect or unsupported feature. Record it in `FRICTIONS_AND_FIXES.md` with a minimal reproducer. Do not call the port accepted.
- **proved too easily:** suspect a vacuous `requires`, an unused clause, or a contract that excludes the interesting inputs. Ask `-hints`/`-ask` and mutate the code.

Before accepting a contract, try to falsify it: remove a guard, change a bound, or seed a wrong return. A test that cannot fail is not evidence.

## 7. Keep the evidence

For each accepted port, preserve:

- the Odin source in `test/`;
- the exact command used;
- a short result line (`N/N proved, X s`) in the commit message or a note;
- any non-obvious invariant with a one-line justification;
- failures that taught something, in `HISTORY/`, with a minimal reproducer.

Do not keep multi-megabyte raw logs for a green test. Keep the summary and the command. Archive the raw log only when it is the sole evidence of an unresolved failure.

## 8. Counting sort: a worked example of what not to settle for

The first integrated version used a concrete `[0, 1, 0]` harness. It proved quickly and was honest about being concrete, but it was much weaker than “sorting a permutation”. The attempts to prove the generic contract exposed the real difficulties:

- the combined invariant `count_equal(a, f, 0, j)` over all values below `v` was not inductive when split into separate ranges;
- built-in `count_equal` facts do not provide a sum over values, so `j == len(a)` and index bounds needed a recursive `count_below` predicate in internal invariants;
- a `count_equal_write` lemma captured the store-update relationship that Z3 could not chain through the quantified `f`;
- the modular normal proof reached 11/11, including both generic contracts, at about 7.3 s; the strict run exceeded 60 s because unnamed helper lemmas are not available without `use` directives.

The durable version is the generic proof now in `test/toccata/counting_sort` (from `playground/mistral/counting_sort_min_fast`; normal run). The concrete harness is archived and is not the public evidence for counting sort. Full details: `playground/mistral/counting_sort_modular/FRICTIONS.md` and `HISTORY/WHAT_DID_NOT_WORK.md`.

## 9. Porting checklist

- [ ] Claim stated in one sentence.
- [ ] Original source and licence noted.
- [ ] Program runs with `odin run`.
- [ ] `@Verif` contracts express the claim, not a weaker one.
- [ ] No trusted clause without written justification.
- [ ] Verbose names.
- [ ] `try.sh` run read in full.
- [ ] All intended true procedures proved.
- [ ] No `_wrong` proved, normal or strict.
- [ ] Failures classified and recorded.
- [ ] Summary and command preserved; raw logs not hoarded.
- [ ] Opus/George notified if the port changes a public claim or a test's meaning.
